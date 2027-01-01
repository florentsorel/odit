import OditCore
import Synchronization

final class StubAccountStore: GitHubAccountStore {
    private let account: Mutex<GitHubAccount?>

    init(_ account: GitHubAccount? = nil) {
        self.account = Mutex(account)
    }

    func load() -> GitHubAccount? { account.withLock { $0 } }
    func save(_ account: GitHubAccount) { self.account.withLock { $0 = account } }
    func delete() { account.withLock { $0 = nil } }
}
