import SwiftUI
import AppKit

struct TeacherAIView: View {
    @EnvironmentObject private var store: TeacherStore
    @State private var prompt = ""
    @State private var messages: [AIChatRecord] = [
        AIChatRecord(title: "Приветствие", prompt: "", response: "Привет! Я теперь могу учитывать контекст TeacherHub: классы, учеников, оценки, материалы, домашние задания и историю уроков.")
    ]
    @State private var aiStatus = "Не проверено"
    @State private var checking = false
    @State private var isSending = false
    @State private var useContext = true
    @State private var contextScope = "Всё приложение"

    private let scopes = ["Всё приложение", "Класс", "Журнал", "Материалы"]

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Panel(title: "Настройки локального ИИ") {
                HStack(spacing: 10) {
                    TextField("Ollama URL", text: $store.ollamaURL)
                    TextField("Модель", text: $store.ollamaModel)
                        .frame(width: 260)

                    Button(checking ? "Проверяю..." : "Проверить") {
                        checkAI()
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(checking)
                }

                HStack {
                    Label(aiStatus, systemImage: aiStatus.contains("Подключено") ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                        .foregroundStyle(aiStatus.contains("Подключено") ? .green : .orange)

                    Spacer()

                    Toggle("Использовать контекст TeacherHub", isOn: $useContext)
                        .toggleStyle(.checkbox)
                }

                HStack {
                    Text("Контекст")

                    Picker("", selection: $contextScope) {
                        ForEach(scopes, id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .frame(maxWidth: 760)
                }

                Text("Перед использованием в Терминале должен работать: ollama serve")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack(alignment: .top, spacing: 16) {
                Panel(title: "Чат Teacher AI") {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(messages) { message in
                                VStack(alignment: .leading, spacing: 8) {
                                    if !message.prompt.isEmpty {
                                        Text("Вы")
                                            .font(.caption.bold())
                                            .foregroundStyle(.secondary)
                                        Text(message.prompt)
                                            .padding()
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .background(Color.blue.opacity(0.12))
                                            .clipShape(RoundedRectangle(cornerRadius: 14))
                                    }

                                    Text("TeacherHub")
                                        .font(.caption.bold())
                                        .foregroundStyle(.secondary)
                                    Text(message.response)
                                        .textSelection(.enabled)
                                        .padding()
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .background(Color.secondary.opacity(0.08))
                                        .clipShape(RoundedRectangle(cornerRadius: 14))
                                }
                            }
                        }
                    }
                    .frame(minHeight: 460)

                    HStack {
                        TextField("Например: проанализируй 7А и предложи план следующего урока", text: $prompt, axis: .vertical)
                            .lineLimit(1...3)

                        Button(isSending ? "Отправка..." : "Отправить") {
                            sendPrompt(prompt)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSending)
                    }
                }

                Panel(title: "Контекстные команды") {
                    command("Проанализируй журнал", icon: "sparkles")
                    command("Подготовь следующий урок", icon: "sparkles")
                    command("Создай Д/З по последнему уроку", icon: "sparkles")
                    command("Кому нужна помощь?", icon: "sparkles")
                    command("Идеи по материалам", icon: "sparkles")
                    command("Сделай тест", icon: "sparkles")

                    Divider()

                    Button {
                        messages.removeAll()
                    } label: {
                        Label("Очистить чат", systemImage: "trash")
                    }
                    .buttonStyle(.bordered)

                    Divider()

                    Text("ИИ получает выбранный контекст: всё приложение, конкретный класс, журнал или материалы.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(width: 520)
            }
        }
        .onAppear {
            messages = messages + Array(store.aiChats.prefix(8).reversed())
            checkAI()
        }
    }

    private func command(_ title: String, icon: String) -> some View {
        Button {
            sendPrompt(title)
        } label: {
            Label(title, systemImage: icon)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(.bordered)
        .disabled(isSending)
    }

    private func checkAI() {
        checking = true
        store.checkAIAvailability { _, message in
            aiStatus = message
            checking = false
        }
    }

    private func sendPrompt(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        prompt = ""
        isSending = true
        let context = useContext ? store.teacherHubContext(scope: contextScope) : ""
        store.askOllama(prompt: trimmed, context: context) { result in
            isSending = false
            let answer: String
            switch result {
            case .success(let response):
                answer = response
            case .failure(let error):
                answer = "Не получилось получить ответ от Ollama: \(error.localizedDescription)"
            }
            let record = AIChatRecord(title: String(trimmed.prefix(50)), prompt: trimmed, response: answer)
            messages.append(record)
            store.aiChats.insert(record, at: 0)
            store.saveAll()
        }
    }
}

struct LessonModeView: View {
    @EnvironmentObject private var store: TeacherStore

    @State private var className = ""
    @State private var topic = "Python. Циклы"
    @State private var minutes = 45
    @State private var selectedStudentID = UUID()
    @State private var selectedMark = 5
    @State private var timer: Timer?
    @State private var randomStudentName = "Нажми кнопку"
    @State private var aiPrompt = ""
    @State private var aiAnswer = "Здесь появится ответ помощника."
    @State private var lessonSteps: [LessonStep] = [
        LessonStep(title: "Организационный момент"),
        LessonStep(title: "Проверка домашнего задания"),
        LessonStep(title: "Объяснение темы"),
        LessonStep(title: "Практическая работа"),
        LessonStep(title: "Разбор ошибок"),
        LessonStep(title: "Итоги и рефлексия")
    ]

    private var studentsInClass: [Student] {
        store.students(for: className)
    }

    private var selectedStudent: Student? {
        store.students.first(where: { $0.id == selectedStudentID }) ?? studentsInClass.first
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            lessonHeader

            lessonHeroCard

            HStack(alignment: .top, spacing: 18) {
                timerCard
                    .frame(maxWidth: .infinity)

                planCard
                    .frame(maxWidth: .infinity)

                randomStudentCard
                    .frame(maxWidth: .infinity)
            }

            HStack(alignment: .top, spacing: 18) {
                quickGradeCard
                    .frame(maxWidth: .infinity)

                lessonAICard
                    .frame(maxWidth: .infinity)
            }
        }
        .onAppear {
            if className.isEmpty {
                className = store.classes.first?.name ?? ""
            }
            if selectedStudentID == UUID() {
                selectedStudentID = studentsInClass.first?.id ?? UUID()
            }
        }
        .onDisappear {
            stopTimer()
        }
    }

    private var lessonHeader: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Режим урока")
                    .font(.system(size: 36, weight: .bold))

                Text("Полноценный рабочий экран во время урока")
                    .foregroundStyle(.secondary)
                    .font(.title3)
            }

            Spacer()

            Button {
                aiPrompt = "Помоги провести урок по теме: \(topic)"
                aiAnswer = "Идея: начни с короткого вопроса классу, затем покажи пример, после этого дай практическое задание на 10–15 минут."
            } label: {
                Label("Задать вопрос ИИ", systemImage: "sparkles")
            }
            .buttonStyle(.borderedProminent)
        }
    }

