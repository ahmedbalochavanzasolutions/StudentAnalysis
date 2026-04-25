import SwiftUI

enum StudentRoute: Hashable {
    case homework
    case progress
    case aiAssistant
}

struct StudentDashboardView: View {
    @EnvironmentObject private var appState: AppStateViewModel
    @StateObject private var vm = StudentDashboardViewModel()
    @State private var path: [StudentRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(spacing: 12) {
                    DashboardCard(title: "Homework", subtitle: "View assigned homework", icon: "book")
                        .onTapGesture { path.append(.homework) }
                    DashboardCard(title: "Progress", subtitle: vm.progressText, icon: "chart.line.uptrend.xyaxis")
                        .onTapGesture { path.append(.progress) }
                    DashboardCard(title: "AI Assistant", subtitle: "Get hints for questions", icon: "sparkles")
                        .onTapGesture { path.append(.aiAssistant) }
                    ErrorBanner(message: vm.errorMessage)
                }
                .padding()
            }
            .navigationTitle("Student Dashboard")
            .toolbar {
                Button("Logout") { appState.logout() }
            }
            .navigationDestination(for: StudentRoute.self) { route in
                switch route {
                case .homework: HomeworkListView(vm: vm)
                case .progress: StudentProgressView(vm: vm)
                case .aiAssistant: AIAssistantView(vm: vm)
                }
            }
            .task { await vm.load() }
        }
    }
}

struct HomeworkListView: View {
    @ObservedObject var vm: StudentDashboardViewModel

    var body: some View {
        List(vm.homework) { item in
            NavigationLink(item.title) {
                SubmitHomeworkView(vm: vm, homework: item)
            }
        }
        .navigationTitle("Assigned Homework")
    }
}

struct SubmitHomeworkView: View {
    @ObservedObject var vm: StudentDashboardViewModel
    let homework: Homework
    @State private var content = ""
    @State private var mockFile = Data("student submission".utf8)
    @State private var uploaded = false
    private let storage = StorageService()

    var body: some View {
        Form {
            Text(homework.description)
            TextEditor(text: $content).frame(minHeight: 120)
            PrimaryButton(title: "Submit Homework") {
                Task {
                    _ = try? await storage.uploadData(mockFile, path: "submissions/\(UUID().uuidString).txt")
                    await vm.submit(homeworkId: homework.id ?? "", content: content)
                    uploaded = true
                }
            }
            if uploaded { Text("Submission uploaded").foregroundStyle(.green) }
            ErrorBanner(message: vm.errorMessage)
        }
        .navigationTitle("Submit Work")
    }
}

struct StudentProgressView: View {
    @ObservedObject var vm: StudentDashboardViewModel

    var body: some View {
        List(vm.submissions) { item in
            HStack {
                Text(item.homeworkId)
                Spacer()
                Text("Grade: \(Int(item.grade))")
            }
        }
        .navigationTitle("Progress")
    }
}

struct AIAssistantView: View {
    @ObservedObject var vm: StudentDashboardViewModel
    @State private var question = ""

    var body: some View {
        Form {
            TextField("Ask a question", text: $question)
            PrimaryButton(title: "Generate Hint") {
                Task { await vm.requestHint(question: question) }
            }
            if !vm.aiHint.isEmpty {
                Text(vm.aiHint).padding(.vertical, 8)
            }
        }
        .navigationTitle("AI Assistant")
    }
}

#Preview {
    StudentDashboardView()
        .environmentObject(AppStateViewModel())
}
