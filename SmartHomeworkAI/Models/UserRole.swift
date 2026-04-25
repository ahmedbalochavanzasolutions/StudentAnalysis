import Foundation

enum UserRole: String, Codable, CaseIterable, Identifiable {
    case teacher
    case student
    case parent

    var id: String { rawValue }

    var title: String {
        rawValue.capitalized
    }
}
