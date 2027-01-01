import Foundation

struct DeviceCodeResponse: Decodable {
    let deviceCode: String
    let userCode: String
    let verificationUri: URL
    let expiresIn: Int
    let interval: Int

    func code(receivedAt date: Date) -> DeviceCode {
        DeviceCode(
            userCode: userCode,
            verificationURL: verificationUri,
            secret: deviceCode,
            expiresAt: date.addingTimeInterval(TimeInterval(expiresIn)),
            pollingInterval: interval
        )
    }
}
