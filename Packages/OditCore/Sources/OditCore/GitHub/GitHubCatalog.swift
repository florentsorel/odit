import Foundation

public struct GitHubCatalog: Equatable, Sendable {
    public struct Entry: Hashable, Sendable {
        public let organizationID: Organization.ID
        public let name: String
        public let isPrivate: Bool
        public let lastPush: Date?

        public init(organizationID: Organization.ID, name: String, isPrivate: Bool, lastPush: Date? = nil) {
            self.organizationID = organizationID
            self.name = name
            self.isPrivate = isPrivate
            self.lastPush = lastPush
        }
    }

    public let organizationIDs: [Organization.ID]
    public let repositories: [Entry]

    public init(organizationIDs: [Organization.ID], repositories: [Entry]) {
        self.organizationIDs = Set(organizationIDs + repositories.map(\.organizationID))
            .sorted { $0.localizedStandardCompare($1) == .orderedAscending }
        self.repositories = Set(repositories)
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
}
