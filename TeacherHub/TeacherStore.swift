import Foundation
import SwiftUI
import AppKit

final class TeacherStore: ObservableObject {
    @AppStorage("teacherName_v30") var teacherName: String = "Учитель" { didSet { objectWillChange.send() } }
    @AppStorage("subject_v30") var subject: String = "Информатика" { didSet { objectWillChange.send() } }
    @AppStorage("schoolName_v30") var schoolName: String = "Школа" { didSet { objectWillChange.send() } }
    @AppStorage("ollamaURL_v30") var ollamaURL: String = "http://localhost:11434" { didSet { objectWillChange.send() } }
    @AppStorage("ollamaModel_v30") var ollamaModel: String = "qwen3:8b" { didSet { objectWillChange.send() } }
    @AppStorage("lastBackupDate_v30") var lastBackupDate: Double = 0 { didSet { objectWillChange.send() } }
    @AppStorage("didCompleteInitialSetup_v302") var didCompleteInitialSetup: Bool = false { didSet { objectWillChange.send() } }

    @AppStorage("classesJSON_v30") private var classesJSON = ""
    @AppStorage("studentsJSON_v30") private var studentsJSON = ""
    @AppStorage("scheduleJSON_v30") private var scheduleJSON = ""
    @AppStorage("gradesJSON_v30") private var gradesJSON = ""
    @AppStorage("homeworkJSON_v30") private var homeworkJSON = ""
    @AppStorage("materialsJSON_v30") private var materialsJSON = ""
    @AppStorage("taskBankJSON_v30") private var taskBankJSON = ""
    @AppStorage("testPapersJSON_v30") private var testPapersJSON = ""
    @AppStorage("aiChatsJSON_v30") private var aiChatsJSON = ""
    @AppStorage("lessonSessionJSON_v301") private var lessonSessionJSON = ""
    @AppStorage("journalLessonsJSON_v302") private var journalLessonsJSON = ""

    @Published var classes: [SchoolClass] = []
    @Published var students: [Student] = []
    @Published var schedule: [ScheduleItem] = []
    @Published var grades: [GradeItem] = []
    @Published var homework: [HomeworkItem] = []
    @Published var materials: [MaterialItem] = []
    @Published var taskBank: [TaskBankItem] = []
    @Published var testPapers: [TestPaperItem] = []
    @Published var aiChats: [AIChatRecord] = []
    @Published var lessonSession = LessonSession()
    @Published var journalLessons: [JournalLessonEntry] = []

    init() {
        load()
        seedIfNeeded()
    }

    var accent: Color { .blue }

    var greeting: String {
        "Добрый день, \(teacherName)! 👋"
    }

    var lastBackupText: String {
        guard lastBackupDate > 0 else { return "не создавалась" }
        return Date(timeIntervalSince1970: lastBackupDate).formatted(date: .abbreviated, time: .shortened)
    }

    var todayScheduleCount: Int {
        schedule(for: currentWeekday).count
    }

    var homeworkToCheckCount: Int {
        homework.filter { !$0.isChecked }.count
    }

    var currentWeekday: Weekday {
        switch Calendar.current.component(.weekday, from: Date()) {
        case 2: return .monday
        case 3: return .tuesday
        case 4: return .wednesday
        case 5: return .thursday
        case 6: return .friday
        default: return .monday
        }
    }

    func load() {
        classes = decode([SchoolClass].self, from: classesJSON) ?? []
        students = decode([Student].self, from: studentsJSON) ?? []
        schedule = decode([ScheduleItem].self, from: scheduleJSON) ?? []
        grades = decode([GradeItem].self, from: gradesJSON) ?? []
        homework = decode([HomeworkItem].self, from: homeworkJSON) ?? []
        materials = decode([MaterialItem].self, from: materialsJSON) ?? []
        taskBank = decode([TaskBankItem].self, from: taskBankJSON) ?? []
        testPapers = decode([TestPaperItem].self, from: testPapersJSON) ?? []
        aiChats = decode([AIChatRecord].self, from: aiChatsJSON) ?? []
        lessonSession = decode(LessonSession.self, from: lessonSessionJSON) ?? LessonSession()
        journalLessons = decode([JournalLessonEntry].self, from: journalLessonsJSON) ?? []
    }

