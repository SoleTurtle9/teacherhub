import SwiftUI

struct SidebarView: View {
    @Binding var selection: AppSection
    @EnvironmentObject private var store: TeacherStore

    let groups: [(String, [AppSection])] = [
        ("Работа", [.dashboard, .classes, .students, .journal, .grades, .homework]),
        ("Планирование", [.schedule, .lessonMode]),
        ("ИИ и материалы", [.teacherAI, .taskBank, .tests, .materials]),
        ("Сервисы", [.onlineJournal, .max, .backups, .settings])
    ]

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(.blue.gradient)
                            .frame(width: 40, height: 40)

                        Image(systemName: "graduationcap.fill")
                            .foregroundStyle(.white)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text("TeacherHub")
                            .font(.title3.bold())
                            .foregroundStyle(.white)

                        Text("рабочее пространство")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.55))
                    }
                }

                Divider().opacity(0.3)

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        ForEach(groups, id: \.0) { group in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(group.0.uppercased())
                                    .font(.caption2.bold())
                                    .foregroundStyle(.white.opacity(0.42))
                                    .padding(.horizontal, 8)

                                ForEach(group.1) { item in
                                    button(item)
                                }
                            }
                        }
                    }
                }
            }
            .padding(16)

            Spacer()

            HStack(spacing: 12) {
                TeacherAvatar(size: 42)

                VStack(alignment: .leading, spacing: 2) {
                    Text(store.teacherName)
                        .font(.headline)
                        .foregroundStyle(.white)

                    Text(store.subject)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.58))
                }

                Spacer()
            }
            .padding(14)
            .background(.white.opacity(0.06))
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .padding(16)
        }
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.03, green: 0.07, blue: 0.13),
                    Color(red: 0.04, green: 0.09, blue: 0.17)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .navigationSplitViewColumnWidth(300)
    }

    private func button(_ item: AppSection) -> some View {
        let selected = selection == item

        return Button {
            selection = item
        } label: {
            HStack(spacing: 12) {
                Image(systemName: item.icon)
                    .frame(width: 26, height: 26)

                Text(item.rawValue)
                    .lineLimit(1)

                Spacer()

                if item == .onlineJournal || item == .max {
                    Image(systemName: "arrow.up.right")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.45))
                }
            }
            .font(.system(size: 14, weight: selected ? .semibold : .regular))
            .foregroundStyle(selected ? .white : .white.opacity(0.76))
            .padding(.vertical, 7)
            .padding(.horizontal, 10)
            .background(selected ? Color.blue.opacity(0.9) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}
