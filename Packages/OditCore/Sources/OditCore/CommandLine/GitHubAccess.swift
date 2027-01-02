extension [String: String] {
    private static let names: Set = ["SSH_AUTH_SOCK", "SSH_ASKPASS"]
    private static let namePrefixes = ["GH_", "GIT_"]
    /// The ones that GitHub puts at the start of its tokens: a token can be in a variable with any name, such as the
    /// one of a package registry.
    private static let tokenPrefixes = ["ghp_", "gho_", "ghu_", "ghs_", "ghr_", "github_pat_"]

    /// The variables that give access to GitHub: tokens, settings of git that carry one, and the keys of SSH.
    var withoutGitHubAccess: [String: String] {
        filter { name, value in
            !Self.names.contains(name)
                && !Self.namePrefixes.contains(where: name.hasPrefix)
                && !name.contains("GITHUB")
                && !Self.tokenPrefixes.contains(where: value.contains)
        }
    }
}
