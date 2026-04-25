import Foundation
import FirebaseFirestore

struct Submission: Identifiable, Codable {
    @DocumentID var id: String?
    let studentId: String
    let homeworkId: String
    let content: String
    let grade: Double
}
