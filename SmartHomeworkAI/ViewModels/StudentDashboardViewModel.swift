import Foundation

@MainActor
final class StudentDashboardViewModel: ObservableObject {
    @Published var homework: [Homework] = []
    @Published var submissions: [Submission] = []
    @Published var aiHint = ""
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
            async let sub = firestore.fetchSubmissions()
            homework = try await hw
            submissions = try await sub.filter { $0.studentId == authService.currentUID }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func submit(homeworkId: String, content: String) async {
        guard let studentId = authService.currentUID, Validators.isNonEmpty(content) else {
            errorMessage = "Submission text cannot be empty."
            return
        }

        do {
            let item = Submission(id: nil, studentId: studentId, homeworkId: homeworkId, content: content, grade: 0)
            try await firestore.submitHomework(item)
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func requestHint(question: String) async {
        aiHint = await aiService.generateHint(for: question)
    }

    var progressText: String {
        "\(submissions.count) submission(s) completed"
    }
}
