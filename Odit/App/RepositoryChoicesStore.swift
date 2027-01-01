import Foundation
import OditCore

struct RepositoryChoicesStore {
    let defaults: UserDefaults

    func load() -> RepositoryChoices {
        defaults.data(forKey: DefaultsKey.repositoryChoices)
            .flatMap { try? JSONDecoder().decode(RepositoryChoices.self, from: $0) }
            ?? RepositoryChoices()
    }

    func save(_ choices: RepositoryChoices) {
        defaults.set(try? JSONEncoder().encode(choices), forKey: DefaultsKey.repositoryChoices)
    }
}
