import Foundation
import FirebaseFirestore

struct Homework: Identifiable, Codable {
    @DocumentID var id: String?
    let teacherId: String
    let title: String
    let description: String
    let dueDate: Date
}
