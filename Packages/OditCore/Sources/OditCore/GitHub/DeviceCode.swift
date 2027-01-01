import Foundation

public struct DeviceCode: Equatable, Sendable {
    public let userCode: String
    public let verificationURL: URL
    let secret: String
    let expiresAt: Date
    let pollingInterval: Int

    public init(userCode: String, verificationURL: URL, secret: String, expiresAt: Date, pollingInterval: Int) {
        self.userCode = userCode
        self.verificationURL = verificationURL
        self.secret = secret
        self.expiresAt = expiresAt
        self.pollingInterval = pollingInterval
    }
}
