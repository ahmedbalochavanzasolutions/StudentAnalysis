import Foundation

@MainActor
final class TeacherDashboardViewModel: ObservableObject {
    @Published var homework: [Homework] = []
    @Published var students: [AppUser] = []
    @Published var submissions: [Submission] = []
    @Published var weakStudents: [String] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let firestore = FirestoreService()
    private let aiService = AIHelperService()
    private let authService = AuthService()

    func load() async {
        isLoading = true
        defer { isLoading = false }

        do {
            async let hw = firestore.fetchHomework()
            async let std = firestore.fetchStudents()
            async let sub = firestore.fetchSubmissions()
            homework = try await hw
            students = try await std
            submissions = try await sub
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func createHomework(title: String, description: String, dueDate: Date) async {
        guard Validators.isNonEmpty(title), Validators.isNonEmpty(description), let teacherId = authService.currentUID else {
            errorMessage = "Title, description, and login are required."
            return
        }

        do {
            let item = Homework(id: nil, teacherId: teacherId, title: title, description: description, dueDate: dueDate)
            try await firestore.createHomework(item)
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func runAnalytics() async {
        weakStudents = await aiService.analyzeStudentPerformance(submissions: submissions)
    }
}
