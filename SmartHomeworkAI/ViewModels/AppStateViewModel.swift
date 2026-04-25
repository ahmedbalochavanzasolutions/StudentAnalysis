import Foundation

@MainActor
final class AppStateViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var currentUser: AppUser?
    @Published var errorMessage: String?

    private let authService = AuthService()
    private let firestoreService = FirestoreService()
    private let notifications = NotificationService()

    func bootstrap() async {
        isLoading = true
        defer { isLoading = false }

        guard let uid = authService.currentUID else { return }
        do {
            currentUser = try await firestoreService.fetchUser(uid: uid)
            if let role = currentUser?.role {
                notifications.subscribeToRoleTopic(role)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func reloadCurrentUser() async {
        await bootstrap()
    }

    func logout() {
        do {
            if let role = currentUser?.role {
                notifications.unsubscribeFromRoleTopic(role)
            }
            try authService.signOut()
            currentUser = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
