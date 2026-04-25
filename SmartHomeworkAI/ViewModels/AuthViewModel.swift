import Foundation

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var name = ""
    @Published var email = ""
    @Published var password = ""
    @Published var selectedRole: UserRole = .student
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let authService = AuthService()

    func login(appState: AppStateViewModel) async {
        guard Validators.isValidEmail(email), Validators.isValidPassword(password) else {
            errorMessage = "Provide valid email and password (min 6 chars)."
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            _ = try await authService.signIn(email: email, password: password)
            await appState.reloadCurrentUser()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func signup(appState: AppStateViewModel) async {
        guard Validators.isNonEmpty(name),
              Validators.isValidEmail(email),
              Validators.isValidPassword(password) else {
            errorMessage = "All fields are required with valid credentials."
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            _ = try await authService.signUp(name: name, email: email, password: password, role: selectedRole)
            await appState.reloadCurrentUser()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
