import OditCore

enum RepositoryTarget: Hashable {
    case selection
    case repository(Repository.ID)
}