    func saveAll() {
        classesJSON = encode(classes)
        studentsJSON = encode(students)
        scheduleJSON = encode(schedule)
        gradesJSON = encode(grades)
        homeworkJSON = encode(homework)
        materialsJSON = encode(materials)
        taskBankJSON = encode(taskBank)
        testPapersJSON = encode(testPapers)
        aiChatsJSON = encode(aiChats)
        lessonSessionJSON = encode(lessonSession)
        journalLessonsJSON = encode(journalLessons)
        objectWillChange.send()
    }

    func seedIfNeeded() {
        if classes.isEmpty {
            classes = [
                SchoolClass(name: "7А", parallel: 7),
                SchoolClass(name: "8А", parallel: 8),
                SchoolClass(name: "9А", parallel: 9),
                SchoolClass(name: "10А", parallel: 10),
                SchoolClass(name: "11А", parallel: 11)
            ]
        }
        if students.isEmpty {
            students = [
                Student(fullName: "Иванов Алексей", className: "7А"),
                Student(fullName: "Петрова Мария", className: "8А"),
                Student(fullName: "Сидоров Данил", className: "9А")
            ]
        }
        if taskBank.isEmpty {
            taskBank = [
                TaskBankItem(title: "Открытый банк заданий ФИПИ", examType: "ОГЭ/ЕГЭ", subject: "Информатика", grade: "9–11", topic: "Официальные задания", source: "ФИПИ", url: FIPIService.openBank, note: "Быстрый переход к официальному открытому банку."),
                TaskBankItem(title: "Алгоритмы и программирование", examType: "ОГЭ", subject: "Информатика", grade: "9", topic: "Python / алгоритмы", source: "TeacherHub", url: FIPIService.oge, note: "Сюда можно добавлять свои ссылки и заметки.")
            ]
        }
        saveAll()
    }

    func deleteClass(_ item: SchoolClass) {
        classes.removeAll { $0.id == item.id }
        students.removeAll { $0.className == item.name }
        schedule.removeAll { $0.className == item.name }
        grades.removeAll { $0.className == item.name }
        homework.removeAll { $0.className == item.name }
        saveAll()
    }

    func deleteStudent(_ item: Student) {
        students.removeAll { $0.id == item.id }
        grades.removeAll { $0.studentID == item.id }
        saveAll()
    }

    func deleteSchedule(_ item: ScheduleItem) {
        schedule.removeAll { $0.id == item.id }
        saveAll()
    }

    func deleteGrade(_ item: GradeItem) {
        grades.removeAll { $0.id == item.id }
        saveAll()
    }

    func deleteHomework(_ item: HomeworkItem) {
        homework.removeAll { $0.id == item.id }
        saveAll()
    }

    func deleteMaterial(_ item: MaterialItem) {
        materials.removeAll { $0.id == item.id }
        saveAll()
    }

    func materialsFolder() -> URL {
        let folder = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            .appendingPathComponent("TeacherHub")
            .appendingPathComponent("Materials")
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder
    }

    func openMaterialsFolder() {
        NSWorkspace.shared.open(materialsFolder())
    }

    func importMaterials(from urls: [URL], category: String) {
        let folder = materialsFolder()
        for source in urls {
            let destination = uniqueMaterialURL(for: source.lastPathComponent, in: folder)
            do {
                if source.isFileURL {
                    try? FileManager.default.removeItem(at: destination)
                    try FileManager.default.copyItem(at: source, to: destination)
                }
                let item = MaterialItem(
                    title: source.deletingPathExtension().lastPathComponent,
                    category: category.isEmpty ? "Все материалы" : category,
                    url: destination.path,
                    fileType: source.pathExtension.uppercased()
                )
                materials.insert(item, at: 0)
            } catch {
                continue
            }
        }
        saveAll()
    }

