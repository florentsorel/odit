import Foundation

extension URL {
    func relativePath(of path: String) -> String? {
        let url = path.hasPrefix("/") ? URL(filePath: path) : appending(path: path)
        let root = comparablePath
        let file = url.comparablePath
        let prefix = root.hasSuffix("/") ? root : root + "/"
        return file.hasPrefix(prefix) ? String(file.dropFirst(prefix.count)) : nil
    }

    /// The temporary folder of macOS has two names, `/var` and `/private/var`, and Foundation brings them together only
    /// for a file that exists.
    private var comparablePath: String {
        let path = resolvingSymlinksInPath().path(percentEncoded: false)
        let prefix = "/private"
        return path.hasPrefix(prefix + "/") ? String(path.dropFirst(prefix.count)) : path
    }
}
