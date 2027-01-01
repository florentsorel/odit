import Foundation

extension Workspace {
    public var auditedOrganizations: [Organization] {
        let auditedIDs = Set(auditedRepositories.map(\.organizationID))
        return organizations.filter { auditedIDs.contains($0.id) }
    }

    public func repositoryCount(in organizationID: Organization.ID) -> Int {
        repositories.count { $0.organizationID == organizationID }
    }

    public func repositories(
        in organizationID: Organization.ID,
        visibility: VisibilityFilter = .all,
        search: String = ""
    ) -> [Repository] {
        repositories
            .filter { $0.organizationID == organizationID && visibility.contains($0) && $0.matches(search: search) }
            .sorted(by: Repository.recentPushOrder)
    }

    public func organizationToShow(insteadOf organizationID: Organization.ID?) -> Organization.ID? {
        if let organizationID, organizations.contains(where: { $0.id == organizationID }) {
            organizationID
        } else {
            (auditedOrganizations.first ?? organizations.first)?.id
        }
    }

    public mutating func setIncluded(_ isIncluded: Bool, for ids: Set<Repository.ID>) {
        for index in repositories.indices where ids.contains(repositories[index].id) {
            repositories[index].isIncluded = isIncluded
        }
    }
}

extension Repository {
    static func recentPushOrder(_ first: Repository, _ second: Repository) -> Bool {
        let firstPush = first.lastPush ?? .distantPast
        let secondPush = second.lastPush ?? .distantPast
        return firstPush == secondPush
            ? first.name.localizedStandardCompare(second.name) == .orderedAscending
            : firstPush > secondPush
    }
}