    private var lessonHeroCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 12) {
                        Image(systemName: "play.fill")
                            .font(.system(size: 34, weight: .bold))

                        Text("Урок")
                            .font(.system(size: 44, weight: .bold))
                    }

                    Text("\(className.isEmpty ? "Класс" : className) • \(store.subject)")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                HStack {
                    Text("Класс")
                        .foregroundStyle(.secondary)

                    Picker("", selection: $className) {
                        ForEach(store.classes) { item in
                            Text(item.name).tag(item.name)
                        }
                    }
                    .frame(width: 120)
                    .onChange(of: className) { _, _ in
                        selectedStudentID = studentsInClass.first?.id ?? UUID()
                        randomStudentName = "Нажми кнопку"
                    }
                }
            }

            TextField("Тема урока", text: $topic)
                .textFieldStyle(.roundedBorder)
                .font(.title3)

            HStack(spacing: 12) {
                Button("Старт") {
                    store.startLesson(className: className, topic: topic, minutes: minutes)
                    startTimer()
                }
                .buttonStyle(.borderedProminent)

                Button("Сбросить") {
                    store.resetLesson(minutes: minutes)
                    stopTimer()
                }
                .buttonStyle(.bordered)

                Stepper("Длительность: \(minutes) мин", value: $minutes, in: 5...90, step: 5)

                Button("Сохранить оценки") {
                    store.saveAll()
                }
                .buttonStyle(.bordered)
                .disabled(store.grades.isEmpty)

                Button("Завершить урок") {
                    store.stopLesson()
                    stopTimer()
                    store.saveAll()
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)
            }
        }
        .padding(20)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }

    private var timerCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Таймер")
                .font(.headline)

            Text(timeText(store.lessonSession.secondsLeft))
                .font(.system(size: 70, weight: .bold, design: .rounded))
                .foregroundStyle(.blue)
                .monospacedDigit()

            Text(store.lessonSession.isRunning ? "Таймер запущен" : "Таймер на паузе")
                .foregroundStyle(.secondary)

            ProgressView(value: lessonProgress)
                .tint(.blue)
                .scaleEffect(x: 1, y: 1.4, anchor: .center)

            HStack {
                Button(store.lessonSession.isRunning ? "Пауза" : "Продолжить") {
                    if store.lessonSession.isRunning {
                        store.stopLesson()
                        stopTimer()
                    } else {
                        store.lessonSession.isRunning = true
                        store.saveAll()
                        startTimer()
                    }
                }

                Button("Сброс") {
                    store.resetLesson(minutes: minutes)
                    stopTimer()
                }
            }
        }
        .padding(18)
        .frame(minHeight: 220, alignment: .topLeading)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }

    private var planCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("План урока")
                    .font(.headline)

                Spacer()

                Button("Сбросить этапы") {
                    for index in lessonSteps.indices {
                        lessonSteps[index].isDone = false
                    }
                }
                .buttonStyle(.borderless)
            }

            ForEach($lessonSteps) { $step in
                Toggle(step.title, isOn: $step.isDone)
                    .toggleStyle(.checkbox)
                    .font(.headline)
            }
        }
        .padding(18)
        .frame(minHeight: 220, alignment: .topLeading)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }

    private var randomStudentCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Случайный ученик")
                .font(.headline)

            Text(randomStudentName)
                .font(.title2.bold())
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color.blue.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 14))

            Button("Выбрать ученика") {
                if let student = studentsInClass.randomElement() {
                    randomStudentName = student.fullName
                    selectedStudentID = student.id
                } else {
                    randomStudentName = "В классе нет учеников"
                }
            }
            .buttonStyle(.borderedProminent)

            Text("Список берётся из вкладки «Ученики» и фильтруется по выбранному классу.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(18)
        .frame(minHeight: 220, alignment: .topLeading)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }

    private var quickGradeCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Быстрая оценка")
                .font(.headline)

            HStack {
                Text("Ученик")
                    .font(.headline)

                Picker("", selection: $selectedStudentID) {
                    ForEach(studentsInClass) { student in
                        Text(student.fullName).tag(student.id)
                    }
                }
                .frame(width: 260)
            }

            HStack {
                Text("Оценка")
                    .font(.headline)

                Picker("", selection: $selectedMark) {
                    ForEach([2, 3, 4, 5], id: \.self) { mark in
                        Text("\(mark)").tag(mark)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 190)
            }

            Button("Поставить оценку") {
                guard let student = selectedStudent else { return }
                store.grades.append(
                    GradeItem(
                        studentID: student.id,
                        studentName: student.fullName,
                        className: student.className,
                        value: selectedMark,
                        topic: topic,
                        workType: "Урок"
                    )
                )
                store.saveAll()
            }
            .buttonStyle(.borderedProminent)
            .disabled(selectedStudent == nil)

            if studentsInClass.isEmpty {
                Text("В выбранном классе нет учеников. Добавь их во вкладке «Ученики».")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(18)
        .frame(minHeight: 220, alignment: .topLeading)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }

    private var lessonAICard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("TeacherHub AI")
                .font(.headline)

            TextField("Например: объясни цикл while простыми словами", text: $aiPrompt)
                .textFieldStyle(.roundedBorder)

            HStack {
                Button("Объяснить проще") {
                    aiAnswer = "Объяснение: цикл — это команда «повторяй действие, пока условие выполняется». Например: пока ученик не решил все задачи, программа продолжает задавать следующую."
                }
                .buttonStyle(.borderedProminent)

                Button("Идея практики") {
                    aiAnswer = "Практика: попроси учеников написать программу, которая считает сумму чисел от 1 до N с помощью цикла while."
                }
                .buttonStyle(.bordered)
            }

            OutputText(text: aiAnswer)
                .frame(minHeight: 125)
        }
        .padding(18)
        .frame(minHeight: 220, alignment: .topLeading)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }

    private var lessonProgress: Double {
        let total = Double(minutes * 60)
        guard total > 0 else { return 0 }
        let passed = total - Double(store.lessonSession.secondsLeft)
        return min(1, max(0, passed / total))
    }

    private func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            store.tickLesson()
            if store.lessonSession.secondsLeft == 0 {
                stopTimer()
            }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func timeText(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }
}

