-- Заполнение таблицы городов
INSERT INTO city (name) VALUES
('Москва'),
('Санкт-Петербург'),
('Казань');

-- Заполнение таблицы учебных заведений (университеты, колледжи и одно общее)
-- Университеты
INSERT INTO universities (name, admission, city_id, accreditation_level) VALUES
('Московский государственный университет', ROW('2023-06-20', '2023-07-25')::admission_period, 1, 'Уровень 1'),
('Санкт-Петербургский политехнический университет', ROW('2023-06-15', '2023-07-20')::admission_period, 2, 'Уровень 1'),
('Казанский федеральный университет', ROW('2023-06-25', '2023-07-30')::admission_period, 3, 'Уровень 2');

-- Колледжи
INSERT INTO colleges (name, admission, city_id, license_number) VALUES
('Московский колледж автоматизации и информационных технологий', ROW('2023-08-01', '2023-08-30')::admission_period, 1, 'ЛИЦ-123'),
('Санкт-Петербургский колледж автоматизированных систем', ROW('2023-08-15', '2023-09-10')::admission_period, 2, 'ЛИЦ-456'),
('Казанский колледж экономики и права', ROW('2023-07-20', '2023-08-15')::admission_period, 3, 'ЛИЦ-789');

-- Общее учебное заведение (не университет и не колледж)
INSERT INTO educational_institutions (name, admission, city_id) VALUES
('Московская школа искусств', ROW('2023-05-15', '2023-06-15')::admission_period, 1);

-- Заполнение таблицы факультетов
INSERT INTO faculties (institution_id, name) VALUES
(1, 'Факультет вычислительной математики и кибернетики'),
(1, 'Исторический факультет'),
(2, 'Инженерно-строительный факультет'),
(3, 'Факультет информационных технологий');

-- Заполнение таблицы кафедр
INSERT INTO department (id_faculties, name) VALUES
(1, 'Кафедра автоматизированных систем управления'),
(1, 'Кафедра системного анализа'),
(2, 'Кафедра отечественной истории'),
(3, 'Кафедра строительных конструкций'),
(4, 'Кафедра программной инженерии');

-- Заполнение таблицы образовательных программ
INSERT INTO programs (code, name, level_of_training) VALUES
('09.03.01', 'Информатика и вычислительная техника', 'Бакалавриат'),
('09.02.07', 'Информационные системы и программирование', 'СПО'),
('09.02.04', 'Автоматизированные системы обработки информации и управления', 'СПО'),
('46.03.01', 'История', 'Бакалавриат'),
('40.03.01', 'Юриспруденция', 'Бакалавриат'),
('08.03.01', 'Строительство', 'Бакалавриат');

-- Заполнение таблицы специализаций
INSERT INTO specializations (id_program, id_department, name) VALUES
(1, 1, 'Автоматизированные системы обработки данных'),
(2, 5, 'Разработчик веб и мультимедийных приложений'),
(3, 1, 'Автоматизированные системы управления'),
(4, 3, 'Отечественная история'),
(5, 3, 'История государства и права'),
(6, 4, 'Промышленное и гражданское строительство');

-- Заполнение таблицы ЕГЭ
INSERT INTO state_exam (name) VALUES
('Математика'),
('История'),
('Обществознание'),
('Русский язык'),
('Информатика');

-- Заполнение связующей таблицы между программами и ЕГЭ
INSERT INTO state_exam_program (id_state_exam, id_programs) VALUES
(1, 1), -- Математика для Информатики и ВТ
(4, 1), -- Русский для Информатики и ВТ
(5, 1), -- Информатика для Информатики и ВТ
(2, 4), -- История для Истории
(3, 4), -- Обществознание для Истории
(4, 4), -- Русский для Истории
(2, 5), -- История для Юриспруденции
(3, 5), -- Обществознание для Юриспруденции
(4, 5), -- Русский для Юриспруденции
(1, 6), -- Математика для Строительства
(4, 6), -- Русский для Строительства
(5, 3), -- Информатика для Автоматизированных систем (СПО)
(4, 3), -- Русский для Автоматизированных систем (СПО)
(2, 3); -- История для Автоматизированных систем (СПО)


-- а. направленности СПО , в которых есть слово автоматизированный 
SELECT p.name AS program, s.name AS specialization
FROM programs p
JOIN specializations s ON p.id_programs = s.id_program
WHERE p.level_of_training = 'СПО' 
AND LOWER(s.name) LIKE '%автоматизированн%';

-- б. направление, на которое надо сдавать историю и обществознание 
SELECT p.id_programs, p.code, p.name
FROM programs AS p
JOIN state_exam_program AS sep1 ON p.id_programs = sep1.id_programs
JOIN state_exam_program AS sep2 ON p.id_programs = sep2.id_programs
JOIN state_exam AS se1 ON sep1.id_state_exam = se1.id_state_exam
JOIN state_exam AS se2 ON sep2.id_state_exam = se2.id_state_exam
WHERE se1.name = 'История'
AND se2.name = 'Обществознание';

