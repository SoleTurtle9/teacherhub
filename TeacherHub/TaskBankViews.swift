import SwiftUI
import AppKit

struct TaskBankView: View {
    @EnvironmentObject private var store: TeacherStore
    @State private var title = "Задание по информатике"
    @State private var examType = "ОГЭ"
    @State private var subject = "Информатика"
    @State private var grade = "9"
    @State private var topic = "Алгоритмы и программирование"
    @State private var source = "ФИПИ"
    @State private var url = FIPIService.openBank
    @State private var note = ""
    @State private var search = ""

    var filtered: [TaskBankItem] {
        search.isEmpty ? store.taskBank : store.taskBank.filter {
            $0.title.localizedCaseInsensitiveContains(search)
            || $0.topic.localizedCaseInsensitiveContains(search)
            || $0.examType.localizedCaseInsensitiveContains(search)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                CompactMetricCard(title: "Ссылок", value: "\(store.taskBank.count)", detail: "в моём банке", icon: "tray.full.fill", tint: .blue)
                CompactMetricCard(title: "Фильтр", value: "\(filtered.count)", detail: search.isEmpty ? "показаны все" : "найдено", icon: "magnifyingglass", tint: .purple)
                CompactMetricCard(title: "Экзамены", value: examSummary, detail: "ОГЭ / ЕГЭ / другое", icon: "checklist", tint: .green)
                CompactMetricCard(title: "Источник", value: "ФИПИ", detail: "официальные материалы", icon: "safari.fill", tint: .orange)
            }

            Panel(title: "ФИПИ и открытые задания") {
                HStack(spacing: 12) {
                    fipiCard("Открытый банк", "Все задания", "safari.fill", FIPIService.openBank)
                    fipiCard("ОГЭ", "9 класс", "doc.text.fill", FIPIService.oge)
                    fipiCard("ЕГЭ", "11 класс", "graduationcap.fill", FIPIService.ege)
                    fipiCard("Методические", "материалы", "books.vertical.fill", FIPIService.methodical)
                }

                Text("TeacherHub открывает официальные страницы ФИПИ и сохраняет твои локальные ссылки, темы и заметки.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack(alignment: .top, spacing: 16) {
                Panel(title: "Добавить задание/ссылку") {
                    TextField("Название", text: $title)

                    HStack {
                        TextField("Тип", text: $examType)
                        TextField("Класс", text: $grade)
                    }

                    TextField("Предмет", text: $subject)
                    TextField("Тема", text: $topic)
                    TextField("Источник", text: $source)
                    TextField("Ссылка", text: $url)
                    TextField("Заметка", text: $note)

                    HStack {
                        Button("Сохранить") {
                            store.taskBank.insert(TaskBankItem(title: title, examType: examType, subject: subject, grade: grade, topic: topic, source: source, url: url, note: note), at: 0)
                            store.saveAll()
                        }
                        .buttonStyle(.borderedProminent)

                        Button("Найти на ФИПИ") {
                            FIPIService.open(FIPIService.searchURL(query: "\(subject) \(topic) \(examType)"))
                        }
                    }
                }
                .frame(width: 420)

                Panel(title: "Мой банк") {
                    TextField("Поиск...", text: $search)

                    if filtered.isEmpty {
                        EmptyState(text: "Здесь появятся сохранённые задания и ссылки.", icon: "doc.badge.plus")
                            .frame(minHeight: 380)
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 10) {
                                ForEach(filtered) { item in
                                    TaskBankRow(item: item) {
                                        FIPIService.open(item.url)
                                    } onDelete: {
                                        store.deleteTask(item)
                                    }
                                }
                            }
                            .padding(.vertical, 2)
                        }
                        .frame(minHeight: 380)
                    }
                }
            }
        }
    }

    private var examSummary: String {
        let oge = store.taskBank.filter { $0.examType.localizedCaseInsensitiveContains("ОГЭ") }.count
        let ege = store.taskBank.filter { $0.examType.localizedCaseInsensitiveContains("ЕГЭ") }.count
        let other = max(0, store.taskBank.count - oge - ege)
        return "\(oge) / \(ege) / \(other)"
    }

    func fipiCard(_ title: String, _ subtitle: String, _ icon: String, _ url: String) -> some View {
        Button { FIPIService.open(url) } label: {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(.blue)

                Text(title)
                    .font(.headline)

                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                Label("Открыть", systemImage: "arrow.up.right")
                    .font(.caption.bold())
                    .foregroundStyle(.blue)
            }
            .padding()
            .frame(maxWidth: .infinity, minHeight: 145, alignment: .leading)
            .background(Color.secondary.opacity(0.07))
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}