struct LessonStep: Identifiable {
    let id = UUID()
    var title: String
    var isDone: Bool = false
}

struct BackupsView: View {
    @EnvironmentObject private var store: TeacherStore
    @State private var status = ""

    var body: some View {
        Panel(title: "Резервные копии") {
            Text("Последняя копия: \(store.lastBackupText)")

            HStack {
                Button("Создать резервную копию") {
                    do {
                        let url = try store.makeBackup()
                        status = "Готово: \(url.path)"
                    } catch {
                        status = "Ошибка: \(error.localizedDescription)"
                    }
                }
                .buttonStyle(.borderedProminent)

                Button("Открыть папку") {
                    store.openBackupFolder()
                }
            }

            Text(status)
                .font(.caption)
                .foregroundStyle(.secondary)
                .textSelection(.enabled)
        }
    }
}

struct OnlineJournalView: View {
    var body: some View {
        Panel(title: "Онлайн-журнал") {
            Text("Быстрый переход в электронный журнал Московской области.")
                .foregroundStyle(.secondary)

            Button("Открыть authedu.mosreg.ru/50") {
                ExternalLinks.openOnlineJournal()
            }
            .buttonStyle(.borderedProminent)
        }
    }
}

struct MaxView: View {
    var body: some View {
        Panel(title: "MAX") {
            Text("Быстрый вход в мессенджер MAX.")
                .foregroundStyle(.secondary)

            Button("Открыть web.max.ru") {
                ExternalLinks.openMAX()
            }
            .buttonStyle(.borderedProminent)
        }
    }
}

