enum Layout {
    static let mainWindowMinHeight = 560.0
    static let mainWindowDefaultWidth = 1280.0
    static let mainWindowDefaultHeight = 740.0
    static let onboardingWidth = 800.0
    static let onboardingHeight = 680.0
    static let welcomeTextWidth = 460.0
    static let welcomeIconSize = 96.0
    static let featureIconWidth = 28.0
    static let cardCornerRadius = 12.0
    static let groupedFormInset = 20.0
    static let sidebarMinWidth = 200.0
    static let sidebarIdealWidth = 240.0
    static let sidebarMaxWidth = 320.0
    static let contentMinWidth = 440.0
    static let contentIdealWidth = 1040.0
    static let repositoryChooserMinWidth = 800.0
    static let inspectorMinWidth = 300.0
    static let inspectorIdealWidth = 360.0
    static let settingsWidth = 520.0
    static let organizationColumnIdealWidth = 250.0
    static let organizationColumnWidths = 220.0...300.0
    static let toolbarSeparatorHeight = 20.0
    static let resizerGrabWidth = 9.0
    static let choiceColumnHeaderHeight = 40.0
    static let choiceRowMinHeight = 28.0
    static let scoreColumnWidth = 44.0
    static let fixWindowWidth = 960.0
    static let fixWindowHeight = 720.0
    static let reviewExcerptMinLineCount = 4
    static let reviewExcerptMaxLineCount = 15
    static let pullRequestWidth = 600.0
    static let pullRequestBodyHeight = 200.0
    static let textEditorInset = 5.0
    static let lineNumberWidth = 36.0
    static let shortCommitLength = 7
    static let auditLogHeight = 240.0
    static let fixLogHeight = 160.0
    static let stepIconWidth = 18.0
    static let listMarkerWidth = 16.0
    static let codeCornerRadius = 6.0
    static let rowVerticalPadding = 4.0

    /// The inspector does not respect the minimum width of the list next to it: it crushes the list, or pushes the
    /// window out of its bounds.
    static func inspectorMaxWidth(windowWidth: Double) -> Double {
        max(windowWidth - sidebarMaxWidth - contentMinWidth, inspectorIdealWidth)
    }
}
