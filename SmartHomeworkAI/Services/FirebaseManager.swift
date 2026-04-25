import Foundation
import Firebase
import FirebaseAuth
import FirebaseStorage



final class FirebaseManager {
    static let shared = FirebaseManager()

    let auth = Auth.auth()
    let db = Firestore.firestore()
    let storage = Storage.storage()
    let messaging = Messaging.messaging()

    private init() { }
}

final class AuthService {
    private let manager = FirebaseManager.shared

    func signIn(email: String, password: String) async throws -> String {
        let result = try await manager.auth.signIn(withEmail: email, password: password)
        return result.user.uid
    }

    func signUp(name: String, email: String, password: String, role: UserRole) async throws -> String {
        let result = try await manager.auth.createUser(withEmail: email, password: password)
        let user = AppUser(id: result.user.uid, name: name, email: email, role: role)
        try manager.db.collection("users").document(result.user.uid).setData(from: user)
        return result.user.uid
    }

    func signOut() throws {
        try manager.auth.signOut()
    }

    var currentUID: String? {
        manager.auth.currentUser?.uid
    }
}

final class FirestoreService {
    private let manager = FirebaseManager.shared

    func fetchUser(uid: String) async throws -> AppUser {
        let snap = try await manager.db.collection("users").document(uid).getDocument()
        guard snap.exists else {
            throw NSError(domain: "SmartHomeworkAI", code: 404, userInfo: [NSLocalizedDescriptionKey: "User profile not found"])
        }
        let user = try snap.data(as: AppUser.self)
        return user
    }

    func fetchStudents() async throws -> [AppUser] {
        let query = try await manager.db.collection("users").whereField("role", isEqualTo: UserRole.student.rawValue).getDocuments()
        return try query.documents.compactMap { try $0.data(as: AppUser.self) }
    }

    func createHomework(_ homework: Homework) async throws {
       
        _ = try  manager.db.collection("homework").addDocument(from: homework)
    }

    func fetchHomework() async throws -> [Homework] {
        let query = try await manager.db.collection("homework").order(by: "dueDate").getDocuments()
        return try query.documents.compactMap { try $0.data(as: Homework.self) }
    }

    func submitHomework(_ submission: Submission) async throws {
        _ = try manager.db.collection("submissions").addDocument(from: submission)
    }

    func fetchSubmissions() async throws -> [Submission] {
        let query = try await manager.db.collection("submissions").getDocuments()
        return try query.documents.compactMap { try $0.data(as: Submission.self) }
    }
}

final class StorageService {
    private let manager = FirebaseManager.shared

    func uploadData(_ data: Data, path: String) async throws -> URL {
        let ref = manager.storage.reference(withPath: path)
        _ = try await ref.putDataAsync(data)
        return try await ref.downloadURL()
    }
}

final class NotificationService {
    private let manager = FirebaseManager.shared

    func subscribeToRoleTopic(_ role: UserRole) {
        manager.messaging.subscribe(toTopic: role.rawValue)
    }

    func unsubscribeFromRoleTopic(_ role: UserRole) {
        manager.messaging.unsubscribe(fromTopic: role.rawValue)
    }
}