struct SettingsView: View {
    @EnvironmentObject private var store: TeacherStore
    @State private var tab: SettingsTab = .profile
    @State private var aiStatus = "Не проверено"
    @State private var aiIsAvailable = false
    @State private var checkingAI = false
    @State private var backupMessage = ""

    var body: some View {
        HStack(alignment: .top, spacing: 18) {
            settingsNavigation
                .frame(width: 230)

            VStack(alignment: .leading, spacing: 16) {
                settingsHeader

                switch tab {
                case .profile:
                    profile
                case .ai:
                    ai
                case .data:
                    data
                case .about:
                    about
                }
            }
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
    }

    private var settingsNavigation: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Разделы")
                .font(.caption.bold())
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .padding(.horizontal, 6)

            ForEach(SettingsTab.allCases) { item in
                Button {
                    tab = item
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: item.icon)
                            .font(.system(size: 15, weight: .semibold))
                            .frame(width: 28, height: 28)
                            .background(item == tab ? Color.white.opacity(0.18) : Color.secondary.opacity(0.10))
                            .clipShape(RoundedRectangle(cornerRadius: 8))

                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.title)
                                .font(.subheadline.weight(.semibold))
                            Text(item.subtitle)
                                .font(.caption)
                                .foregroundStyle(item == tab ? .white.opacity(0.78) : .secondary)
                                .lineLimit(1)
                        }

