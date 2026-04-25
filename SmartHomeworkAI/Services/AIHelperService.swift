import Foundation

final class AIHelperService {
    func analyzeStudentPerformance(submissions: [Submission]) async -> [String] {
        try? await Task.sleep(nanoseconds: 600_000_000)
        let weakIds = Dictionary(grouping: submissions, by: \.studentId)
            .filter { _, values in
                guard !values.isEmpty else { return false }
                let avg = values.map(\.grade).reduce(0, +) / Double(values.count)
                return avg < 60
            }
            .map(\.key)
        return weakIds.isEmpty ? ["No weak students detected"] : weakIds
    }

    func generateHint(for question: String) async -> String {
        try? await Task.sleep(nanoseconds: 500_000_000)
        return "Hint: break the question into smaller steps and solve each step one by one. (\(question.prefix(32)))"
    }
}
