@testable import OditCore
import Testing

struct ProcessFamilyTests {
    private let others = [
        SystemProcess(id: 1, parentID: 0, groupID: 1),
        SystemProcess(id: 90, parentID: 1, groupID: 90),
    ]

    @Test func theFamilyIsTheGroupAndTheDescendants() {
        var family = ProcessFamily(root: 100)
        family.update(from: others + [
            SystemProcess(id: 100, parentID: 90, groupID: 100),
            SystemProcess(id: 101, parentID: 100, groupID: 100),
            SystemProcess(id: 102, parentID: 1, groupID: 100),
            SystemProcess(id: 103, parentID: 101, groupID: 103),
            SystemProcess(id: 104, parentID: 103, groupID: 104),
        ])
        #expect(family.members == [100, 101, 102, 103, 104])
    }

    @Test func noProcessIsForgottenWithoutAList() {
        var family = ProcessFamily(root: 100)
        family.update(from: nil)
        #expect(family.members == [100])
        family.update(from: [SystemProcess(id: 101, parentID: 1, groupID: 100)])
        family.update(from: nil)
        #expect(family.members == [101])
    }

    @Test func aProcessThatLeftTheGroupIsRememberedOnceItsParentEnded() {
        var family = ProcessFamily(root: 100)
        family.update(from: others + [
            SystemProcess(id: 100, parentID: 90, groupID: 100),
            SystemProcess(id: 103, parentID: 100, groupID: 103),
        ])
        family.update(from: others + [SystemProcess(id: 103, parentID: 1, groupID: 103)])
        #expect(family.members == [103])
        family.update(from: others)
        #expect(family.members.isEmpty)
    }
}