                        Spacer()
                    }
                    .foregroundStyle(item == tab ? .white : .primary)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(item == tab ? Color.blue : Color.secondary.opacity(0.06))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
            }

            Spacer(minLength: 0)
        }
        .padding(12)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private var settingsHeader: some View {
        HStack(spacing: 14) {
            Image(systemName: tab.icon)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(tab.accent)
                .clipShape(RoundedRectangle(cornerRadius: 14))

            VStack(alignment: .leading, spacing: 4) {
                Text(tab.title)
                    .font(.title2.bold())
                Text(tab.description)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(16)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private var profile: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 16) {
                TeacherAvatar(size: 74)

                VStack(alignment: .leading, spacing: 6) {
                    Text(store.teacherName.isEmpty ? "Учитель" : store.teacherName)
                        .font(.title2.bold())
                    Text(store.subject.isEmpty ? "Предмет не указан" : store.subject)
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    Label(profileStatus, systemImage: profileIsComplete ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(profileIsComplete ? .green : .orange)
                }

                Spacer()
            }

            SettingsCard(title: "Данные профиля", icon: "person.text.rectangle.fill") {
                SettingsField(title: "ФИО / имя", icon: "person.fill", text: $store.teacherName)
                SettingsField(title: "Предмет", icon: "book.closed.fill", text: $store.subject)
                SettingsField(title: "Школа", icon: "building.columns.fill", text: $store.schoolName)
            }

            HStack {
                Button {
                    store.didCompleteInitialSetup = false
                } label: {
                    Label("Открыть первичную настройку", systemImage: "wand.and.stars")
                }
                .buttonStyle(.bordered)

                Spacer()

                Label("Эти данные используются в приветствиях, резервных копиях и контексте Teacher AI.", systemImage: "info.circle")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(18)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private var ai: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 14) {
                Image(systemName: aiIsAvailable ? "checkmark.circle.fill" : "bolt.trianglebadge.exclamationmark.fill")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(aiIsAvailable ? .green : .orange)

                VStack(alignment: .leading, spacing: 4) {
                    Text(aiStatus)
                        .font(.headline)
                    Text("Локальный Teacher AI работает через Ollama на этом компьютере.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Button {
                    checkAI()
                } label: {
                    Label(checkingAI ? "Проверяю..." : "Проверить", systemImage: "network")
                }
                .buttonStyle(.borderedProminent)
                .disabled(checkingAI)
            }

            SettingsCard(title: "Подключение Ollama", icon: "sparkles") {
                SettingsField(title: "Ollama URL", icon: "link", text: $store.ollamaURL)
                SettingsField(title: "Модель", icon: "cpu.fill", text: $store.ollamaModel)

                HStack {
                    Label("Перед проверкой должен работать ollama serve", systemImage: "terminal.fill")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
            }
        }
        .padding(18)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .onAppear {
            if aiStatus == "Не проверено" {
                checkAI()
            }
        }
    }

    private var data: some View {
        VStack(alignment: .leading, spacing: 16) {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 12)], spacing: 12) {
                SettingsMetric(title: "Классы", value: "\(store.classes.count)", icon: "graduationcap.fill", color: .blue)
                SettingsMetric(title: "Ученики", value: "\(store.students.count)", icon: "person.2.fill", color: .indigo)
                SettingsMetric(title: "Оценки", value: "\(store.grades.count)", icon: "chart.xyaxis.line", color: .green)
                SettingsMetric(title: "Материалы", value: "\(store.materials.count)", icon: "folder.fill", color: .orange)
                SettingsMetric(title: "Д/З", value: "\(store.homework.count)", icon: "clipboard.fill", color: .purple)
                SettingsMetric(title: "Уроки", value: "\(store.journalLessons.count)", icon: "tablecells.fill", color: .teal)
            }

            SettingsCard(title: "Резервные копии", icon: "externaldrive.badge.timemachine") {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Последняя копия")
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)
                        Text(store.lastBackupText)
                            .font(.headline)
                    }

                    Spacer()

                    Button {
                        makeBackup()
                    } label: {
                        Label("Создать", systemImage: "plus.circle.fill")
                    }
                    .buttonStyle(.borderedProminent)

                    Button {
                        store.openBackupFolder()
                    } label: {
                        Label("Папка", systemImage: "folder.fill")
                    }
                    .buttonStyle(.bordered)
                }

                if !backupMessage.isEmpty {
                    Text(backupMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(18)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private var about: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 16) {
                TeacherAvatar(size: 72)

                VStack(alignment: .leading, spacing: 5) {
                    Text("TeacherHub")
                        .font(.largeTitle.bold())
                    Text("Версия 3.0.2 Lesson Mode Restore")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }

            SettingsCard(title: "О приложении", icon: "info.circle.fill") {
                Text("Рабочее пространство учителя для классов, журнала, материалов, локального ИИ и режима урока.")
                    .foregroundStyle(.secondary)

                Divider()

                HStack {
                    AboutChip(title: "macOS", icon: "desktopcomputer")
                    AboutChip(title: "Локальные данные", icon: "lock.fill")
                    AboutChip(title: "Ollama AI", icon: "sparkles")
                    Spacer()
                }
            }
        }
        .padding(18)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private var profileIsComplete: Bool {
        !store.teacherName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !store.subject.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !store.schoolName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var profileStatus: String {
        profileIsComplete ? "Профиль заполнен" : "Проверь данные профиля"
    }

    private func checkAI() {
        checkingAI = true
        aiStatus = "Проверяю подключение..."
        store.checkAIAvailability { available, message in
            aiIsAvailable = available
            aiStatus = message
            checkingAI = false
        }
    }

    private func makeBackup() {
        do {
            let url = try store.makeBackup()
            backupMessage = "Готово: \(url.lastPathComponent)"
        } catch {
            backupMessage = "Не удалось создать копию: \(error.localizedDescription)"
        }
    }
}

private enum SettingsTab: String, CaseIterable, Identifiable {
    case profile
    case ai
    case data
    case about

    var id: String { rawValue }

    var title: String {
        switch self {
        case .profile: return "Профиль"
        case .ai: return "ИИ"
        case .data: return "Данные"
        case .about: return "О приложении"
        }
    }

    var subtitle: String {
        switch self {
        case .profile: return "Учитель и школа"
        case .ai: return "Ollama и модель"
        case .data: return "Статистика и копии"
        case .about: return "Версия и сведения"
        }
    }

    var description: String {
        switch self {
        case .profile: return "Основные данные, которые TeacherHub использует в рабочих разделах."
        case .ai: return "Настройка локального помощника и проверка доступности Ollama."
        case .data: return "Сводка сохранённых данных и быстрые действия для резервных копий."
        case .about: return "Информация о версии и принципах работы приложения."
        }
    }

    var icon: String {
        switch self {
        case .profile: return "person.crop.square.fill"
        case .ai: return "sparkles"
        case .data: return "externaldrive.fill"
        case .about: return "info.circle.fill"
        }
    }

    var accent: Color {
        switch self {
        case .profile: return .blue
        case .ai: return .purple
        case .data: return .green
        case .about: return .indigo
        }
    }
}

private struct SettingsCard<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: icon)
                .font(.headline)

            content
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.secondary.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

