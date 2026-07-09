import SwiftUI
import AppKit

struct ClassesView: View {
    @EnvironmentObject private var store: TeacherStore
    @State private var name = "7Б"
    @State private var parallel = 7

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Panel(title: "Добавить класс") {
                TextField("Название", text: $name)
                Stepper("Параллель: \(parallel)", value: $parallel, in: 1...11)

                Button("Добавить") {
                    store.classes.append(SchoolClass(name: name, parallel: parallel))
                    store.saveAll()
                }
                .buttonStyle(.borderedProminent)
            }
            .frame(width: 330)

            Panel(title: "Классы") {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 210))], spacing: 12) {
                    ForEach(store.classes) { item in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "graduationcap.fill")
                                    .font(.title2)
                                    .foregroundStyle(.blue)

                                Spacer()

                                Button(role: .destructive) {
                                    store.deleteClass(item)
                                } label: {
                                    Image(systemName: "trash")
                                }
                                .buttonStyle(.plain)
                            }

                            Text(item.name)
                                .font(.title.bold())

                            Text("\(store.students(for: item.name).count) учеников")

                            Text("Средний балл: \(store.averageGrade(for: item.name).map { String(format: "%.2f", $0) } ?? "—")")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding()
                        .background(Color.secondary.opacity(0.07))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                }
            }
        }
    }
}

struct StudentsView: View {
    @EnvironmentObject private var store: TeacherStore
    @State private var fullName = ""
    @State private var className = ""

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Panel(title: "Добавить ученика") {
                TextField("ФИО", text: $fullName)

                Picker("Класс", selection: $className) {
                    ForEach(store.classes) { Text($0.name).tag($0.name) }
                }
                .onAppear { className = store.classes.first?.name ?? "" }

                Button("Добавить") {
                    store.students.append(Student(fullName: fullName.isEmpty ? "Новый ученик" : fullName, className: className))
                    fullName = ""
                    store.saveAll()
                }
                .buttonStyle(.borderedProminent)
            }
            .frame(width: 350)

            Panel(title: "Ученики") {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 250))], spacing: 12) {
                    ForEach(store.students) { student in
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Circle()
                                    .fill(.blue.opacity(0.2))
                                    .frame(width: 52, height: 52)
                                    .overlay(Text(initials(student.fullName)).bold().foregroundStyle(.blue))

                                Spacer()

                                Text(student.className)
                                    .foregroundStyle(.secondary)

                                Button(role: .destructive) {
                                    store.deleteStudent(student)
                                } label: {
                                    Image(systemName: "trash")
                                }
                                .buttonStyle(.plain)
                            }

                            Text(student.fullName)
                                .font(.headline)

                            Text("Средний балл: \(store.averageGrade(for: student).map { String(format: "%.2f", $0) } ?? "—")")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding()
                        .background(Color.secondary.opacity(0.07))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                }
            }
        }
    }

    func initials(_ name: String) -> String {
        name.split(separator: " ").prefix(2).compactMap { $0.first }.map(String.init).joined()
    }
}

struct ScheduleView: View {
    @EnvironmentObject private var store: TeacherStore
    @State private var day: Weekday = .monday
    @State private var time = "08:30–09:15"
    @State private var className = ""
    @State private var topic = "Информатика"

    var body: some View {
        VStack(spacing: 16) {
            Panel(title: "Добавить урок") {
                HStack {
                    Picker("День", selection: $day) {
                        ForEach(Weekday.allCases) { Text($0.rawValue).tag($0) }
                    }

                    TextField("Время", text: $time)
                        .frame(width: 130)

                    Picker("Класс", selection: $className) {
                        ForEach(store.classes) { Text($0.name).tag($0.name) }
                    }
                    .frame(width: 120)
                    .onAppear { className = store.classes.first?.name ?? "" }

                    TextField("Тема", text: $topic)

                    Button("Добавить") {
                        store.schedule.append(ScheduleItem(day: day, time: time, className: className, topic: topic))
                        store.saveAll()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }

            Panel(title: "Расписание") {
                HStack(alignment: .top, spacing: 12) {
                    ForEach(Weekday.allCases) { weekday in
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text(weekday.short)
                                    .font(.title2.bold())

                                Spacer()

                                Text("\(store.schedule(for: weekday).count)")
                                    .font(.caption.bold())
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(.blue.opacity(0.15))
                                    .clipShape(Capsule())
                            }

                            Divider()

                            ForEach(store.schedule(for: weekday)) { item in
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text(item.time)
                                            .font(.caption.bold())
                                            .foregroundStyle(.blue)

                                        Spacer()

                                        Button(role: .destructive) {
                                            store.deleteSchedule(item)
                                        } label: {
                                            Image(systemName: "trash")
                                        }
                                        .buttonStyle(.plain)
                                    }

                                    Text(item.className)
                                        .font(.headline)

                                    Text(item.topic)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                .padding(9)
                                .background(Color.blue.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            }

                            Spacer()
                        }
                        .padding()
                        .frame(maxWidth: .infinity, minHeight: 380, alignment: .top)
                        .background(Color.secondary.opacity(0.06))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                }
            }
        }
    }
}

struct GradesView: View {
    @EnvironmentObject private var store: TeacherStore
    @State private var studentID = UUID()
    @State private var value = 5
    @State private var topic = "Практическая работа"
    @State private var workType = "Ответ"
    @State private var gradeDate = Date()
    @State private var filterClass = "Все"
    @State private var searchText = ""

    var selectedStudent: Student? { store.students.first(where: { $0.id == studentID }) ?? store.students.first }

    var filteredGrades: [GradeItem] {
        let byClass = filterClass == "Все" ? store.grades : store.grades.filter { $0.className == filterClass }
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let filtered = query.isEmpty ? byClass : byClass.filter {
            $0.studentName.lowercased().contains(query)
            || $0.topic.lowercased().contains(query)
            || $0.workType.lowercased().contains(query)
        }
        return filtered.sorted { $0.date > $1.date }
    }

