// 1.1 Обновление - Изменена дата начала приема в Московский университет
db.educational_institutions.updateOne(
    { name: "Московский государственный университет" },
    { $set: { admission_start_date: new Date("2024-06-15") } }
  );
  
  // 1.2 Удалить - Удалить политологический колледж
  db.educational_institutions.deleteOne(
    { name: "Колледж политических наук" }
  );

// 2.1 Обновление - Добавление новой кафедры в Московский университет
db.educational_institutions.updateOne(
    { name: "Московский государственный университет" },
    { $push: { 
        "faculties.0.departments": {
          name: "Отдел искусственного интеллекта",
          specialization_ids: []
        }
      } 
    }
  );
  
  // 2.2 Удалить - Исключить инженерный факультет из Колледжа автоматизированных технологий.
  db.educational_institutions.updateOne(
    { name: "Колледж автоматизированных технологий" },
    { $unset: { "faculties.0": "" } }
  );



// а. направленности СПО, в которых есть слово "автоматизированный"

  db.specializations.aggregate([
    {
      $lookup: { 
        from: "programs",
        localField: "program_id",
        foreignField: "_id",
        as: "program"
      }
    },
    { $unwind: "$program" },
    {
      $match: {
        name: /автоматизированный/i,  
        "program.level_of_training": "СПО"
      }
    },
    {
      $project: {
        _id: 0,
        specialization: "$name",
        program: "$program.name"
      }
    }
  ])
  
  // б. направление, на которое надо сдавать историю и обществознание
  // Дважды использует одно и то же поле 'required_exams' в проекции
db.programs.find(
    { required_exams: { $all: ["История", "Обществознание"] } },
    { 
      _id: 0, 
      name: 1, 
      code: 1, 
      required_exams: { $slice: 1 }, // Только первый экзамен
      all_exams: "$required_exams"   // Все экзамены
    }
  ).pretty();


  // в. факультет вуза, принимающий на наименьшее количество направлений
  db.educational_institutions.aggregate([
    { $match: { education_level: "вуз" } },
    { $unwind: "$faculties" },
    { $unwind: "$faculties.departments" },
  
    // Первый lookup - получаем специализации
    {
      $lookup: {
        from: "specializations",
        localField: "faculties.departments.specialization_ids",
        foreignField: "_id",
        as: "faculties.department_specializations"
      }
    },
  
    // Второй lookup - получаем программы через специализации
    {
      $lookup: {
        from: "programs",
        localField: "faculties.department_specializations.program_id",
        foreignField: "_id",
        as: "faculties.department_programs"
      }
    },
  
    // Удаляем дубликаты программ (если несколько специализаций относятся к одной программе)
    {
      $addFields: {
        "faculties.unique_programs": {
          $reduce: {
            input: "$faculties.department_programs",
            initialValue: [],
            in: {
              $cond: [
                { $in: ["$$this._id", "$$value._id"] },
                "$$value",
                { $concatArrays: ["$$value", ["$$this"]] }
              ]
            }
          }
        }
      }
    },
  
    // Группировка по факультету и подсчет количества программ
    {
      $group: {
        _id: "$faculties.name",
        university: { $first: "$name" },
        department: { $first: "$faculties.departments.name" },
        program_count: { $sum: { $size: "$faculties.unique_programs" } }, 
        program_names: { $push: "$faculties.unique_programs.name" }
      }
    },
  
    // Нахождение минимального количества программ среди факультетов
    {
      $group: {
        _id: null,
        min_program_count: { $min: "$program_count" },
        faculties: { $push: "$$ROOT" }
      }
    },
  
    // Фильтрация факультетов с минимальным количеством программ
    {
      $project: {
        faculties: {
          $filter: {
            input: "$faculties",
            as: "faculty",
            cond: { $eq: ["$$faculty.program_count", "$min_program_count"] }
          }
        }
      }
    },
  
    // Разворачиваем массив для финального вывода
    { $unwind: "$faculties" },
    { $replaceRoot: { newRoot: "$faculties" } }
  ]);
  





  db.educational_institutions.aggregate([
  { $match: { education_level: "вуз" } },
  { $unwind: "$faculties" },
  { $unwind: "$faculties.departments" },
  // Первый lookup - получаем специализации
  {
    $lookup: {
      from: "specializations",
      localField: "faculties.departments.specialization_ids",
      foreignField: "_id",
      as: "department_specializations"
    }
  },
  // Второй lookup - получаем программы через специализации
  {
    $lookup: {
      from: "programs",
      localField: "department_specializations.program_id",
      foreignField: "_id",
      as: "department_programs"
    }
  },
  // Удаляем дубликаты программ (если несколько специализаций относятся к одной программе)
  {
    $addFields: {
      unique_programs: {
        $reduce: {
          input: "$department_programs",
          initialValue: [],
          in: {
            $cond: [
              { $in: ["$$this._id", "$$value._id"] },
              "$$value",
              { $concatArrays: ["$$value", ["$$this"]] }
            ]
          }
        }
      }
    }
  },
  // Финальная проекция результатов
  {
    $project: {
      _id: 0,
      university: "$name",
      faculty: "$faculties.name",
      department: "$faculties.departments.name",
      program_count: { $size: "$unique_programs" },
      program_names: "$unique_programs.name"
    }
  },
  // Находим факультет с наименьшим количеством программ
  { $sort: { program_count: 1 } },
  { $limit: 1 }
])

   // в. факультет вуза, принимающий на наименьшее количество направлений
   db.educational_institutions.aggregate([
    {
      $match: {
        education_level: "вуз"
      }
    },
    {
      $unwind: "$faculties"
    },
    {
      $unwind: "$faculties.departments"
    },
    {
      $project: {
        name: 1,
        faculty: "$faculties.name",
        department: "$faculties.departments.name",
        specialization_count: {
            $size: { $ifNull: ["$faculties.departments.specialization_ids", []] }///
          }
      }
    },
    {
      $sort: {
        specialization_count: 1//
      }
    },
    {
      $limit: 1
    }
  ])

  // г. колледж, с самым поздним началом приемной компании (max of dates)
db.educational_institutions.aggregate([
    { $match: { education_level: "СПО" } },
    { 
      $group: {
        _id: null,
        max_date: { $max: "$admission_start_date" },
        colleges: { $push: "$$ROOT" }
      } 
    },
    { 
      $project: {
        result: {
          $filter: {
            input: "$colleges",
            as: "college",
            cond: { 
              $eq: ["$$college.admission_start_date", "$max_date"] 
            }
          }
        }
      } 
    },
    { $unwind: "$result" },
    { $replaceRoot: { newRoot: "$result" } }
  ]);
  
  // (д) Направление, на которое не надо сдавать ЕГЭ по математике, но надо по истории
// Здесь мы используем $setDifference, чтобы удалить "Математика" из required_exams, 
// затем фильтруем документы, где в полученной разности содержится "История"
db.programs.aggregate([
    {
      $project: {
        name: 1,
        code: 1,
        required_exams: 1,
        diff: { $setDifference: ["$required_exams", ["Математика"]] }
      }
    },
    {
      $match: { diff: { $in: ["История"] } }
    },
    { $project: { diff: 0 } }
  ]).pretty();
  db.programs.aggregate([
    {
      $project: {
        name: 1,
        code: 1,
        required_exams: 1,
        diff: { $filter:
            {input:"$required_exams",as: "req",
            cond:{  $in: ["$$req",["Математика"]]}
            }	  
      }}
    },
    {
      $match: { required_exams: { $in: ["История"] } }
    },
    {$match:{diff:[]}},
    { $project: { diff: 0 } }
  ]).pretty();

     					