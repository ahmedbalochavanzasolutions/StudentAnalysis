import SwiftUI

enum TeacherRoute: Hashable {
    case createHomework
    case students
    case submissions
    case analytics
    case message
}

struct TeacherDashboardView: View {
    @EnvironmentObject private var appState: AppStateViewModel
    @StateObject private var vm = TeacherDashboardViewModel()
    @State private var path: [TeacherRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(spacing: 12) {
                    DashboardCard(title: "Create Homework", subtitle: "Assign new tasks", icon: "square.and.pencil")
                        .onTapGesture { path.append(.createHomework) }
                    DashboardCard(title: "Students", subtitle: "View all students", icon: "person.3")
                        .onTapGesture { path.append(.students) }
                    DashboardCard(title: "Submissions", subtitle: "Track all work", icon: "doc.text")
                        .onTapGesture { path.append(.submissions) }
                    DashboardCard(title: "Analytics", subtitle: "Weak student insights", icon: "chart.bar")
                        .onTapGesture { path.append(.analytics) }
                    DashboardCard(title: "Message", subtitle: "Send message to parent/student", icon: "paperplane")
                        .onTapGesture { path.append(.message) }
                    ErrorBanner(message: vm.errorMessage)
                }
                .padding()
            }
            .navigationTitle("Teacher Dashboard")
            .toolbar {
                Button("Logout") { appState.logout() }
            }
            .navigationDestination(for: TeacherRoute.self) { route in
                switch route {
                case .createHomework: CreateHomeworkView(vm: vm)
                case .students: StudentsListView(vm: vm)
                case .submissions: SubmissionsListView(vm: vm)
                case .analytics: AnalyticsView(vm: vm)
                case .message: MessageComposerView()
                }
            }
            .task { await vm.load() }
        }
    }
}

struct CreateHomeworkView: View {
    @ObservedObject var vm: TeacherDashboardViewModel
    @State private var title = ""
    @State private var description = ""
    @State private var dueDate = Date()
    @State private var mockFile = Data("assignment".utf8)

    private let storage = StorageService()

    var body: some View {
        Form {
            TextField("Title", text: $title)
            TextField("Description", text: $description, axis: .vertical)
            DatePicker("Due Date", selection: $dueDate, displayedComponents: .date)

            PrimaryButton(title: "Create Homework") {
                Task {
                    _ = try? await storage.uploadData(mockFile, path: "homework/\(UUID().uuidString).txt")
                    await vm.createHomework(title: title, description: description, dueDate: dueDate)
                }
            }
            ErrorBanner(message: vm.errorMessage)
        }
        .navigationTitle("Create Homework")
    }
}

struct StudentsListView: View {
    @ObservedObject var vm: TeacherDashboardViewModel

    var body: some View {
        List(vm.students) { student in
            VStack(alignment: .leading) {
                Text(student.name)
                Text(student.email).font(.caption).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Students")
    }
}

struct SubmissionsListView: View {
    @ObservedObject var vm: TeacherDashboardViewModel

    var body: some View {
        List(vm.submissions) { item in
            VStack(alignment: .leading) {
                Text("Student: \(item.studentId)")
                Text("Grade: \(Int(item.grade))")
            }
        }
        .navigationTitle("Submissions")
    }
}

struct AnalyticsView: View {
    @ObservedObject var vm: TeacherDashboardViewModel

    var body: some View {
        VStack(spacing: 12) {
            PrimaryButton(title: "Run Analysis") {
                Task { await vm.runAnalytics() }
            }
            List(vm.weakStudents, id: \.self) { id in
                Text(id)
            }
        }
        .padding()
        .navigationTitle("Analytics")
    }
}

struct MessageComposerView: View {
    @State private var message = ""
    @State private var recipient = ""
    @State private var sent = false

    var body: some View {
        Form {
            TextField("Recipient UID", text: $recipient)
            TextField("Message", text: $message, axis: .vertical)
            PrimaryButton(title: "Send") {
                sent = Validators.isNonEmpty(recipient) && Validators.isNonEmpty(message)
            }
            if sent { Text("Message sent.").foregroundStyle(.green) }
        }
        .navigationTitle("Send Message")
    }
}

#Preview {
    TeacherDashboardView()
        .environmentObject(AppStateViewModel())
}
