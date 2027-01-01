import Foundation
import Security

public struct KeychainGitHubAccountStore: GitHubAccountStore {
    private let service: String

    public init(service: String) {
        self.service = service
    }

    public func load() throws -> GitHubAccount? {
        var query = item
        query[kSecReturnData] = true
        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status != errSecItemNotFound else { return nil }
        try check(status)
        return try (result as? Data).map { try JSONDecoder().decode(GitHubAccount.self, from: $0) }
    }

    public func save(_ account: GitHubAccount) throws {
        let data = try JSONEncoder().encode(account)
        let status = SecItemUpdate(item as CFDictionary, [kSecValueData: data] as CFDictionary)
        if status == errSecItemNotFound {
            try check(SecItemAdd(item.merging([kSecValueData: data]) { $1 } as CFDictionary, nil))
        } else {
            try check(status)
        }
    }

    public func delete() throws {
        let status = SecItemDelete(item as CFDictionary)
        if status != errSecItemNotFound {
            try check(status)
        }
    }

    private var item: [CFString: Any] {
        [kSecClass: kSecClassGenericPassword, kSecAttrService: service, kSecAttrAccount: "github.com"]
    }

    private func check(_ status: OSStatus) throws {
        guard status == errSecSuccess else { throw GitHubError.keychain(status: status) }
    }
}
