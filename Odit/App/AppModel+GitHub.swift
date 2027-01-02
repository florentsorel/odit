import OditCore

extension AppModel {
    func restoreGitHubSignIn() {
        connect { model in
            do {
                return try await model.gitHub.restore()
            } catch {
                model.tellDisconnection()
                throw error
            }
        }
    }

    func signInWithBrowser() {
        connect { model in
            let code = try await model.gitHub.requestCode()
            try Task.checkCancellation()
            model.gitHubSignIn = .showingCode(code)
            return try await model.gitHub.signIn(approving: code)
        }
    }

    func signIn(with credential: GitHubCredential) {
        connect { model in try await model.gitHub.signIn(with: credential) }
    }

    func waitForGitHubApproval(of code: DeviceCode) {
        if gitHubSignIn == .showingCode(code) {
            gitHubSignIn = .waitingForApproval(code)
        }
    }

    func cancelGitHubSignIn() {
        gitHubTask?.cancel()
        gitHubSignIn = .signedOut
    }

    func signOutOfGitHub() {
        gitHubTask?.cancel()
        gitHubError = nil
        isLoadingRepositories = false
        forgetGitHubAccount()
    }

    func reloadRepositories() {
        gitHubTask?.cancel()
        gitHubTask = Task { await loadRepositories() }
    }

    private func connect(_ signIn: @escaping (AppModel) async throws -> GitHubAccount?) {
        gitHubTask?.cancel()
        gitHubError = nil
        gitHubSignIn = .connecting
        gitHubTask = Task {
            await signOutTask?.value
            do {
                let account = try await signIn(self)
                try Task.checkCancellation()
                await finishSignIn(as: account)
            } catch {
                guard !Task.isCancelled else { return }
                gitHubSignIn = .signedOut
                gitHubError = GitHubError(error)
            }
        }
    }

    private func finishSignIn(as account: GitHubAccount?) async {
        guard let account else {
            gitHubSignIn = .signedOut
            return
        }
        gitHubSignIn = .signedIn(login: account.login, method: account.credential.method)
        notifier.withdraw(AuditsStop.disconnectedNoticeID)
        checkPullRequestsNow()
        await loadRepositories()
    }

    private func loadRepositories() async {
        gitHubError = nil
        isLoadingRepositories = true
        do {
            let catalog = try await gitHub.catalog()
            try Task.checkCancellation()
            workspace.update(from: catalog)
        } catch {
            guard !Task.isCancelled else { return }
            handleFailure(GitHubError(error))
        }
        isLoadingRepositories = false
    }

    func handleFailure(_ error: GitHubError) {
        gitHubError = error
        if error.endsSignIn {
            tellDisconnection()
            forgetGitHubAccount()
        }
    }

    /// The next sign-in waits for the end of this task, which would otherwise delete the new account.
    private func forgetGitHubAccount() {
        gitHubSignIn = .signedOut
        signOutTask = Task {
            do {
                try await gitHub.signOut()
            } catch {
                gitHubError = GitHubError(error)
            }
        }
    }
}