    private var averageText: String {
        guard !filteredGrades.isEmpty else { return "—" }
        let average = filteredGrades.map { Double($0.value) }.reduce(0, +) / Double(filteredGrades.count)
        return String(format: "%.2f", average)
    }

    private var topStudentText: String {
        let grouped = Dictionary(grouping: filteredGrades, by: \.studentName)
        let best = grouped.compactMap { name, grades -> (String, Double)? in
            guard !grades.isEmpty else { return nil }
            let average = grades.map { Double($0.value) }.reduce(0, +) / Double(grades.count)
            return (name, average)
        }
        .sorted { $0.1 > $1.1 }
        .first
        return best.map { "\($0.0) · \(String(format: "%.2f", $0.1))" } ?? "—"
    }

    private var recentLowCount: Int {
        filteredGrades.filter { $0.value <= 3 }.count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                GradeMetricCard(title: "Оценок", value: "\(filteredGrades.count)", detail: filterClass, icon: "number.circle.fill", tint: .blue)
                GradeMetricCard(title: "Средний балл", value: averageText, detail: "по текущему фильтру", icon: "chart.line.uptrend.xyaxis", tint: .green)
                GradeMetricCard(title: "Нужны внимание", value: "\(recentLowCount)", detail: "оценки 1-3", icon: "exclamationmark.triangle.fill", tint: .orange)
                GradeMetricCard(title: "Лучший результат", value: topStudentText, detail: "средний балл ученика", icon: "star.fill", tint: .purple)
            }

            HStack(alignment: .top, spacing: 16) {
                Panel(title: "Новая оценка") {
                    if store.students.isEmpty {
                        EmptyState(text: "Добавьте учеников, чтобы выставлять оценки.", icon: "person.badge.plus")
                    } else {
                        Picker("Ученик", selection: $studentID) {
                            ForEach(store.students) { Text("\($0.fullName) — \($0.className)").tag($0.id) }
                        }
                        .onAppear { syncSelectedStudent() }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Оценка")
                                .font(.caption.bold())
                                .foregroundStyle(.secondary)

                            HStack(spacing: 8) {
                                ForEach(1...5, id: \.self) { gradeValue in
                                    Button {
                                        value = gradeValue
                                    } label: {
                                        Text("\(gradeValue)")
                                            .font(.headline)
                                            .frame(width: 38, height: 34)
                                            .background(value == gradeValue ? gradeColor(gradeValue).opacity(0.95) : Color.secondary.opacity(0.11))
                                            .foregroundStyle(value == gradeValue ? .white : .primary)
                                            .clipShape(RoundedRectangle(cornerRadius: 10))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        TextField("Тема", text: $topic)
                        TextField("Тип работы", text: $workType)
                        DatePicker("Дата", selection: $gradeDate, displayedComponents: .date)

                        Button {
                            addGrade()
                        } label: {
                            Label("Добавить оценку", systemImage: "plus.circle.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(selectedStudent == nil)
                    }
                }
                .frame(width: 360)

                Panel(title: "Журнал оценок") {
                    HStack(spacing: 12) {
                        Picker("Класс", selection: $filterClass) {
                            Text("Все").tag("Все")
                            ForEach(store.classes) { Text($0.name).tag($0.name) }
                        }
                        .frame(width: 180)

                        TextField("Поиск по ученику, теме или типу", text: $searchText)
                            .textFieldStyle(.roundedBorder)

                        Button {
                            searchText = ""
                            filterClass = "Все"
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(.secondary)
                        .help("Сбросить фильтры")
                    }

                    if filteredGrades.isEmpty {
                        EmptyState(text: "Здесь появятся оценки по выбранным фильтрам.", icon: "chart.xyaxis.line")
                            .frame(minHeight: 360)
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 10) {
                                ForEach(filteredGrades) { grade in
                                    GradeRowCard(grade: grade, average: averageForStudent(id: grade.studentID)) {
                                        store.deleteGrade(grade)
                                    }
                                }
                            }
                            .padding(.vertical, 2)
                        }
                        .frame(minHeight: 430)
                    }
                }
            }
        }
        .onAppear { syncSelectedStudent() }
        .onChange(of: store.students) { _, _ in syncSelectedStudent() }
    }

    private func syncSelectedStudent() {
        guard let first = store.students.first else { return }
        if !store.students.contains(where: { $0.id == studentID }) {
            studentID = first.id
        }
    }

    private func addGrade() {
        guard let student = selectedStudent else { return }
        let cleanTopic = topic.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanWorkType = workType.trimmingCharacters(in: .whitespacesAndNewlines)
        store.grades.append(
            GradeItem(
                studentID: student.id,
                studentName: student.fullName,
                className: student.className,
                value: value,
                topic: cleanTopic.isEmpty ? "Урок" : cleanTopic,
                workType: cleanWorkType.isEmpty ? "Ответ" : cleanWorkType,
                date: gradeDate
            )
        )
        store.saveAll()
    }

    private func averageForStudent(id: UUID) -> String {
        guard let student = store.students.first(where: { $0.id == id }),
              let average = store.averageGrade(for: student) else {
            return "—"
        }
        return String(format: "%.2f", average)
    }

    private func gradeColor(_ grade: Int) -> Color {
        switch grade {
        case 5: return .green
        case 4: return .blue
        case 3: return .orange
        default: return .red
        }
    }
}

private struct GradeMetricCard: View {
    let title: String
    let value: String
    let detail: String
    let icon: String
    let tint: Color

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(tint)
                .frame(width: 38, height: 38)
                .background(tint.opacity(0.14))
                .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.title3.bold())
                    .lineLimit(1)
                Text(detail)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 88)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}

private struct GradeRowCard: View {
    let grade: GradeItem
    let average: String
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Text("\(grade.value)")
                .font(.title.bold())
                .foregroundStyle(.white)
                .frame(width: 54, height: 54)
                .background(color.opacity(0.95))
                .clipShape(RoundedRectangle(cornerRadius: 14))

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text(grade.studentName)
                        .font(.headline)
                        .lineLimit(1)
                    Text(grade.className)
                        .font(.caption.bold())
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.secondary.opacity(0.12))
                        .clipShape(Capsule())
                }

                Text("\(grade.workType) · \(grade.topic)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 6) {
                Text(grade.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("ср. \(average)")
                    .font(.caption.bold())
                    .foregroundStyle(color)
            }

            Button(role: .destructive, action: onDelete) {
                Image(systemName: "trash")
            }
            .buttonStyle(.borderless)
            .help("Удалить оценку")
        }
        .padding(12)
        .background(Color.secondary.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var color: Color {
        switch grade.value {
        case 5: return .green
        case 4: return .blue
        case 3: return .orange
        default: return .red
        }
    }
}

