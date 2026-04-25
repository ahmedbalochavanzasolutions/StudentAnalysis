import SwiftUI

struct AuthFlowView: View {
    @State private var showSignup = false

    var body: some View {
        NavigationStack {
            LoginView(showSignup: $showSignup)
                .navigationDestination(isPresented: $showSignup) {
                    SignupView()
                }
        }
    }
}

struct LoginView: View {
    @EnvironmentObject private var appState: AppStateViewModel
    @StateObject private var vm = AuthViewModel()
    @Binding var showSignup: Bool

    var body: some View {
        Form {
            Section("Login") {
                TextField("Email", text: $vm.email)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                SecureField("Password", text: $vm.password)
            }

            Section {
                if vm.isLoading {
                    ProgressView()
                } else {
                    PrimaryButton(title: "Login") {
                        Task { await vm.login(appState: appState) }
                    }
                }
            }

            Section {
                Button("Create new account") { showSignup = true }
            }

            ErrorBanner(message: vm.errorMessage)
        }
        .navigationTitle("Smart Homework AI")
    }
}

struct SignupView: View {
    @EnvironmentObject private var appState: AppStateViewModel
    @StateObject private var vm = AuthViewModel()

    var body: some View {
        Form {
            Section("Account") {
                TextField("Full Name", text: $vm.name)
                TextField("Email", text: $vm.email)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                SecureField("Password (min 6 chars)", text: $vm.password)
            }

            Section("Role") {
                Picker("Select Role", selection: $vm.selectedRole) {
                    ForEach(UserRole.allCases) { role in
                        Text(role.title).tag(role)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section {
                if vm.isLoading {
                    ProgressView()
                } else {
                    PrimaryButton(title: "Sign Up") {
                        Task { await vm.signup(appState: appState) }
                    }
                }
            }

            ErrorBanner(message: vm.errorMessage)
        }
        .navigationTitle("Create Account")
    }
}

#Preview {
    AuthFlowView()
        .environmentObject(AppStateViewModel())
}