-- в. факультет вуза, принимающий на наименьшее количество направлений 
SELECT 
    f.name AS faculty_name,
    f.id_faculties,
    COUNT(DISTINCT s.id_specializations) AS num_specializations
FROM 
    faculties f
JOIN 
    department d ON f.id_faculties = d.id_faculties
JOIN 
    specializations s ON d.id_department = s.id_department
JOIN 
    educational_institutions ei ON f.institution_id = ei.institution_id
WHERE 
    ei.institution_id IN (SELECT institution_id FROM universities)
GROUP BY 
    f.name, f.id_faculties
HAVING 
    COUNT(DISTINCT s.id_specializations) = (
        SELECT MIN(num_spec)
        FROM (
            SELECT COUNT(DISTINCT s2.id_specializations) AS num_spec
            FROM faculties f2
            JOIN department d2 ON f2.id_faculties = d2.id_faculties
            JOIN specializations s2 ON d2.id_department = s2.id_department
            JOIN educational_institutions ei2 ON f2.institution_id = ei2.institution_id
            WHERE ei2.institution_id IN (SELECT institution_id FROM universities)
            GROUP BY f2.id_faculties
        ) AS min_counts
    );


-- г. колледж, с самым поздним началом приемной компании 
WITH latest_admission AS (
    SELECT MAX((admission).start_date) AS max_start_date
    FROM colleges
)
SELECT 
    c.name, 
    (c.admission).start_date
FROM 
    colleges c
JOIN 
    latest_admission la ON (c.admission).start_date = la.max_start_date;

    -- ИЛИ
SELECT 
    name, 
    (admission).start_date
FROM (
    SELECT 
        name, 
        admission,
        RANK() OVER (ORDER BY (admission).start_date DESC) AS date_rank
    FROM 
        colleges
) AS ranked_colleges
WHERE 
    date_rank = 1;

-- д. направление, на которое не надо сдавать ЕГЭ по математике, но надо по истории 
-- Using NOT IN
SELECT DISTINCT p.id_programs, p.name
FROM programs p
JOIN state_exam_program sep1 ON p.id_programs = sep1.id_programs
JOIN state_exam se1 ON sep1.id_state_exam = se1.id_state_exam
WHERE se1.name = 'История'
AND p.id_programs NOT IN (
    SELECT p2.id_programs
    FROM programs p2
    JOIN state_exam_program sep2 ON p2.id_programs = sep2.id_programs
    JOIN state_exam se2 ON sep2.id_state_exam = se2.id_state_exam
    WHERE se2.name = 'Математика'
);

-- Using LEFT JOIN
SELECT DISTINCT p.id_programs, p.name
FROM programs p
JOIN state_exam_program sep_history ON p.id_programs = sep_history.id_programs
JOIN state_exam history_exam ON sep_history.id_state_exam = history_exam.id_state_exam
LEFT JOIN (
    SELECT DISTINCT p2.id_programs
    FROM programs p2
    JOIN state_exam_program sep_math ON p2.id_programs = sep_math.id_programs
    JOIN state_exam math_exam ON sep_math.id_state_exam = math_exam.id_state_exam
    WHERE math_exam.name = 'Математика'
) AS math_programs ON p.id_programs = math_programs.id_programs
WHERE history_exam.name = 'История'
AND math_programs.id_programs IS NULL;

-- Using NOT EXISTS
SELECT p.id_programs, p.name
FROM programs p
JOIN state_exam_program sep_history ON p.id_programs = sep_history.id_programs
JOIN state_exam history_exam ON sep_history.id_state_exam = history_exam.id_state_exam
WHERE history_exam.name = 'История'
AND NOT EXISTS (
    SELECT 1
    FROM state_exam_program sep_math
    JOIN state_exam math_exam ON sep_math.id_state_exam = math_exam.id_state_exam
    WHERE math_exam.name = 'Математика'
    AND sep_math.id_programs = p.id_programs
);


-- 2. Запросы к родительской и дочерней таблицам
-- Запрос только к родительской таблице (education_institutions)
SELECT 
    institution_id, 
    name, 
    (admission).start_date AS admission_start,
    (admission).end_date AS admission_end,
    city_id
FROM only educational_institutions;

-- Запрос только к дочерней таблице (университеты)
SELECT 
    u.institution_id, 
    u.name, 
    u.accreditation_level,
    (u.admission).start_date AS admission_start,
    (u.admission).end_date AS admission_end,
    c.name AS city
FROM universities u
JOIN city c ON u.city_id = c.city_id;

-- Запрос, объединяющий родительские и дочерние данные
SELECT 
    ei.institution_id,
    ei.name,
    CASE
        WHEN u.institution_id IS NOT NULL THEN 'University'
        WHEN co.institution_id IS NOT NULL THEN 'College'
        ELSE 'Other Institution'
    END AS institution_type,
    COALESCE(u.accreditation_level, co.license_number, 'N/A') AS specific_attribute,
    c.name AS city
