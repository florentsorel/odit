import OditCore
import Testing

struct WorkspaceNavigationTests {
    private let workspace = Fixtures.workspace()

    @Test(arguments: [SidebarItem.repository("acme/payments"), .findings(.closed), .allRepositories, nil])
    func whatIsInTheSidebarStaysSelected(item: SidebarItem?) {
        #expect(workspace.reachable(item) == item)
    }

    @Test(arguments: ["acme/gone", "acme/tracker", "other/tool"])
    func aRepositoryOutOfTheSidebarFallsBackToTriage(id: Repository.ID) {
        #expect(workspace.reachable(.repository(id)) == .findings(.toTriage))
    }
}
