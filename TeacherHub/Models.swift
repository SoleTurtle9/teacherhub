import Foundation
import SwiftUI

enum AppSection: String, CaseIterable, Identifiable, Codable {
    case dashboard = "Главная"
    case classes = "Классы"
    case students = "Ученики"
    case journal = "Журнал"
    case grades = "Оценки"
    case homework = "Д/З"
    case schedule = "Расписание"
    case lessonMode = "Режим урока"
    case teacherAI = "Teacher AI"
    case taskBank = "Банк заданий"
    case tests = "Тесты и контрольные"
    case materials = "Материалы"
    case backups = "Резервные копии"
    case onlineJournal = "Онлайн-журнал"
    case max = "MAX"
    case settings = "Настройки"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .dashboard: return "house.fill"
        case .classes: return "graduationcap.fill"
        case .students: return "person.2.fill"
        case .journal: return "tablecells.fill"
        case .grades: return "chart.xyaxis.line"
        case .homework: return "clipboard.fill"
        case .schedule: return "calendar"
        case .lessonMode: return "play.circle.fill"
        case .teacherAI: return "sparkles"
        case .taskBank: return "doc.text.fill"
        case .tests: return "checklist"
        case .materials: return "folder.fill"
        case .backups: return "externaldrive.badge.timemachine"
        case .onlineJournal: return "safari.fill"
        case .max: return "message.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

struct SchoolClass: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var parallel: Int
    var colorName: String = "blue"
}

struct Student: Identifiable, Codable, Equatable {
    var id = UUID()
    var fullName: String
    var className: String
    var note: String = ""
    var photoPath: String = ""
}

enum Weekday: String, CaseIterable, Identifiable, Codable {
    case monday = "Понедельник"
    case tuesday = "Вторник"
    case wednesday = "Среда"
    case thursday = "Четверг"
    case friday = "Пятница"

    var id: String { rawValue }

    var short: String {
        switch self {
        case .monday: return "ПН"
        case .tuesday: return "ВТ"
        case .wednesday: return "СР"
        case .thursday: return "ЧТ"
        case .friday: return "ПТ"
        }
    }
}

struct ScheduleItem: Identifiable, Codable, Equatable {
    var id = UUID()
    var day: Weekday
    var time: String
    var className: String
    var topic: String
}

struct GradeItem: Identifiable, Codable, Equatable {
    var id = UUID()
    var studentID: UUID
    var studentName: String
    var className: String
    var value: Int
    var topic: String
    var workType: String
    var date: Date = Date()
}

struct HomeworkItem: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var className: String
    var dueDate: Date = Date()
    var isChecked: Bool = false
    var note: String = ""
}

struct MaterialItem: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var category: String
    var url: String
    var note: String = ""
    var createdAt: Date = Date()
    var isFavorite: Bool = false
    var fileType: String = ""

    init(id: UUID = UUID(), title: String, category: String, url: String, note: String = "", createdAt: Date = Date(), isFavorite: Bool = false, fileType: String = "") {
        self.id = id
        self.title = title
        self.category = category
        self.url = url
        self.note = note
        self.createdAt = createdAt
        self.isFavorite = isFavorite
        self.fileType = fileType
    }

    enum CodingKeys: String, CodingKey {
        case id, title, category, url, note, createdAt, isFavorite, fileType
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        title = try container.decode(String.self, forKey: .title)
        category = try container.decodeIfPresent(String.self, forKey: .category) ?? "Все материалы"
        url = try container.decodeIfPresent(String.self, forKey: .url) ?? ""
        note = try container.decodeIfPresent(String.self, forKey: .note) ?? ""
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date()
        isFavorite = try container.decodeIfPresent(Bool.self, forKey: .isFavorite) ?? false
        fileType = try container.decodeIfPresent(String.self, forKey: .fileType) ?? URL(fileURLWithPath: url).pathExtension.uppercased()
    }
}

struct TaskBankItem: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var examType: String
    var subject: String
    var grade: String
    var topic: String
    var source: String
    var url: String
    var note: String
    var createdAt: Date = Date()
}

struct TestPaperItem: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var className: String
    var topic: String
    var source: String
    var note: String
    var date: Date = Date()
}

struct AIChatRecord: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var prompt: String
    var response: String
    var date: Date = Date()
}

struct JournalLessonEntry: Identifiable, Codable, Equatable {
    var id = UUID()
    var className: String
    var date: Date = Date()
    var topic: String = ""
    var homework: String = ""
    var comment: String = ""
    var presentStudentIDs: [UUID] = []
    var studentNotes: [UUID: String] = [:]

    enum CodingKeys: String, CodingKey {
        case id, className, date, topic, homework, comment, presentStudentIDs, studentNotes
    }

    init(
        id: UUID = UUID(),
        className: String,
        date: Date = Date(),
        topic: String = "",
        homework: String = "",
        comment: String = "",
        presentStudentIDs: [UUID] = [],
        studentNotes: [UUID: String] = [:]
    ) {
        self.id = id
        self.className = className
        self.date = date
        self.topic = topic
        self.homework = homework
        self.comment = comment
        self.presentStudentIDs = presentStudentIDs
        self.studentNotes = studentNotes
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        className = try container.decode(String.self, forKey: .className)
        date = try container.decodeIfPresent(Date.self, forKey: .date) ?? Date()
        topic = try container.decodeIfPresent(String.self, forKey: .topic) ?? ""
        homework = try container.decodeIfPresent(String.self, forKey: .homework) ?? ""
        comment = try container.decodeIfPresent(String.self, forKey: .comment) ?? ""
        presentStudentIDs = try container.decodeIfPresent([UUID].self, forKey: .presentStudentIDs) ?? []
        studentNotes = try container.decodeIfPresent([UUID: String].self, forKey: .studentNotes) ?? [:]
    }
}

struct BackupSnapshot: Codable {
    var version: String
    var date: Date
    var teacherName: String
    var subject: String
    var schoolName: String
    var classes: [SchoolClass]
    var students: [Student]
    var schedule: [ScheduleItem]
    var grades: [GradeItem]
    var homework: [HomeworkItem]
    var materials: [MaterialItem]
    var taskBank: [TaskBankItem]
    var testPapers: [TestPaperItem]
    var aiChats: [AIChatRecord]
    var journalLessons: [JournalLessonEntry] = []
}


struct LessonSession: Codable, Equatable {
    var className: String = ""
    var topic: String = ""
    var secondsLeft: Int = 45 * 60
    var isRunning: Bool = false
}