FROM educational_institutions ei
LEFT JOIN universities u ON ei.institution_id = u.institution_id
LEFT JOIN colleges co ON ei.institution_id = co.institution_id
JOIN city c ON ei.city_id = c.city_id;

-- ИЛИ
SELECT 
    ei.institution_id,
    ei.name,
    c.name AS city,
    -- University-specific columns
    CASE WHEN u.institution_id IS NOT NULL THEN 'University' ELSE NULL END AS is_university,
    u.accreditation_level,
    -- College-specific columns
    CASE WHEN co.institution_id IS NOT NULL THEN 'College' ELSE NULL END AS is_college,
    co.license_number,
    -- Other institution marker
    CASE WHEN u.institution_id IS NULL AND co.institution_id IS NULL 
         THEN 'Other Institution' ELSE NULL END AS is_other
FROM 
    educational_institutions ei
LEFT JOIN 
    universities u ON ei.institution_id = u.institution_id
LEFT JOIN 
    colleges co ON ei.institution_id = co.institution_id
JOIN 
    city c ON ei.city_id = c.city_id;



-- Create function with dummy parameter
CREATE OR REPLACE FUNCTION is_admission_open(ap admission_period, dummy text DEFAULT '')
RETURNS BOOLEAN AS $$
BEGIN
    RETURN CURRENT_DATE BETWEEN (ap).start_date AND (ap).end_date;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- Create binary operator
CREATE OPERATOR |> (
    LEFTARG = admission_period,
    RIGHTARG = text,
    PROCEDURE = is_admission_open
);


SELECT name, admission |> '' AS is_admission_open 
FROM educational_institutions;

SELECT 
    c.name AS city,
    COUNT(*) OVER (PARTITION BY c.name) AS total_institutions,
    COUNT(*) FILTER (WHERE ei.admission |> '') OVER (PARTITION BY c.name) AS currently_open,
    MIN((ei.admission).start_date) OVER (PARTITION BY c.name) AS earliest_start,
    MAX((ei.admission).end_date) OVER (PARTITION BY c.name) AS latest_end,
    ei.name AS institution,
    CASE 
        WHEN ei.admission |> '' THEN 'OPEN (closes in ' || ((ei.admission).end_date - CURRENT_DATE) || ' days)'
        WHEN CURRENT_DATE < (ei.admission).start_date THEN 'NOT YET OPEN (starts in ' || ((ei.admission).start_date - CURRENT_DATE) || ' days)'
        ELSE 'CLOSED'
    END AS admission_status
FROM educational_institutions ei
JOIN city c ON ei.city_id = c.city_id
ORDER BY c.name, admission_status DESC;


-- Подсчитать, во сколько учебных заведений в настоящее время открыт прием
-- Функция перехода состояния, которая обрабатывает наш пользовательский тип
CREATE OR REPLACE FUNCTION count_open_admissions_state(
    current_count integer,
    ap admission_period
) RETURNS integer AS $$
BEGIN
    IF CURRENT_DATE BETWEEN (ap).start_date AND (ap).end_date THEN
        RETURN current_count + 1;
    ELSE
        RETURN current_count;
    END IF;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- Агрегат с использованием нашей пользовательской функции состояния
CREATE AGGREGATE count_open_admissions(admission_period) (
    SFUNC = count_open_admissions_state,
    STYPE = integer,
    INITCOND = '0'
);

-- Количество учебных заведений с открытой приемной комиссией по городам
SELECT 
    c.name AS city,
    count_open_admissions(ei.admission) AS open_institutions
FROM 
    educational_institutions ei
JOIN 
    city c ON ei.city_id = c.city_id
GROUP BY 
    c.name;

-- Вычисляет среднюю продолжительность периодов приема в учебные заведения в данном городе
CREATE OR REPLACE FUNCTION avg_admission_duration_accum(
    numeric[], 
    admission_period
) RETURNS numeric[] AS $$
BEGIN
    RETURN array_append($1, (($2).end_date - ($2).start_date)::numeric);
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION avg_admission_duration_final(numeric[]) 
RETURNS numeric AS $$
BEGIN
    RETURN (SELECT avg(val) FROM unnest($1) AS val);
END;
$$ LANGUAGE plpgsql;

-- Aggregate
CREATE AGGREGATE avg_admission_duration(admission_period) (
    SFUNC = avg_admission_duration_accum,
    STYPE = numeric[],
    FINALFUNC = avg_admission_duration_final,
    INITCOND = '{}'
);

-- Средняя продолжительность приема в зависимости от города
SELECT 
    c.name AS city,
    avg_admission_duration(ei.admission) AS avg_duration_days
FROM 
    educational_institutions ei
JOIN 
    city c ON ei.city_id = c.city_id
GROUP BY 
    c.name;