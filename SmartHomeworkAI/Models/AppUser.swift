import Foundation
import FirebaseFirestore

struct AppUser: Identifiable, Codable {
    @DocumentID var id: String?
    let name: String
    let email: String
    let role: UserRole
}
