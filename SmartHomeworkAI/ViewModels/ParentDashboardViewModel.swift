import Foundation

@MainActor
final class ParentDashboardViewModel: ObservableObject {
    @Published var submissions: [Submission] = []
    @Published var homework: [Homework] = []
    @Published var alerts: [String] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let firestore = FirestoreService()

    func load() async {
        isLoading = true
        defer { isLoading = false }

        do {
            async let hw = firestore.fetchHomework()
            async let sub = firestore.fetchSubmissions()
            homework = try await hw
            submissions = try await sub
            buildAlerts()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func buildAlerts() {
        let lowGrades = submissions.filter { $0.grade < 50 }
        let missing = max(homework.count - submissions.count, 0)
        alerts = []
        if !lowGrades.isEmpty { alerts.append("Low performance alert: \(lowGrades.count) low grade submissions.") }
        if missing > 0 { alerts.append("Missing homework alert: \(missing) task(s) not submitted.") }
        if alerts.isEmpty { alerts = ["No alerts. Child is on track."] }
    }
}
