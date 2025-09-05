// Переход в нужную базу данных (убедитесь, что выбрана нужная база, например, use university)

// Создание коллекций
db.createCollection("programs");
db.createCollection("specializations");
db.createCollection("educational_institutions");

// ----------------------
// Вставка программ обучения с пустыми массивами (required_exams)
db.programs.insertMany([
  {
    _id: ObjectId(), // MongoDB сгенерирует ObjectId
    name: "Программная инженерия",
    code: "09.03.04",
    level_of_training: "бакалавриат",
    required_exams: ["Математика", "Информатика"]
  },
  {
    _id: ObjectId(),
    name: "Историко-правовые исследования",
    code: "46.03.01",
    level_of_training: "бакалавриат",
    required_exams: ["История", "Обществознание"]
  },
  {
    _id: ObjectId(),
    name: "Политология",
    code: "41.03.04",
    level_of_training: "бакалавриат",
    required_exams: ["История", "Иностранный язык"]
  },
  {
    _id: ObjectId(),
    name: "Автоматизированные системы управления",
    code: "15.03.04",
    level_of_training: "СПО",
    required_exams: ["Математика", "Физика"]
  }
]);

// ----------------------
// Вставка специализаций с пустыми массивами для будущего заполнения,
// при этом для program_id динамически получаем ObjectId нужной программы
db.specializations.insertMany([
  {
    _id: ObjectId(),
    name: "Разработка программно-информационных систем",
    program_id: db.programs.findOne({ code: "09.03.04" })._id
  },
  {
    _id: ObjectId(),
    name: "автоматизированный системы управления",
    program_id: db.programs.findOne({ code: "15.03.04" })._id
  },
  {
    _id: ObjectId(),
    name: "История и право",
    program_id: db.programs.findOne({ code: "46.03.01" })._id
  },
  {
    _id: ObjectId(),
    name: "Политические системы",
    program_id: db.programs.findOne({ code: "41.03.04" })._id
  }
]);

// ----------------------
// Вставка образовательных учреждений с пустыми массивами для специализаций
db.educational_institutions.insertMany([
  {
    name: "Московский государственный университет",
    education_level: "вуз",
    city: "Москва",
    admission_start_date: new Date("2024-06-01"),
    faculties: [
      {
        name: "Факультет компьютерных наук",
        departments: [
          { 
            name: "Отдел разработки программного обеспечения", 
            specialization_ids: [] // будет заполнено ниже
          }
        ]
      }
    ]
  },
  {
    name: "Колледж автоматизированных технологий",
    education_level: "СПО",
    city: "Санкт-Петербург",
    admission_start_date: new Date("2024-09-15"),
    faculties: [
      {
        name: "Факультет инженерии",
        departments: [
          { 
            name: "Кафедра автоматизированных систем", 
            specialization_ids: []
          }
        ]
      }
    ]
  },
  {
    name: "Университет истории и права",
    education_level: "вуз",
    city: "Казань",
    admission_start_date: new Date("2024-07-01"),
    faculties: [
      {
        name: "Факультет истории",
        departments: [
          { 
            name: "Кафедра историко-правовых исследований", 
            specialization_ids: []
          }
        ]
      }
    ]
  },
  {
    name: "Колледж политических наук",
    education_level: "СПО",
    city: "Новосибирск",
    admission_start_date: new Date("2024-08-01"),
    faculties: [
      {
        name: "Факультет политологии",
        departments: [
          { 
            name: "Кафедра политических систем", 
            specialization_ids: []
          }
        ]
      }
    ]
  }
]);

// ----------------------
// Получение ObjectId специализаций
const spec1 = db.specializations.findOne({ name: "Разработка программно-информационных систем" })._id;
const spec2 = db.specializations.findOne({ name: "автоматизированный системы управления" })._id;
const spec3 = db.specializations.findOne({ name: "История и право" })._id;
const spec4 = db.specializations.findOne({ name: "Политические системы" })._id;

// Обновление образовательных учреждений:
// Для МГУ добавляем специализацию "Разработка программно-информационных систем"
db.educational_institutions.updateOne(
  { name: "Московский государственный университет" },
  { $push: { "faculties.0.departments.0.specialization_ids":  { $each: [spec1, spec2] }} }
);

// Для Колледжа автоматизированных технологий добавляем "Автоматизированные системы управления"
db.educational_institutions.updateOne(
  { name: "Колледж автоматизированных технологий" },
  { $push: { "faculties.0.departments.0.specialization_ids": spec2 } }
);

// Для Университета истории и права добавляем "История и право"
db.educational_institutions.updateOne(
  { name: "Университет истории и права" },
  { $push: { "faculties.0.departments.0.specialization_ids": spec3 } }
);

// Для Колледжа политических наук добавляем "Политические системы"
db.educational_institutions.updateOne(
    { name: "Колледж политических наук" },
    { $push: { "faculties.0.departments.0.specialization_ids": spec4 } }
  );  

// 1. First, let's create a new PROGRAM (not just specialization)
const newProgram = {
    _id: ObjectId(),
    name: "Компьютерные науки",
    code: "09.03.05",
    level_of_training: "бакалавриат",
    required_exams: ["Математика", "Информатика", "Физика"]
  };
  db.programs.insertOne(newProgram);
  
  // 2. Create specializations for this new program
  const newSpecs = [
    {
      _id: ObjectId(),
      name: "Анализ данных",
      program_id: newProgram._id
    },
    {
      _id: ObjectId(),
      name: "Разработка игр",
      program_id: newProgram._id
    }
  ];
  db.specializations.insertMany(newSpecs);
  
  // 3. Add these new specializations ONLY to Московский университет
  db.educational_institutions.updateOne(
    { name: "Московский государственный университет" },
    { 
      $push: { 
        "faculties.0.departments.0.specialization_ids": {
          $each: newSpecs.map(spec => spec._id) // Add both new specializations
        }
      }
    }
  );
  

// Конец файла insert.js