struct TestsAndControlsView: View {
    @EnvironmentObject private var store: TeacherStore
    @State private var title = "Контрольная работа"
    @State private var className = ""
    @State private var topic = "Алгоритмы и программирование"
    @State private var source = "ФИПИ / своя подборка"
    @State private var note = "10 заданий, 45 минут"

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                CompactMetricCard(title: "Контрольных", value: "\(store.testPapers.count)", detail: "в журнале работ", icon: "checklist", tint: .blue)
                CompactMetricCard(title: "Классов", value: "\(classesWithTestsCount)", detail: "с работами", icon: "person.2.fill", tint: .green)
                CompactMetricCard(title: "Последняя", value: latestTestDate, detail: "дата создания", icon: "calendar", tint: .purple)
            }

            HStack(alignment: .top, spacing: 16) {
                Panel(title: "Создать контрольную") {
                    TextField("Название", text: $title)

                    Picker("Класс", selection: $className) {
                        ForEach(store.classes) { Text($0.name).tag($0.name) }
                    }
                    .onAppear { className = store.classes.first?.name ?? "" }

                    TextField("Тема", text: $topic)
                    TextField("Источник", text: $source)
                    TextField("Заметка", text: $note)

                    HStack {
                        Button("Создать") {
                            store.testPapers.insert(TestPaperItem(title: title, className: className, topic: topic, source: source, note: note), at: 0)
                            store.saveAll()
                        }
                        .buttonStyle(.borderedProminent)

                        Button("Открыть ФИПИ") {
                            FIPIService.open(FIPIService.openBank)
                        }

                        Button("Найти задания") {
                            FIPIService.open(FIPIService.searchURL(query: topic))
                        }
                    }
                }
                .frame(width: 420)

                Panel(title: "Контрольные") {
                    if store.testPapers.isEmpty {
                        EmptyState(text: "Создайте первую контрольную, чтобы видеть список работ.", icon: "doc.text.magnifyingglass")
                            .frame(minHeight: 450)
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 10) {
                                ForEach(store.testPapers) { item in
                                    TestPaperRow(item: item) {
                                        FIPIService.open(FIPIService.searchURL(query: item.topic))
                                    } onDelete: {
                                        store.deleteTest(item)
                                    }
                                }
                            }
                            .padding(.vertical, 2)
                        }
                        .frame(minHeight: 450)
                    }
                }
            }
        }
    }

    private var latestTestDate: String {
        guard let latest = store.testPapers.map(\.date).max() else { return "—" }
        return latest.formatted(date: .abbreviated, time: .omitted)
    }

    private var classesWithTestsCount: Int {
        Set(store.testPapers.map(\.className)).count
    }
}

private struct TaskBankRow: View {
    let item: TaskBankItem
    let onOpen: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "doc.text.fill")
                .foregroundStyle(.blue)
                .frame(width: 38, height: 38)
                .background(Color.blue.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 8) {
                    Text(item.title)
                        .font(.headline)
                        .lineLimit(1)
                    Text(item.examType)
                        .font(.caption.bold())
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.secondary.opacity(0.12))
                        .clipShape(Capsule())
                }

                Text("\(item.grade) класс · \(item.subject) · \(item.topic)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                if !item.note.isEmpty {
                    Text(item.note)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }

            Spacer()

            Button(action: onOpen) {
                Image(systemName: "arrow.up.right.square.fill")
            }
            .buttonStyle(.plain)
            .foregroundStyle(.blue)
            .help("Открыть ссылку")

            Button(role: .destructive, action: onDelete) {
                Image(systemName: "trash")
            }
            .buttonStyle(.plain)
            .help("Удалить")
        }
        .padding(12)
        .background(Color.secondary.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

private struct TestPaperRow: View {
    let item: TestPaperItem
    let onOpen: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "checklist")
                .foregroundStyle(.green)
                .frame(width: 38, height: 38)
                .background(Color.green.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 8) {
                    Text(item.title)
                        .font(.headline)
                        .lineLimit(1)
                    Text(item.className)
                        .font(.caption.bold())
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.secondary.opacity(0.12))
                        .clipShape(Capsule())
                }

                Text("\(item.topic) · \(item.source)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                Text(item.note.isEmpty ? item.date.formatted(date: .abbreviated, time: .omitted) : item.note)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            Button("ФИПИ", action: onOpen)
                .buttonStyle(.borderless)

            Button(role: .destructive, action: onDelete) {
                Image(systemName: "trash")
            }
            .buttonStyle(.plain)
            .help("Удалить")
        }
        .padding(12)
        .background(Color.secondary.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