    func refreshMaterialsFromFinder() {
        let folder = materialsFolder()
        let existingPaths = Set(materials.map(\.url))
        let urls = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: [.isDirectoryKey], options: [.skipsHiddenFiles])) ?? []
        for url in urls where !existingPaths.contains(url.path) {
            let values = try? url.resourceValues(forKeys: [.isDirectoryKey])
            guard values?.isDirectory != true else { continue }
            materials.insert(
                MaterialItem(
                    title: url.deletingPathExtension().lastPathComponent,
                    category: "Все материалы",
                    url: url.path,
                    fileType: url.pathExtension.uppercased()
                ),
                at: 0
            )
        }
        saveAll()
    }

    private func uniqueMaterialURL(for fileName: String, in folder: URL) -> URL {
        let base = (fileName as NSString).deletingPathExtension
        let ext = (fileName as NSString).pathExtension
        var candidate = folder.appendingPathComponent(fileName)
        var index = 2
        while FileManager.default.fileExists(atPath: candidate.path) {
            let suffix = ext.isEmpty ? "\(base) \(index)" : "\(base) \(index).\(ext)"
            candidate = folder.appendingPathComponent(suffix)
            index += 1
        }
        return candidate
    }

    func deleteTask(_ item: TaskBankItem) {
        taskBank.removeAll { $0.id == item.id }
        saveAll()
    }

    func deleteTest(_ item: TestPaperItem) {
        testPapers.removeAll { $0.id == item.id }
        saveAll()
    }

    func startLesson(className: String, topic: String, minutes: Int) {
        lessonSession = LessonSession(className: className, topic: topic, secondsLeft: minutes * 60, isRunning: true)
        saveAll()
    }

    func stopLesson() {
        lessonSession.isRunning = false
        saveAll()
    }

    func resetLesson(minutes: Int = 45) {
        lessonSession.secondsLeft = minutes * 60
        lessonSession.isRunning = false
        saveAll()
    }

    func tickLesson() {
        guard lessonSession.isRunning, lessonSession.secondsLeft > 0 else { return }
        lessonSession.secondsLeft -= 1
        if lessonSession.secondsLeft == 0 {
            lessonSession.isRunning = false
        }
        saveAll()
    }

    func checkAIAvailability(completion: @escaping (Bool, String) -> Void) {
        let url: URL
        do {
            url = try OllamaEndpoint.url(baseURL: ollamaURL, apiPath: "/api/tags")
        } catch {
            completion(false, error.localizedDescription)
            return
        }

        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        request.httpMethod = "GET"
        URLSession.shared.dataTask(with: request) { _, response, error in
            DispatchQueue.main.async {
                if let error {
                    completion(false, "Ollama не отвечает: \(error.localizedDescription)")
                    return
                }

                if let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) {
                    completion(true, "Подключено: \(self.ollamaModel)")
                } else {
                    completion(false, "Ollama не отвечает. Запусти ollama serve.")
                }
            }
        }.resume()
    }

    func schedule(for day: Weekday) -> [ScheduleItem] {
        schedule.filter { $0.day == day }.sorted { $0.time < $1.time }
    }

    func students(for className: String) -> [Student] {
        students.filter { $0.className == className }.sorted { $0.fullName < $1.fullName }
    }

    func averageGrade(for className: String) -> Double? {
        let values = grades.filter { $0.className == className }.map { Double($0.value) }
        guard !values.isEmpty else { return nil }
        return values.reduce(0, +) / Double(values.count)
    }

    func averageGrade(for student: Student) -> Double? {
        let values = grades.filter { $0.studentID == student.id }.map { Double($0.value) }
        guard !values.isEmpty else { return nil }
        return values.reduce(0, +) / Double(values.count)
    }

    func lessonEntry(className: String, date: Date) -> JournalLessonEntry {
        if let existing = journalLessons.first(where: { $0.className == className && Calendar.current.isDate($0.date, inSameDayAs: date) }) {
            return existing
        }
        return JournalLessonEntry(className: className, date: date, presentStudentIDs: students(for: className).map(\.id))
    }

    func saveLessonEntry(_ entry: JournalLessonEntry) {
        if let index = journalLessons.firstIndex(where: { $0.id == entry.id || ($0.className == entry.className && Calendar.current.isDate($0.date, inSameDayAs: entry.date)) }) {
            journalLessons[index] = entry
        } else {
            journalLessons.insert(entry, at: 0)
        }
        saveAll()
    }

    func teacherHubContext(scope: String) -> String {
        let classesText = classes.map { "\($0.name): \(students(for: $0.name).count) учеников, средний балл \(averageGrade(for: $0.name).map { String(format: "%.2f", $0) } ?? "нет")" }.joined(separator: "\n")
        let gradesText = grades.prefix(25).map { "\($0.studentName), \($0.className): \($0.value) за \($0.workType) (\($0.topic))" }.joined(separator: "\n")
        let materialsText = materials.prefix(20).map { "\($0.title) [\($0.category)] \($0.note)" }.joined(separator: "\n")
        let homeworkText = homework.prefix(15).map { "\($0.className): \($0.title), до \($0.dueDate.formatted(date: .numeric, time: .omitted))" }.joined(separator: "\n")
        let journalText = journalLessons.prefix(15).map { "\($0.className), \($0.date.formatted(date: .numeric, time: .omitted)): \($0.topic), Д/З: \($0.homework)" }.joined(separator: "\n")

        switch scope {
        case "Класс":
            return "Классы:\n\(classesText)"
        case "Журнал":
            return "Журнал:\n\(journalText)\n\nОценки:\n\(gradesText)"
        case "Материалы":
            return "Материалы:\n\(materialsText)"
        default:
            return """
            Учитель: \(teacherName), предмет: \(subject), школа: \(schoolName)

            Классы:
            \(classesText)

            Журнал:
            \(journalText)

            Оценки:
            \(gradesText)

            Домашние задания:
            \(homeworkText)

            Материалы:
            \(materialsText)
            """
        }
    }

    func askOllama(prompt: String, context: String, completion: @escaping (Result<String, Error>) -> Void) {
        let url: URL
        do {
            url = try OllamaEndpoint.url(baseURL: ollamaURL, apiPath: "/api/generate")
        } catch {
            completion(.failure(error))
            return
        }

        let trimmedModel = ollamaModel.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedModel.isEmpty, trimmedModel.count <= 200 else {
            completion(.failure(TeacherHubError.message("Некорректное имя модели Ollama")))
            return
        }

        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 120)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let fullPrompt = context.isEmpty ? prompt : "Контекст TeacherHub:\n\(context)\n\nЗапрос учителя:\n\(prompt)"
        guard fullPrompt.utf8.count <= 1_000_000 else {
            completion(.failure(TeacherHubError.message("Запрос и контекст слишком большие")))
            return
        }
        request.httpBody = try? JSONSerialization.data(withJSONObject: [
            "model": trimmedModel,
            "prompt": fullPrompt,
            "stream": false
        ])

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error {
                    completion(.failure(error))
                    return
                }
                guard let http = response as? HTTPURLResponse,
                      (200...299).contains(http.statusCode) else {
                    completion(.failure(TeacherHubError.message("Ollama вернул ошибку HTTP")))
                    return
                }
                guard
                    let data, data.count <= 10_000_000,
                    let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                    let response = object["response"] as? String
                else {
                    completion(.failure(TeacherHubError.message("Ollama вернул неожиданный ответ")))
                    return
                }
                completion(.success(response.trimmingCharacters(in: .whitespacesAndNewlines)))
            }
        }.resume()
    }

    func makeBackup() throws -> URL {
        let snapshot = BackupSnapshot(version: "3.0", date: Date(), teacherName: teacherName, subject: subject, schoolName: schoolName, classes: classes, students: students, schedule: schedule, grades: grades, homework: homework, materials: materials, taskBank: taskBank, testPapers: testPapers, aiChats: aiChats, journalLessons: journalLessons)
        let folder = backupFolder()
        let name = "TeacherHub-3.0-\(Int(Date().timeIntervalSince1970)).teacherhub"
        let url = folder.appendingPathComponent(name)
        let data = try JSONEncoder.teacherHub.encode(snapshot)
        try data.write(to: url, options: .atomic)
        lastBackupDate = Date().timeIntervalSince1970
        return url
    }

    func backupFolder() -> URL {
        let folder = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            .appendingPathComponent("TeacherHub")
            .appendingPathComponent("Backups")
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder
    }

    func openBackupFolder() {
        NSWorkspace.shared.open(backupFolder())
    }

    private func encode<T: Encodable>(_ value: T) -> String {
        guard let data = try? JSONEncoder.teacherHub.encode(value) else { return "" }
        return String(data: data, encoding: .utf8) ?? ""
    }

    private func decode<T: Decodable>(_ type: T.Type, from string: String) -> T? {
        guard let data = string.data(using: .utf8), !string.isEmpty else { return nil }
        return try? JSONDecoder.teacherHub.decode(type, from: data)
    }
}

extension JSONEncoder {
    static var teacherHub: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }
}

extension JSONDecoder {
    static var teacherHub: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}