struct JournalView: View {
    private enum JournalMode: String, CaseIterable, Identifiable {
        case lesson = "Урок"
        case dates = "По датам"

        var id: String { rawValue }
    }

    @EnvironmentObject private var store: TeacherStore
    @State private var selectedClass = ""
    @State private var lessonDate = Date()
    @State private var topic = ""
    @State private var homework = ""
    @State private var comment = ""
    @State private var presentIDs: Set<UUID> = []
    @State private var studentNotes: [UUID: String] = [:]
    @State private var workType = "Практическая работа"
    @State private var journalMode: JournalMode = .lesson
    @State private var showOnlyAbsent = false
    @State private var showOnlyWithoutGrades = false
    @State private var selectedStudent: Student?

    private var students: [Student] {
        store.students(for: selectedClass)
    }

    private var gradesForLesson: [GradeItem] {
        store.grades.filter { $0.className == selectedClass && Calendar.current.isDate($0.date, inSameDayAs: lessonDate) }
    }

    private var average: Double? {
        let values = gradesForLesson.map { Double($0.value) }
        guard !values.isEmpty else { return nil }
        return values.reduce(0, +) / Double(values.count)
    }

    private var filteredStudents: [Student] {
        students.filter { student in
            if showOnlyAbsent && presentIDs.contains(student.id) {
                return false
            }
            if showOnlyWithoutGrades && gradeForStudent(student) != nil {
                return false
            }
            return true
        }
    }

    private var presentCount: Int {
        presentIDs.intersection(Set(students.map(\.id))).count
    }

    private var gradedCount: Int {
        Set(gradesForLesson.map(\.studentID)).count
    }

    private var needsAttention: [Student] {
        students.filter { student in
            !presentIDs.contains(student.id) || gradeForStudent(student)?.value ?? 0 <= 3
        }
    }

