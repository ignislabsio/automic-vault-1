import Foundation

/// Complete review material; never truncates code to fit the phone transport.
public func blessedScriptPhoneReviewDetail(
    path: String,
    declaration: BlessedScriptDeclaration,
    contents: Data,
    previousContents: Data?,
    launchers: [BlessedScriptLauncher]
) throws -> String {
    guard try blessedScriptDeclaration(data: contents) == declaration,
          let source = String(data: contents, encoding: .utf8),
          previousContents == nil || String(data: previousContents!, encoding: .utf8) != nil
    else { throw BlessedScriptPhoneReviewError.invalidContents }
    var fields = [
        "Grant durable authority only after reviewing the complete script and every change below.",
        "Path: \(path)", "Script checksum: \(declaration.checksum)",
        "Target: \(declaration.target)", "Secret Names: \(declaration.keys.joined(separator: ", "))",
        "Replace existing environment: \(declaration.replaceExistingEnv)",
        "Allow missing Secrets: \(declaration.allowMissingKeys)",
        "Capability Inheritance: \(declaration.manifest.inheritsCapabilities)",
        "Capabilities: \(declaration.manifest.capabilities.keys.sorted().map { "\($0)=\(declaration.manifest.capabilities[$0]!.rawValue)" }.joined(separator: ", "))",
        "Launcher Endorsements: \(launchers.map { "\($0.bundleIdentifier): \($0.requirement)" }.joined(separator: "\n"))",
    ]
    if declaration.manifest.capabilities.values.contains(.fullIncludingSecretDumps) {
        fields.append("Security warning: Full Access may reveal protected Secret Values.")
    }
    if let warning = declaration.snapshotCompatibilityWarning {
        fields.append("Security warning: \(warning)")
    }
    fields.append("Complete proposed script:\n\(source)")
    if let previousContents {
        fields.append("Complete previous reviewed script (compare every change):\n\(String(data: previousContents, encoding: .utf8)!)")
    }
    let detail = fields.joined(separator: "\n\n")
    // The existing authority envelope carries detail twice and is bounded at 256 KiB.
    // Oversized reviews fail closed, never fall back to the Mac or omit code.
    guard detail.utf8.count <= 96 * 1024 else { throw BlessedScriptPhoneReviewError.tooLarge }
    return detail
}

public enum BlessedScriptPhoneReviewError: Error {
    case invalidContents
    case tooLarge
}