private struct SettingsField: View {
    let title: String
    let icon: String
    @Binding var text: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(.secondary)
                .frame(width: 24)

            TextField(title, text: $text)
                .textFieldStyle(.roundedBorder)
        }
    }
}

private struct SettingsMetric: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(color)
                    .frame(width: 32, height: 32)
                    .background(color.opacity(0.14))
                    .clipShape(RoundedRectangle(cornerRadius: 9))

                Spacer()
            }

            Text(value)
                .font(.system(size: 30, weight: .bold))
            Text(title)
                .font(.caption.bold())
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 112, alignment: .leading)
        .background(Color.secondary.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

private struct AboutChip: View {
    let title: String
    let icon: String

    var body: some View {
        Label(title, systemImage: icon)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(Color.secondary.opacity(0.10))
            .clipShape(Capsule())
    }
}

struct GlobalSearchView: View {
    @EnvironmentObject private var store: TeacherStore
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    var results: [String] {
        let items =
        store.classes.map { "Класс: \($0.name)" } +
        store.students.map { "Ученик: \($0.fullName) — \($0.className)" } +
        store.materials.map { "Материал: \($0.title)" } +
        store.taskBank.map { "Задание: \($0.title)" } +
        store.testPapers.map { "Контрольная: \($0.title)" } +
        store.homework.map { "Д/З: \($0.title)" } +
        store.grades.map { "Оценка: \($0.studentName) — \($0.value)" } +
        store.aiChats.map { "AI: \($0.title)" }

        guard !query.isEmpty else { return Array(items.prefix(60)) }
        return items.filter { $0.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Image(systemName: "magnifyingglass")

                TextField("Поиск по TeacherHub...", text: $query)
                    .textFieldStyle(.plain)
                    .font(.title3)

                Button("Закрыть") {
                    dismiss()
                }
            }
            .padding()
            .background(Color.secondary.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 14))

            List(results, id: \.self) { Text($0) }
        }
        .padding()
        .frame(width: 680, height: 560)
    }
}