    private var journalDates: [Date] {
        let lessonDates = store.journalLessons
            .filter { $0.className == selectedClass }
            .map { Calendar.current.startOfDay(for: $0.date) }
        let gradeDates = store.grades
            .filter { $0.className == selectedClass }
            .map { Calendar.current.startOfDay(for: $0.date) }
        let uniqueDates = Set(lessonDates + gradeDates)
        let sorted = uniqueDates.sorted()
        return Array(sorted.suffix(10))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            lessonHeader

            if journalMode == .lesson {
                HStack(alignment: .top, spacing: 18) {
                    journalTable

                    attentionPanel
                        .frame(width: 320)
                }
            } else {
                dateGridPanel
            }
        }
        .sheet(item: $selectedStudent) { student in
            JournalStudentDetailSheet(
                student: student,
                selectedClass: selectedClass,
                journalDates: journalDates,
                grades: store.grades.filter { $0.studentID == student.id && $0.className == selectedClass },
                lessons: store.journalLessons.filter { $0.className == selectedClass }
            )
        }
        .onAppear {
            if selectedClass.isEmpty {
                selectedClass = store.classes.first?.name ?? ""
            }
            loadLesson()
        }
    }

    private var lessonHeader: some View {
        Panel(title: "Электронный журнал") {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top, spacing: 12) {
                    Picker("Режим", selection: $journalMode) {
                        ForEach(JournalMode.allCases) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 210)

                    Picker("Класс", selection: $selectedClass) {
                        ForEach(store.classes) { Text($0.name).tag($0.name) }
                    }
                    .frame(width: 160)
                    .onChange(of: selectedClass) { _, _ in loadLesson() }

                    DatePicker("Дата", selection: $lessonDate, displayedComponents: .date)
                        .frame(width: 170)
                        .onChange(of: lessonDate) { _, _ in loadLesson() }

                    TextField("Тема урока", text: $topic)

                    TextField("Тип работы", text: $workType)
                        .frame(width: 200)
                }

                if journalMode == .lesson {
                    HStack(alignment: .top, spacing: 12) {
                        TextField("Домашнее задание", text: $homework)
                        TextField("Комментарий к уроку", text: $comment)
                    }
                }

                HStack(spacing: 10) {
                    statPill("\(students.count) учеников", icon: "person.2.fill", tint: .blue)
                    statPill("\(presentCount) были", icon: "checkmark.circle.fill", tint: .green)
                    statPill("\(gradedCount) оценок", icon: "list.clipboard.fill", tint: .orange)
                    statPill("\(journalDates.count) уроков", icon: "calendar", tint: .indigo)
                    statPill("\(studentsInRisk.count) в зоне внимания", icon: "exclamationmark.triangle.fill", tint: .red)
                    statPill("средний \(average.map { String(format: "%.2f", $0) } ?? "—")", icon: "chart.bar.fill", tint: .mint)

                    Spacer()

                    Button("Из прошлого урока") { fillFromLastLesson() }
                        .buttonStyle(.bordered)

                    Button("Экспорт") { exportCSV() }
                        .buttonStyle(.bordered)

                    Button("Сохранить") { saveLesson() }
                        .buttonStyle(.borderedProminent)
                }

                if journalMode == .lesson {
                    HStack(spacing: 10) {
                        quickToggleButton(
                            title: "Все присутствуют",
                            icon: "checkmark.circle",
                            active: presentCount == students.count && !students.isEmpty
                        ) {
                            markAllPresent()
                        }

                        quickToggleButton(
                            title: "Отсутствующие",
                            icon: "person.crop.circle.badge.xmark",
                            active: showOnlyAbsent
                        ) {
                            showOnlyAbsent.toggle()
                        }

                        quickToggleButton(
                            title: "Без оценки",
                            icon: "minus.circle",
                            active: showOnlyWithoutGrades
                        ) {
                            showOnlyWithoutGrades.toggle()
                        }

                        quickToggleButton(
                            title: "Очистить оценки",
                            icon: "eraser",
                            active: false
                        ) {
                            clearLessonGrades()
                        }
                    }
                } else {
                    Text("В режиме по датам можно быстро просматривать оценки за последние уроки класса и открывать нужный урок для точной правки.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var dateGridPanel: some View {
        Panel(title: "Журнал по датам") {
            if students.isEmpty {
                EmptyState(text: "В выбранном классе пока нет учеников.", icon: "person.2")
            } else if journalDates.isEmpty {
                EmptyState(text: "Для этого класса пока нет сохраненных уроков или оценок.", icon: "calendar")
            } else {
                ScrollView([.horizontal, .vertical]) {
                    VStack(spacing: 0) {
                        HStack(spacing: 8) {
                            Text("Ученик")
                                .font(.headline)
                                .frame(width: 230, alignment: .leading)

                            ForEach(journalDates, id: \.self) { date in
                                Button {
                                    lessonDate = date
                                    loadLesson()
                                    journalMode = .lesson
                                } label: {
                                    VStack(spacing: 4) {
                                        Text(date.formatted(.dateTime.day()))
                                            .font(.headline)
                                        Text(date.formatted(.dateTime.month(.abbreviated)))
                                            .font(.caption)
                                        Text(topicForDate(date))
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                            .lineLimit(2)
                                            .multilineTextAlignment(.center)
                                    }
                                    .frame(width: 82, height: 64)
                                    .background(Calendar.current.isDate(date, inSameDayAs: lessonDate) ? Color.blue.opacity(0.14) : Color.secondary.opacity(0.06))
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                }
                                .buttonStyle(.plain)
                            }

                            Text("Оценок")
                                .font(.headline)
                                .frame(width: 72)
                            Text("Проп.")
                                .font(.headline)
                                .frame(width: 72)
                            Text("Риск")
                                .font(.headline)
                                .frame(width: 80)
                            Text("Средний")
                                .font(.headline)
                                .frame(width: 84)
                        }
                        .padding(.bottom, 12)

                        Divider()

                        ForEach(students) { student in
                            HStack(spacing: 8) {
                                Button {
                                    selectedStudent = student
                                } label: {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(student.fullName)
                                            .font(.headline)
                                        Text(student.className)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    .frame(width: 230, alignment: .leading)
                                }
                                .buttonStyle(.plain)

                                ForEach(journalDates, id: \.self) { date in
                                    dateGradeCell(student: student, date: date)
                                }

                                Text("\(gradeCountForStudent(student))")
                                    .font(.headline)
                                    .frame(width: 72)

                                Text("\(absenceCountForStudent(student))")
                                    .font(.headline)
                                    .foregroundStyle(absenceCountForStudent(student) > 0 ? .orange : .secondary)
                                    .frame(width: 72)

                                Text(riskBadgeTitle(for: student))
                                    .font(.caption.bold())
                                    .foregroundStyle(riskColor(for: student))
                                    .frame(width: 80, height: 28)
                                    .background(riskColor(for: student).opacity(0.12))
                                    .clipShape(RoundedRectangle(cornerRadius: 8))

                                Text(store.averageGrade(for: student).map { String(format: "%.2f", $0) } ?? "—")
                                    .font(.headline)
                                    .foregroundStyle(riskColor(for: student))
                                    .frame(width: 84)
                            }
                            .padding(.vertical, 8)

                            Divider()
                        }
                    }
                }
            }
        }
    }

    private func exportCSV() {
        let rows = ["Дата;Класс;Ученик;Присутствие;Оценка;Тип;Тема;ДЗ;Комментарий;Заметка"] + students.map { student in
            let mark = gradesForLesson.first(where: { $0.studentID == student.id })
            let presence = presentIDs.contains(student.id) ? "был" : "нет"
            let note = studentNotes[student.id, default: ""]
            return "\(lessonDate.formatted(date: .numeric, time: .omitted));\(selectedClass);\(student.fullName);\(presence);\(mark.map { "\($0.value)" } ?? "");\(mark?.workType ?? "");\(topic);\(homework);\(comment);\(note)"
        }

        let text = rows.joined(separator: "\n")
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!.appendingPathComponent("TeacherHub-Journal-\(selectedClass).csv")
        try? text.write(to: url, atomically: true, encoding: .utf8)
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }

    private var journalTable: some View {
        Panel(title: "Ученики на уроке") {
            if students.isEmpty {
                EmptyState(text: "В выбранном классе пока нет учеников.", icon: "person.2")
            } else {
                VStack(spacing: 0) {
                    HStack(spacing: 12) {
                        Text("Ученик").frame(maxWidth: .infinity, alignment: .leading)
                        Text("Был").frame(width: 74)
                        Text("Оценка").frame(width: 182)
                        Text("Средний").frame(width: 84)
                        Text("Заметка").frame(width: 220, alignment: .leading)
                    }
                    .font(.headline)
                    .padding(.bottom, 12)

                    Divider()

                    if filteredStudents.isEmpty {
                        EmptyState(text: "По текущим фильтрам учеников не найдено.", icon: "line.3.horizontal.decrease.circle")
                            .frame(minHeight: 420)
                    } else {
                        ScrollView {
                            VStack(spacing: 0) {
                                ForEach(filteredStudents) { student in
                                    journalRow(student)
                                    Divider()
                                }
                            }
                        }
                        .frame(minHeight: 420)
                    }
                }
            }
        }
    }

    private func journalRow(_ student: Student) -> some View {
        let lessonGrade = gradeForStudent(student)
        let averageGrade = store.averageGrade(for: student).map { String(format: "%.2f", $0) } ?? "—"

        return HStack(spacing: 12) {
            Button {
                selectedStudent = student
            } label: {
                VStack(alignment: .leading, spacing: 4) {
                    Text(student.fullName)
                        .font(.headline)
                    Text(student.className)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)

            Button {
                togglePresence(student.id)
            } label: {
                Image(systemName: presentIDs.contains(student.id) ? "checkmark.circle.fill" : "xmark.circle")
                    .foregroundStyle(presentIDs.contains(student.id) ? .green : .orange)
                    .font(.title3)
                    .frame(width: 74)
            }
            .buttonStyle(.plain)

            HStack(spacing: 6) {
                gradeButton("—", selected: lessonGrade == nil) {
                    clearGrade(for: student)
                }

                ForEach([2, 3, 4, 5], id: \.self) { value in
                    gradeButton("\(value)", selected: lessonGrade?.value == value) {
                        setGrade(value, for: student)
                    }
                }
            }
            .frame(width: 182)

            Text(averageGrade)
                .font(.headline)
                .foregroundStyle((lessonGrade?.value ?? 5) >= 4 ? .green : .orange)
                .frame(width: 84)

            TextField("Короткая заметка", text: noteBinding(for: student))
                .textFieldStyle(.roundedBorder)
                .frame(width: 220)
        }
        .padding(.vertical, 10)
    }

    private var attentionPanel: some View {
        Panel(title: "Нужно внимание") {
            if needsAttention.isEmpty {
                EmptyState(text: "Сегодня все отмечены и без явных сигналов.", icon: "checkmark.circle")
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(needsAttention.prefix(6)) { student in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(student.fullName)
                                    .font(.headline)
                                Spacer()
                                if !presentIDs.contains(student.id) {
                                    Label("нет", systemImage: "xmark.circle.fill")
                                        .foregroundStyle(.orange)
                                        .font(.caption.bold())
                                } else if let grade = gradeForStudent(student), grade.value <= 3 {
                                    Label("\(grade.value)", systemImage: "exclamationmark.circle.fill")
                                        .foregroundStyle(.red)
                                        .font(.caption.bold())
                                }
                            }

                            Text(attentionText(for: student))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(10)
                        .background(Color.secondary.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
        }
    }

    private var studentsInRisk: [Student] {
        students.filter { isStudentAtRisk($0) }
    }

    private func loadLesson() {
        guard !selectedClass.isEmpty else { return }
        let entry = store.lessonEntry(className: selectedClass, date: lessonDate)
        topic = entry.topic
        homework = entry.homework
        comment = entry.comment
        presentIDs = Set(entry.presentStudentIDs.isEmpty ? students.map(\.id) : entry.presentStudentIDs)
        studentNotes = entry.studentNotes
    }

    private func saveLesson() {
        let entry = JournalLessonEntry(className: selectedClass, date: lessonDate, topic: topic, homework: homework, comment: comment, presentStudentIDs: Array(presentIDs), studentNotes: studentNotes.filter { !$0.value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty })
        store.saveLessonEntry(entry)
    }

    private func fillFromLastLesson() {
        guard let last = store.journalLessons
            .filter({ $0.className == selectedClass && $0.date < lessonDate })
            .sorted(by: { $0.date > $1.date })
            .first else { return }
        topic = last.topic
        homework = last.homework
        comment = last.comment
        presentIDs = Set(students.map(\.id))
        studentNotes = last.studentNotes
        saveLesson()
    }

    private func togglePresence(_ id: UUID) {
        if presentIDs.contains(id) {
            presentIDs.remove(id)
        } else {
            presentIDs.insert(id)
        }
        saveLesson()
    }

    private func markAllPresent() {
        presentIDs = Set(students.map(\.id))
        saveLesson()
    }

    private func clearLessonGrades() {
        store.grades.removeAll {
            $0.className == selectedClass &&
            Calendar.current.isDate($0.date, inSameDayAs: lessonDate) &&
            $0.workType == workType
        }
        store.saveAll()
    }

    private func gradeForStudent(_ student: Student) -> GradeItem? {
        gradeForStudent(student, on: lessonDate, workType: workType)
    }

    private func gradeForStudent(_ student: Student, on date: Date, workType: String? = nil) -> GradeItem? {
        store.grades.first {
            $0.studentID == student.id &&
            Calendar.current.isDate($0.date, inSameDayAs: date) &&
            (workType == nil || $0.workType == workType)
        }
    }

    private func setGrade(_ value: Int, for student: Student) {
        if let index = store.grades.firstIndex(where: { $0.studentID == student.id && Calendar.current.isDate($0.date, inSameDayAs: lessonDate) && $0.workType == workType }) {
            store.grades[index].value = value
            store.grades[index].topic = topic
        } else {
            store.grades.append(GradeItem(studentID: student.id, studentName: student.fullName, className: student.className, value: value, topic: topic.isEmpty ? "Урок" : topic, workType: workType, date: lessonDate))
        }
        saveLesson()
        store.saveAll()
    }

    private func clearGrade(for student: Student) {
        store.grades.removeAll {
            $0.studentID == student.id &&
            Calendar.current.isDate($0.date, inSameDayAs: lessonDate) &&
            $0.workType == workType
        }
        store.saveAll()
    }

    private func noteBinding(for student: Student) -> Binding<String> {
        Binding(
            get: { studentNotes[student.id, default: ""] },
            set: { newValue in
                let trimmed = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
                if trimmed.isEmpty {
                    studentNotes.removeValue(forKey: student.id)
                } else {
                    studentNotes[student.id] = newValue
                }
                saveLesson()
            }
        )
    }

    private func statPill(_ title: String, icon: String, tint: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
            Text(title)
                .font(.subheadline.weight(.semibold))
        }
        .foregroundStyle(tint)
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(tint.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private func quickToggleButton(title: String, icon: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .foregroundStyle(active ? .white : .primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .frame(minWidth: 0)
                .background(active ? Color.blue : Color.secondary.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
    }

    private func gradeButton(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .frame(width: 30, height: 30)
                .foregroundStyle(selected ? .white : .primary)
                .background(selected ? Color.blue : Color.secondary.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
    }

    private func dateGradeCell(student: Student, date: Date) -> some View {
        let grade = gradeForStudent(student, on: date)
        let isPresent = lessonPresence(student.id, on: date)
        let isCurrentDate = Calendar.current.isDate(date, inSameDayAs: lessonDate)

        return Menu {
            Button("Открыть урок") {
                lessonDate = date
                loadLesson()
                journalMode = .lesson
            }

            Divider()

            ForEach([2, 3, 4, 5], id: \.self) { value in
                Button("Поставить \(value)") {
                    lessonDate = date
                    loadLesson()
                    setGrade(value, for: student)
                }
            }

            Button("Очистить оценку") {
                lessonDate = date
                loadLesson()
                clearGrade(for: student)
            }

            Divider()

            Button(isPresent ? "Отметить отсутствующим" : "Отметить присутствующим") {
                lessonDate = date
                loadLesson()
                togglePresence(student.id)
            }
        } label: {
            Text(dateCellTitle(for: student, date: date, grade: grade, isPresent: isPresent))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(dateCellColor(grade: grade, isPresent: isPresent))
                .frame(width: 82, height: 36)
                .background(isCurrentDate ? Color.blue.opacity(0.14) : Color.secondary.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .menuStyle(.borderlessButton)
        .fixedSize()
    }

    private func attentionText(for student: Student) -> String {
        if !presentIDs.contains(student.id) {
            return "Отмечен как отсутствующий на уроке \(lessonDate.formatted(date: .numeric, time: .omitted))."
        }
        if let grade = gradeForStudent(student), grade.value <= 3 {
            return "Оценка \(grade.value) за \(workType.lowercased()). Средний балл: \(store.averageGrade(for: student).map { String(format: "%.2f", $0) } ?? "—")."
        }
        return studentNotes[student.id, default: "Есть заметка по уроку."]
    }

    private func lessonPresence(_ studentID: UUID, on date: Date) -> Bool {
        if let entry = store.journalLessons.first(where: {
            $0.className == selectedClass && Calendar.current.isDate($0.date, inSameDayAs: date)
        }) {
            if entry.presentStudentIDs.isEmpty {
                return true
            }
            return entry.presentStudentIDs.contains(studentID)
        }
        return true
    }

    private func lessonForDate(_ date: Date) -> JournalLessonEntry? {
        store.journalLessons.first {
            $0.className == selectedClass && Calendar.current.isDate($0.date, inSameDayAs: date)
        }
    }

    private func topicForDate(_ date: Date) -> String {
        let topic = lessonForDate(date)?.topic.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return topic.isEmpty ? "Без темы" : String(topic.prefix(24))
    }

    private func gradeCountForStudent(_ student: Student) -> Int {
        store.grades.filter { $0.studentID == student.id && $0.className == selectedClass }.count
    }

    private func absenceCountForStudent(_ student: Student) -> Int {
        journalDates.filter { !lessonPresence(student.id, on: $0) }.count
    }

    private func lastGradeForStudent(_ student: Student) -> GradeItem? {
        store.grades
            .filter { $0.studentID == student.id && $0.className == selectedClass }
            .sorted { $0.date > $1.date }
            .first
    }

    private func isStudentAtRisk(_ student: Student) -> Bool {
        let average = store.averageGrade(for: student) ?? 5
        return average < 3.6 || absenceCountForStudent(student) >= 2 || (lastGradeForStudent(student)?.value ?? 5) <= 2
    }

    private func riskBadgeTitle(for student: Student) -> String {
        if let lastGrade = lastGradeForStudent(student), lastGrade.value <= 2 {
            return "Низко"
        }
        if absenceCountForStudent(student) >= 2 {
            return "Пропуски"
        }
        if (store.averageGrade(for: student) ?? 5) < 3.6 {
            return "Риск"
        }
        return "Норма"
    }

    private func riskColor(for student: Student) -> Color {
        isStudentAtRisk(student) ? .orange : .green
    }

    private func dateCellTitle(for student: Student, date: Date, grade: GradeItem?, isPresent: Bool) -> String {
        if let grade {
            return "\(grade.value)"
        }
        if !isPresent {
            return "Н"
        }
        return "—"
    }

    private func dateCellColor(grade: GradeItem?, isPresent: Bool) -> Color {
        if let grade {
            return grade.value >= 4 ? .green : .orange
        }
        return isPresent ? .secondary : .orange
    }
}

struct JournalStudentDetailSheet: View {
    let student: Student
    let selectedClass: String
    let journalDates: [Date]
    let grades: [GradeItem]
    let lessons: [JournalLessonEntry]

    private var sortedGrades: [GradeItem] {
        grades.sorted { $0.date > $1.date }
    }

    private var averageText: String {
        let values = grades.map { Double($0.value) }
        guard !values.isEmpty else { return "—" }
        return String(format: "%.2f", values.reduce(0, +) / Double(values.count))
    }

    private var absenceCount: Int {
        journalDates.filter { date in
            if let lesson = lessons.first(where: { Calendar.current.isDate($0.date, inSameDayAs: date) }) {
                return !lesson.presentStudentIDs.isEmpty && !lesson.presentStudentIDs.contains(student.id)
            }
            return false
        }.count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(student.fullName)
                        .font(.system(size: 28, weight: .bold))
                    Text("\(selectedClass) • \(grades.count) оценок • \(absenceCount) пропусков")
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text("Средний \(averageText)")
                    .font(.title2.bold())
                    .foregroundStyle(.blue)
            }

            HStack(spacing: 12) {
                summaryCard(title: "Последняя оценка", value: sortedGrades.first.map { "\($0.value)" } ?? "—", tint: .green)
                summaryCard(title: "Последняя тема", value: sortedGrades.first?.topic ?? "—", tint: .orange)
                summaryCard(title: "Работ", value: "\(grades.count)", tint: .indigo)
            }

            Panel(title: "История по датам") {
                if journalDates.isEmpty {
                    EmptyState(text: "Для этого ученика пока нет уроков в журнале.", icon: "calendar")
                } else {
                    VStack(spacing: 0) {
                        ForEach(journalDates.sorted(by: >), id: \.self) { date in
                            let grade = sortedGrades.first { Calendar.current.isDate($0.date, inSameDayAs: date) }
                            let lesson = lessons.first { Calendar.current.isDate($0.date, inSameDayAs: date) }
                            let isPresent = lesson.map { $0.presentStudentIDs.isEmpty || $0.presentStudentIDs.contains(student.id) } ?? true

                            HStack(alignment: .top, spacing: 12) {
                                Text(date.formatted(date: .abbreviated, time: .omitted))
                                    .frame(width: 110, alignment: .leading)

                                Text(lesson?.topic.isEmpty == false ? lesson?.topic ?? "" : "Без темы")
                                    .frame(maxWidth: .infinity, alignment: .leading)

                                Text(grade.map { "\($0.value)" } ?? (isPresent ? "—" : "Н"))
                                    .font(.headline)
                                    .foregroundStyle(grade.map { $0.value >= 4 ? Color.green : Color.orange } ?? (isPresent ? .secondary : .orange))
                                    .frame(width: 44)

                                Text(grade?.workType ?? "")
                                    .foregroundStyle(.secondary)
                                    .frame(width: 160, alignment: .leading)
                            }
                            .padding(.vertical, 8)

                            Divider()
                        }
                    }
                }
            }
        }
        .padding(22)
        .frame(minWidth: 760, minHeight: 560)
    }

    private func summaryCard(title: String, value: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption.bold())
                .foregroundStyle(.secondary)
            Text(value)
                .font(.headline)
                .lineLimit(2)
            Rectangle()
                .fill(tint.opacity(0.18))
                .frame(height: 6)
                .overlay(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(tint)
                        .frame(width: 42, height: 6)
                }
                .clipShape(RoundedRectangle(cornerRadius: 3))
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
        .background(Color.secondary.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct HomeworkView: View {
    @EnvironmentObject private var store: TeacherStore
    @State private var title = "Домашнее задание"
    @State private var className = ""
    @State private var dueDate = Date()
    @State private var note = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                CompactMetricCard(title: "Всего", value: "\(store.homework.count)", detail: "домашних заданий", icon: "clipboard.fill", tint: .blue)
                CompactMetricCard(title: "На проверку", value: "\(pendingHomework.count)", detail: "ещё не отмечены", icon: "clock.fill", tint: .orange)
                CompactMetricCard(title: "Готово", value: "\(checkedHomework.count)", detail: "проверено", icon: "checkmark.circle.fill", tint: .green)
                CompactMetricCard(title: "Ближайший срок", value: nearestDueDate, detail: "по активным Д/З", icon: "calendar.badge.clock", tint: .purple)
            }

            HStack(alignment: .top, spacing: 16) {
                Panel(title: "Добавить Д/З") {
                    TextField("Название", text: $title)

                    Picker("Класс", selection: $className) {
                        ForEach(store.classes) { Text($0.name).tag($0.name) }
                    }
                    .onAppear { className = store.classes.first?.name ?? "" }

                    DatePicker("Срок", selection: $dueDate, displayedComponents: .date)
                    TextField("Заметка", text: $note)

                    Button("Добавить") {
                        store.homework.insert(HomeworkItem(title: cleanedTitle, className: className, dueDate: dueDate, note: cleanedNote), at: 0)
                        store.saveAll()
                    }
                    .buttonStyle(.borderedProminent)
                }
                .frame(width: 360)

                Panel(title: "Домашние задания") {
                    if store.homework.isEmpty {
                        EmptyState(text: "Добавьте домашнее задание, чтобы отслеживать сроки и проверку.", icon: "clipboard")
                            .frame(minHeight: 440)
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 10) {
                                ForEach($store.homework) { $item in
                                    HomeworkRow(item: $item) {
                                        store.saveAll()
                                    } onDelete: {
                                        store.deleteHomework(item)
                                    }
                                }
                            }
                            .padding(.vertical, 2)
                        }
                        .frame(minHeight: 440)
                    }
                }
            }
        }
    }

    private var pendingHomework: [HomeworkItem] {
        store.homework.filter { !$0.isChecked }
    }

    private var checkedHomework: [HomeworkItem] {
        store.homework.filter(\.isChecked)
    }

    private var nearestDueDate: String {
        guard let nearest = pendingHomework.map(\.dueDate).min() else { return "—" }
        return nearest.formatted(date: .abbreviated, time: .omitted)
    }

    private var cleanedTitle: String {
        let value = title.trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? "Домашнее задание" : value
    }

    private var cleanedNote: String {
        note.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

private struct HomeworkRow: View {
    @Binding var item: HomeworkItem
    let onToggle: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Toggle(isOn: $item.isChecked) {
                EmptyView()
            }
            .labelsHidden()
            .onChange(of: item.isChecked) { _, _ in onToggle() }

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 8) {
                    Text(item.title)
                        .font(.headline)
                        .strikethrough(item.isChecked)
                        .foregroundStyle(item.isChecked ? .secondary : .primary)
                        .lineLimit(1)

                    Text(item.className)
                        .font(.caption.bold())
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.secondary.opacity(0.12))
                        .clipShape(Capsule())
                }

                Text("Срок: \(item.dueDate.formatted(date: .abbreviated, time: .omitted)) · \(statusText)")
                    .font(.caption)
                    .foregroundStyle(statusColor)

                if !item.note.isEmpty {
                    Text(item.note)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }

            Spacer()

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

    private var statusText: String {
        if item.isChecked {
            return "проверено"
        }
        if Calendar.current.isDateInToday(item.dueDate) {
            return "сегодня"
        }
        if item.dueDate < Calendar.current.startOfDay(for: Date()) {
            return "просрочено"
        }
        return "активно"
    }

    private var statusColor: Color {
        if item.isChecked { return .green }
        if item.dueDate < Calendar.current.startOfDay(for: Date()) { return .red }
        if Calendar.current.isDateInToday(item.dueDate) { return .orange }
        return .secondary
    }
}

struct MaterialsView: View {
    @EnvironmentObject private var store: TeacherStore
    @State private var search = ""
    @State private var selectedFolder = "Все материалы"
    @State private var newFolder = ""
    @State private var fileType = "Все материалы"

    private var folders: [String] {
        ["Все материалы"] + Array(Set(store.materials.map(\.category))).filter { !$0.isEmpty && $0 != "Все материалы" }.sorted()
    }

    private var filtered: [MaterialItem] {
        store.materials.filter { item in
            let matchesFolder: Bool
            if selectedFolder == "Все материалы" {
                matchesFolder = true
            } else if selectedFolder == "Избранное" {
                matchesFolder = item.isFavorite
            } else if selectedFolder == "Недавние" {
                matchesFolder = Calendar.current.dateComponents([.day], from: item.createdAt, to: Date()).day ?? 0 < 14
            } else {
                matchesFolder = item.category == selectedFolder
            }
            let matchesSearch = search.isEmpty || item.title.localizedCaseInsensitiveContains(search) || item.category.localizedCaseInsensitiveContains(search) || item.note.localizedCaseInsensitiveContains(search)
            let matchesType = fileType == "Все материалы" || item.fileType == fileType
            return matchesFolder && matchesSearch && matchesType
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Panel(title: "Библиотека") {
                sidebarButton("Все материалы", icon: "archivebox.fill")
                sidebarButton("Избранное", icon: "star.fill")
                sidebarButton("Недавние", icon: "clock.fill")

                Divider()

                Text("Папки")
                    .font(.headline)

                ForEach(folders, id: \.self) { folder in
                    sidebarButton(folder, icon: "folder.fill")
                }

                HStack {
                    TextField("Новая папка", text: $newFolder)
                    Button {
                        selectedFolder = newFolder.isEmpty ? "Все материалы" : newFolder
                        newFolder = ""
                    } label: {
                        Image(systemName: "plus")
                    }
                    .buttonStyle(.bordered)
                    .disabled(newFolder.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }

                Divider()

                Button {
                    store.openMaterialsFolder()
                } label: {
                    Label("Открыть в Finder", systemImage: "folder.badge.gearshape")
                }
                .buttonStyle(.bordered)
            }
            .frame(width: 320)

            Panel(title: "Материалы") {
                HStack(spacing: 10) {
                    TextField("Поиск по названию, тегам, типу файла", text: $search)

                    Picker("Папка для импорта", selection: $selectedFolder) {
                        ForEach(folders, id: \.self) { Text($0).tag($0) }
                    }
                    .frame(width: 190)

                    Picker("", selection: $fileType) {
                        Text("Все материалы").tag("Все материалы")
                        ForEach(Array(Set(store.materials.map(\.fileType))).filter { !$0.isEmpty }.sorted(), id: \.self) {
                            Text($0).tag($0)
                        }
                    }
                    .frame(width: 150)

                    Button {
                        pickFiles()
                    } label: {
                        Label("Добавить материал", systemImage: "plus")
                    }
                    .buttonStyle(.borderedProminent)

                    Button {
                        store.refreshMaterialsFromFinder()
                    } label: {
                        Label("Обновить из Finder", systemImage: "arrow.clockwise")
                    }
                    .buttonStyle(.bordered)
                }

                Text("Файлы хранятся в Documents/TeacherHub/Materials. Если добавил файл вручную через Finder, нажми «Обновить из Finder».")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if filtered.isEmpty {
                    EmptyState(text: "Материалов пока нет. Нажми «Добавить материал» и выбери учебный файл.", icon: "folder.badge.plus")
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 260))], spacing: 12) {
                        ForEach(filtered) { material in
                            materialCard(material)
                        }
                    }
                }
            }
        }
        .onAppear {
            store.refreshMaterialsFromFinder()
        }
    }

    private func sidebarButton(_ title: String, icon: String) -> some View {
        let selected = selectedFolder == title
        return Button {
            selectedFolder = title
        } label: {
            HStack {
                Image(systemName: icon)
                    .frame(width: 24)
                Text(title)
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(selected ? Color.blue.opacity(0.2) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
    }

    private func materialCard(_ material: MaterialItem) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: icon(for: material))
                    .font(.title2)
                    .foregroundStyle(.blue)

                Spacer()

                Button {
                    toggleFavorite(material)
                } label: {
                    Image(systemName: material.isFavorite ? "star.fill" : "star")
                }
                .buttonStyle(.plain)

                Button(role: .destructive) {
                    store.deleteMaterial(material)
                } label: {
                    Image(systemName: "trash")
                }
                .buttonStyle(.plain)
            }

            Text(material.title)
                .font(.headline)
                .lineLimit(2)

            Text(material.category)
                .font(.caption)
                .foregroundStyle(.secondary)

            if !material.note.isEmpty {
                Text(material.note)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            HStack {
                Text(material.fileType.isEmpty ? "ФАЙЛ" : material.fileType)
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)

                Spacer()

                Button("Открыть") {
                    open(material)
                }
                .buttonStyle(.bordered)
            }
        }
        .padding()
        .background(Color.secondary.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func pickFiles() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = true
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        if panel.runModal() == .OK {
            store.importMaterials(from: panel.urls, category: selectedFolder == "Все материалы" ? "Все материалы" : selectedFolder)
        }
    }

    private func open(_ material: MaterialItem) {
        if let link = URL(string: material.url), link.scheme != nil {
            NSWorkspace.shared.open(link)
        } else {
            NSWorkspace.shared.open(URL(fileURLWithPath: material.url))
        }
    }

    private func toggleFavorite(_ material: MaterialItem) {
        guard let index = store.materials.firstIndex(where: { $0.id == material.id }) else { return }
        store.materials[index].isFavorite.toggle()
        store.saveAll()
    }

    private func icon(for material: MaterialItem) -> String {
        switch material.fileType.lowercased() {
        case "pdf": return "doc.richtext.fill"
        case "png", "jpg", "jpeg", "heic": return "photo.fill"
        case "ppt", "pptx", "key": return "rectangle.on.rectangle.angled"
        case "zip", "rar", "7z": return "archivebox.fill"
        default: return "folder.fill"
        }
    }
}
