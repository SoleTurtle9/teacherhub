import SwiftUI
import AppKit

struct DashboardView: View {
    @EnvironmentObject private var store: TeacherStore
    @State private var showSearch = false
    @State private var showAI = false

    var body: some View {
        VStack(spacing: 18) {
            topBar

            HStack(spacing: 16) {
                MetricCard(title: "Сегодня уроков", value: "\(store.todayScheduleCount)", detail: "в расписании", icon: "calendar", colors: [.blue, .indigo])
                MetricCard(title: "Классов", value: "\(store.classes.count)", detail: "активных", icon: "person.2.fill", colors: [.green, .mint])
                MetricCard(title: "Материалов", value: "\(store.materials.count)", detail: "в библиотеке", icon: "folder.fill", colors: [.purple, .indigo])
                MetricCard(title: "Д/З", value: "\(store.homeworkToCheckCount)", detail: "на проверку", icon: "checklist", colors: [.orange, .red])
            }

            HStack(alignment: .top, spacing: 18) {
                VStack(spacing: 18) {
                    HStack(alignment: .top, spacing: 18) {
                        StatsPanel()
                        ClassPerformancePanel()
                            .frame(width: 390)
                    }
                    HStack(alignment: .top, spacing: 18) {
                        TodaySchedulePanel()
                        AttentionPanel()
                            .frame(width: 390)
                    }
                }
                RightDashboardPanel()
                    .frame(width: 350)
            }

            TeacherAIDock()
        }
        .sheet(isPresented: $showSearch) { GlobalSearchView().environmentObject(store) }
        .sheet(isPresented: $showAI) { TeacherAIView().environmentObject(store) }
    }

    private var topBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(store.greeting)
                    .font(.system(size: 34, weight: .bold))
                Text(Date().formatted(date: .complete, time: .omitted))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button {
                showSearch = true
            } label: {
                HStack {
                    Image(systemName: "magnifyingglass")
                    Text("Поиск по приложению...")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("⌘K")
                        .font(.caption.bold())
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.secondary.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .frame(width: 360)
                .padding(10)
                .background(.regularMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .buttonStyle(.plain)
            TeacherAvatar(size: 46)
        }
    }
}

struct StatsPanel: View {
    @EnvironmentObject private var store: TeacherStore

    var average: Double {
        let values = store.classes.compactMap { store.averageGrade(for: $0.name) }
        guard !values.isEmpty else { return 0 }
        return values.reduce(0,+) / Double(values.count)
    }

    var body: some View {
        Panel(title: "Статистика") {
            VStack(spacing: 10) {
                stat("Средний балл", average == 0 ? "—" : String(format: "%.2f", average), .blue, average / 5)
                stat("Успеваемость", "\(success)%", .green, Double(success)/100)
                stat("Посещаемость", "100%", .purple, 1)
                stat("Активность", "\(min(100, store.grades.count * 8 + store.materials.count * 4))%", .orange, Double(min(100, store.grades.count * 8 + store.materials.count * 4))/100)
            }
        }
    }

    var success: Int {
        guard !store.grades.isEmpty else { return 100 }
        return Int(Double(store.grades.filter { $0.value >= 4 }.count) / Double(store.grades.count) * 100)
    }

    func stat(_ title: String, _ value: String, _ tint: Color, _ progress: Double) -> some View {
        HStack(spacing: 14) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .frame(width: 42, height: 42)
                .background(tint.opacity(0.15))
                .foregroundStyle(tint)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading) {
                Text(title).font(.headline)
                GeometryReader { proxy in
                    RoundedRectangle(cornerRadius: 5)
                        .fill(Color.secondary.opacity(0.12))
                        .overlay(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 5)
                                .fill(tint.gradient)
                                .frame(width: proxy.size.width * CGFloat(min(1, max(0, progress))))
                        }
                }
                .frame(height: 9)
            }
            Text(value)
                .font(.system(size: 28, weight: .bold))
                .monospacedDigit()
                .frame(width: 78, alignment: .trailing)
        }
        .padding(10)
        .background(Color.secondary.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct ClassPerformancePanel: View {
    @EnvironmentObject private var store: TeacherStore
    var body: some View {
        Panel(title: "Успеваемость по классам") {
            VStack(spacing: 10) {
                ForEach(store.classes.prefix(6)) { item in
                    let avg = store.averageGrade(for: item.name) ?? 0
                    HStack {
                        Text(item.name).font(.headline).foregroundStyle(.blue).frame(width: 46, alignment: .leading)
                        GeometryReader { proxy in
                            RoundedRectangle(cornerRadius: 5)
                                .fill(Color.secondary.opacity(0.12))
                                .overlay(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 5)
                                        .fill(.blue.gradient)
                                        .frame(width: proxy.size.width * CGFloat(avg == 0 ? 0.04 : avg/5))
                                }
                        }.frame(height: 10)
                        Text(avg == 0 ? "—" : String(format: "%.2f", avg)).font(.caption.bold()).frame(width: 44, alignment: .trailing)
                    }
                }
            }
        }
    }
}

