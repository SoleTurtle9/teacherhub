import SwiftUI

struct RootView: View {
    @EnvironmentObject private var store: TeacherStore
    @State private var selection: AppSection = .dashboard
    @State private var showSearch = false

    var body: some View {
        ZStack {
            NavigationSplitView {
                SidebarView(selection: $selection)
                    .environmentObject(store)
            } detail: {
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        if selection != .dashboard {
                            header
                        }
                        ContentRouter(section: selection)
                            .environmentObject(store)
                    }
                    .padding(22)
                }
                .background(Color(nsColor: .windowBackgroundColor))
            }
            .sheet(isPresented: $showSearch) {
                GlobalSearchView()
                    .environmentObject(store)
            }

            if !store.didCompleteInitialSetup {
                InitialSetupView()
                    .environmentObject(store)
                    .transition(.opacity)
            }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(selection.rawValue)
                    .font(.system(size: 34, weight: .bold))
                Text("Раздел TeacherHub")
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
    }
}

struct InitialSetupView: View {
    @EnvironmentObject private var store: TeacherStore
    @State private var teacherName = ""
    @State private var subject = ""
    @State private var schoolName = ""

    private var canFinish: Bool {
        !trimmed(teacherName).isEmpty && !trimmed(subject).isEmpty && !trimmed(schoolName).isEmpty
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.05, green: 0.11, blue: 0.18),
                    Color(red: 0.08, green: 0.20, blue: 0.19)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 26) {
                VStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 22)
                            .fill(.blue.gradient)
                            .frame(width: 72, height: 72)

                        Image(systemName: "graduationcap.fill")
                            .font(.system(size: 34, weight: .semibold))
                            .foregroundStyle(.white)
                    }

                    Text("Первичная настройка TeacherHub")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(.white)

                    Text("Заполни профиль, чтобы приветствия, ИИ-контекст, резервные копии и рабочие экраны сразу использовали твои данные.")
                        .font(.title3)
                        .foregroundStyle(.white.opacity(0.72))
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 680)
                }

                VStack(alignment: .leading, spacing: 16) {
                    setupField("ФИО / имя", text: $teacherName, icon: "person.fill")
                    setupField("Предмет", text: $subject, icon: "book.closed.fill")
                    setupField("Школа", text: $schoolName, icon: "building.columns.fill")

                    HStack {
                        Button {
                            keepDefaults()
                        } label: {
                            Label("Оставить по умолчанию", systemImage: "arrow.right.circle")
                        }
                        .buttonStyle(.bordered)

                        Spacer()

                        Button {
                            finish()
                        } label: {
                            Label("Начать работу", systemImage: "checkmark.circle.fill")
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(!canFinish)
                    }
                    .padding(.top, 6)
                }
                .padding(24)
                .frame(width: 560)
                .background(.regularMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 24))
            }
            .padding(32)
        }
        .onAppear {
            teacherName = store.teacherName
            subject = store.subject
            schoolName = store.schoolName
        }
    }

    private func setupField(_ title: String, text: Binding<String>, icon: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(.blue)
                .frame(width: 32, height: 32)
                .background(Color.blue.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 10))

            TextField(title, text: text)
                .textFieldStyle(.roundedBorder)
        }
    }

    private func keepDefaults() {
        teacherName = trimmed(teacherName).isEmpty ? "Учитель" : teacherName
        subject = trimmed(subject).isEmpty ? "Информатика" : subject
        schoolName = trimmed(schoolName).isEmpty ? "Школа" : schoolName
        finish()
    }

    private func finish() {
        guard canFinish else { return }
        store.teacherName = trimmed(teacherName)
        store.subject = trimmed(subject)
        store.schoolName = trimmed(schoolName)
        store.didCompleteInitialSetup = true
    }

    private func trimmed(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

struct ContentRouter: View {
    @EnvironmentObject private var store: TeacherStore
    let section: AppSection

    var body: some View {
        switch section {
        case .dashboard: DashboardView()
        case .classes: ClassesView()
        case .students: StudentsView()
        case .journal: JournalView()
        case .grades: GradesView()
        case .homework: HomeworkView()
        case .schedule: ScheduleView()
        case .lessonMode: LessonModeView()
        case .teacherAI: TeacherAIView()
        case .taskBank: TaskBankView()
        case .tests: TestsAndControlsView()
        case .materials: MaterialsView()
        case .backups: BackupsView()
        case .onlineJournal: OnlineJournalView()
        case .max: MaxView()
        case .settings: SettingsView()
        }
    }
}
