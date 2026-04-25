import SwiftUI

enum ParentRoute: Hashable {
    case performance
    case homework
    case alerts
}

struct ParentDashboardView: View {
    @EnvironmentObject private var appState: AppStateViewModel
    @StateObject private var vm = ParentDashboardViewModel()
    @State private var path: [ParentRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(spacing: 12) {
                    DashboardCard(title: "Child Performance", subtitle: "View grades and activity", icon: "figure.2.and.child.holdinghands")
                        .onTapGesture { path.append(.performance) }
                    DashboardCard(title: "Homework Status", subtitle: "Track assignment completion", icon: "checklist")
                        .onTapGesture { path.append(.homework) }
                    DashboardCard(title: "Alerts", subtitle: "\(vm.alerts.count) active", icon: "bell.badge")
                        .onTapGesture { path.append(.alerts) }
                    ErrorBanner(message: vm.errorMessage)
                }
                .padding()
            }
            .navigationTitle("Parent Dashboard")
            .toolbar {
                Button("Logout") { appState.logout() }
            }
            .navigationDestination(for: ParentRoute.self) { route in
                switch route {
                case .performance: ChildPerformanceView(vm: vm)
                case .homework: HomeworkStatusView(vm: vm)
                case .alerts: AlertsView(vm: vm)
                }
            }
            .task { await vm.load() }
        }
    }
}

struct ChildPerformanceView: View {
    @ObservedObject var vm: ParentDashboardViewModel

    var body: some View {
        List(vm.submissions) { item in
            HStack {
                Text("Homework: \(item.homeworkId)")
                Spacer()
                Text("Grade: \(Int(item.grade))")
            }
        }
        .navigationTitle("Child Performance")
    }
}

struct HomeworkStatusView: View {
    @ObservedObject var vm: ParentDashboardViewModel

    var body: some View {
        List(vm.homework) { item in
            VStack(alignment: .leading) {
                Text(item.title)
                Text(item.dueDate.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Homework Status")
    }
}

struct AlertsView: View {
    @ObservedObject var vm: ParentDashboardViewModel

    var body: some View {
        List(vm.alerts, id: \.self) { alert in
            Text(alert)
        }
        .navigationTitle("Alerts")
    }
}

#Preview {
    ParentDashboardView()
        .environmentObject(AppStateViewModel())
}
