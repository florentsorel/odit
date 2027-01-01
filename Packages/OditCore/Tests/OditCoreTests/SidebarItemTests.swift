import OditCore
import Testing

struct SidebarItemTests {
    @Test(arguments: [
        SidebarItem.findings(.toTriage),
        .findings(.inProgress),
        .findings(.closed),
        .queue,
        .allRepositories,
        .repository("acme/payments"),
        .repository("acme/name:with:colons"),
    ])
    func rawValueRoundTrips(item: SidebarItem) {
        #expect(SidebarItem(rawValue: item.rawValue) == item)
    }

    @Test(arguments: ["", "findings:", "findings:unknown", "repository:", "other:thing"])
    func unknownRawValuesAreRefused(rawValue: String) {
        #expect(SidebarItem(rawValue: rawValue) == nil)
    }
}