struct TodaySchedulePanel: View {
    @EnvironmentObject private var store: TeacherStore
    var body: some View {
        Panel(title: "Расписание на сегодня") {
            let items = store.schedule(for: store.currentWeekday)
            if items.isEmpty {
                EmptyState(text: "Сегодня уроков нет — каникулы.", icon: "sun.max.fill")
            } else {
                ForEach(items) { item in
                    HStack {
                        Text(item.time).font(.system(.body, design: .monospaced)).frame(width: 110, alignment: .leading)
                        Text(item.className).font(.title3.bold()).foregroundStyle(.blue)
                        Text(item.topic)
                        Spacer()
                    }
                    .padding(10)
                    .background(Color.secondary.opacity(0.07))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }
}

struct AttentionPanel: View {
    @EnvironmentObject private var store: TeacherStore
    var body: some View {
        Panel(title: "Требует внимания") {
            row("Не проверено Д/З", "\(store.homeworkToCheckCount)", "clipboard.fill", .orange)
            row("Оценки", "\(store.grades.count)", "chart.xyaxis.line", .purple)
            row("Резервная копия", store.lastBackupText, "externaldrive.fill", .blue)
            row("Teacher AI", store.ollamaModel, "sparkles", .cyan)
        }
    }
    func row(_ title: String, _ value: String, _ icon: String, _ tint: Color) -> some View {
        HStack {
            Image(systemName: icon).frame(width: 32, height: 32).background(tint.opacity(0.15)).foregroundStyle(tint).clipShape(RoundedRectangle(cornerRadius: 10))
            Text(title).font(.headline)
            Spacer()
            Text(value).foregroundStyle(.secondary)
        }
        .padding(10)
        .background(Color.secondary.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct RightDashboardPanel: View {
    @EnvironmentObject private var store: TeacherStore
    var body: some View {
        VStack(spacing: 18) {
            Panel(title: "Уведомления") {
                note("Сегодня спокойно", "Каникулы — уроков нет", "calendar", .red)
                note("Домашние задания", "\(store.homeworkToCheckCount) ожидают проверки", "clipboard.fill", .orange)
                note("ИИ готов", "Локальная модель: \(store.ollamaModel)", "sparkles", .purple)
                note("Резервная копия", store.lastBackupText, "externaldrive.fill", .blue)
            }
            Panel(title: "Быстрые действия") {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    quick("Создать урок", "book.closed.fill")
                    quick("Создать тест", "doc.text.fill")
                    quick("Добавить Д/З", "house.fill")
                    quick("Открыть журнал", "tablecells.fill")
                    quick("Запустить AI", "sparkles")
                    quick("Добавить материал", "folder.fill")
                }
            }
        }
    }
    func note(_ title: String, _ subtitle: String, _ icon: String, _ tint: Color) -> some View {
        HStack {
            Image(systemName: icon).frame(width: 34, height: 34).background(tint.opacity(0.14)).foregroundStyle(tint).clipShape(RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading) { Text(title).font(.headline); Text(subtitle).font(.caption).foregroundStyle(.secondary) }
            Spacer()
        }.padding(8).background(Color.secondary.opacity(0.06)).clipShape(RoundedRectangle(cornerRadius: 12))
    }
    func quick(_ title: String, _ icon: String) -> some View {
        VStack(spacing: 8) { Image(systemName: icon).font(.title2).foregroundStyle(.blue); Text(title).font(.caption.bold()) }
            .frame(maxWidth: .infinity, minHeight: 80)
            .background(Color.secondary.opacity(0.07))
            .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct TeacherAIDock: View {
    @EnvironmentObject private var store: TeacherStore
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Label("Teacher AI", systemImage: "sparkles").font(.headline)
                Text("Локальная модель Ollama (\(store.ollamaModel))").font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            ForEach(["План урока", "Создать тест", "Объяснить тему", "Проверить код"], id: \.self) { item in
                Text(item).padding(.horizontal, 12).padding(.vertical, 9).background(Color.secondary.opacity(0.08)).clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }.padding(14).background(.regularMaterial).clipShape(RoundedRectangle(cornerRadius: 20))
    }
}
