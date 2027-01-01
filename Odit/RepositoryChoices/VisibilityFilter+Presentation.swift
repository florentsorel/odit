import Foundation
import OditCore

extension VisibilityFilter {
    var title: LocalizedStringResource {
        switch self {
        case .all: "All"
        case .public: "Public"
        case .private: "Private"
        }
    }

    var emptyTitle: LocalizedStringResource {
        switch self {
        case .all: "No Repositories"
        case .public: "No Public Repositories"
        case .private: "No Private Repositories"
        }
    }
}
