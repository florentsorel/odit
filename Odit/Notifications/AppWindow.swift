import OditCore

enum AppWindow: Equatable {
    case main
    case fix(Finding.ID)
    case reviews(Finding.ID)
    case gitHubSettings
}
