extension Workspace {
    public func reachable(_ item: SidebarItem?) -> SidebarItem? {
        if case .repository(let id) = item, !auditedRepositories.contains(where: { $0.id == id }) {
            .findings(.toTriage)
        } else {
            item
        }
    }
}
