import SwiftUI

struct RootView: View {
    @EnvironmentObject private var appState: AppStateViewModel

    var body: some View {
        Group {
            if appState.isLoading {
                LoadingView(text: "Loading your account...")
            } else if appState.currentUser == nil {
                AuthFlowView()
            } else {
                dashboardForRole()
            }
        }
        .task {
            await appState.bootstrap()
        }
    }

   
    @ViewBuilder
    private func dashboardForRole() -> some View {
        if let role = appState.currentUser?.role {
            switch role {
            case .teacher:
                TeacherDashboardView()
            case .student:
                StudentDashboardView()
            case .parent:
                ParentDashboardView()
            }
        } else {
            Text("Unable to determine role.")
        }
    }
}

#Preview {
    RootView()
        .environmentObject(AppStateViewModel())
}
