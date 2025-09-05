-- Пользовательский тип для периода приёма
CREATE TYPE admission_period AS (
    start_date DATE,
    end_date DATE
);

-- Таблица городов
CREATE TABLE city (
    city_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

-- Базовая таблица: учебные заведения
CREATE TABLE educational_institutions (
    institution_id SERIAL PRIMARY KEY,
    name VARCHAR(225) NOT NULL UNIQUE,
    admission admission_period NOT NULL,
    city_id INT NOT NULL,
    CONSTRAINT fk_city FOREIGN KEY (city_id)
        REFERENCES city(city_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Таблица вузов (потомок с ограничениями)
CREATE TABLE universities (
    PRIMARY KEY (institution_id),
    accreditation_level VARCHAR(100),
    CONSTRAINT fk_city_univ FOREIGN KEY (city_id)
        REFERENCES city(city_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT uniq_univ_name UNIQUE (name)
) INHERITS (educational_institutions);

-- Таблица колледжей (потомок с ограничениями)
CREATE TABLE colleges (
    PRIMARY KEY (institution_id),
    license_number VARCHAR(100),
    CONSTRAINT fk_city_college FOREIGN KEY (city_id)
        REFERENCES city(city_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT uniq_college_name UNIQUE (name)
) INHERITS (educational_institutions);

-- Таблица факультетов
CREATE TABLE faculties (
    id_faculties SERIAL PRIMARY KEY,
    institution_id INT NOT NULL,
    name VARCHAR(200) NOT NULL
);

-- Таблица кафедр
CREATE TABLE department (
    id_department SERIAL PRIMARY KEY,
    id_faculties INT NOT NULL,
    name VARCHAR(200) NOT NULL,
    CONSTRAINT fk_faculty_dept FOREIGN KEY (id_faculties)
        REFERENCES faculties(id_faculties)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Таблица образовательных программ
CREATE TABLE programs (
    id_programs SERIAL PRIMARY KEY,
    code VARCHAR(225) UNIQUE NOT NULL,
    name VARCHAR(225) NOT NULL,
    level_of_training VARCHAR(225) NOT NULL
);

-- Таблица специализаций
CREATE TABLE specializations (
    id_specializations SERIAL PRIMARY KEY,
    id_program INT NOT NULL,
    id_department INT NOT NULL,
    name VARCHAR(200) NOT NULL,
    CONSTRAINT fk_spec_program FOREIGN KEY (id_program)
        REFERENCES programs(id_programs)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_spec_dept FOREIGN KEY (id_department)
        REFERENCES department(id_department)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Таблица ЕГЭ
CREATE TABLE state_exam (
    id_state_exam SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL UNIQUE
);

-- Связующая таблица между программами и необходимыми ЕГЭ
CREATE TABLE state_exam_program (
    id_state_exam INT NOT NULL,
    id_programs INT NOT NULL,
    PRIMARY KEY (id_state_exam, id_programs),
    CONSTRAINT fk_exam FOREIGN KEY (id_state_exam)
        REFERENCES state_exam(id_state_exam)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_program FOREIGN KEY (id_programs)
        REFERENCES programs(id_programs)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);


-- Создайте триггерную функцию для имитации внешнего ключа
CREATE OR REPLACE FUNCTION check_institution_exists()
RETURNS TRIGGER AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM educational_institutions WHERE institution_id = NEW.institution_id
       
    ) THEN
        RAISE EXCEPTION 'Referenced institution_id % does not exist', NEW.institution_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- триггер ПЕРЕД ВСТАВКОЙ ИЛИ ОБНОВЛЕНИЕМ на факультетах
CREATE TRIGGER trg_check_institution
BEFORE INSERT OR UPDATE ON faculties
FOR EACH ROW
EXECUTE FUNCTION check_institution_exists();


-- ФУНКЦИЯ ЗАПУСКА: предотвращает УДАЛЕНИЕ родительского файла, если на него ссылаются
CREATE OR REPLACE FUNCTION prevent_deletion_if_referenced()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM faculties WHERE institution_id = OLD.institution_id
    ) THEN
        RAISE EXCEPTION 'Cannot delete institution_id %: still referenced in faculties', OLD.institution_id;
    END IF;
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

-- ТРИГГЕР: Предотвращение УДАЛЕНИЯ
CREATE TRIGGER trg_prevent_deletion
BEFORE DELETE ON educational_institutions
FOR EACH ROW
EXECUTE FUNCTION prevent_deletion_if_referenced();


-- ФУНКЦИЯ ЗАПУСКА: предотвращает обновление institution_id, если на него ссылаются
CREATE OR REPLACE FUNCTION prevent_update_of_referenced_id()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM faculties WHERE institution_id = OLD.institution_id
    ) THEN
        RAISE EXCEPTION 'Cannot update institution_id %: still referenced in faculties', OLD.institution_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ТРИГГЕР: Предотвращает обновление institution_id
CREATE TRIGGER trg_prevent_update
BEFORE UPDATE ON educational_institutions
FOR EACH ROW
WHEN (OLD.institution_id IS DISTINCT FROM NEW.institution_id)
EXECUTE FUNCTION prevent_update_of_referenced_id();


-- Проверка типа учебного заведения
CREATE OR REPLACE FUNCTION validate_institution_type()
RETURNS TRIGGER AS $$
DECLARE
    is_university BOOLEAN;
    is_college BOOLEAN;
BEGIN
    -- Check if ID exists in universities
    SELECT EXISTS (SELECT 1 FROM universities WHERE institution_id = NEW.institution_id) INTO is_university;
    
    -- Check if ID exists in colleges
    SELECT EXISTS (SELECT 1 FROM colleges WHERE institution_id = NEW.institution_id) INTO is_college;
    
    -- If found in educational_institutions but neither in universities nor colleges
    IF NOT is_university AND NOT is_college AND 
       EXISTS (SELECT 1 FROM educational_institutions WHERE institution_id = NEW.institution_id) THEN
        RAISE EXCEPTION 'Institution ID % exists but is neither a university nor a college', NEW.institution_id;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validate_institution_type
BEFORE INSERT OR UPDATE ON faculties
FOR EACH ROW
EXECUTE FUNCTION validate_institution_type();