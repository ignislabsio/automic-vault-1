import Foundation
import Testing
@testable import MenubarHelperCore

@Test func phoneBlessingCarriesCompleteReviewAndRejectsChangedDeclaration() throws {
    let source = Data("#!/usr/local/bin/av inject +FIXTURE /bin/sh\necho fixture\n".utf8)
    let declaration = try blessedScriptDeclaration(data: source)
    let previous = Data("previous fixture".utf8)
    let launcher = BlessedScriptLauncher(bundleIdentifier: "test.fixture", requirement: "identifier test.fixture")
    let detail = try blessedScriptPhoneReviewDetail(path: "/fixture", declaration: declaration,
        contents: source, previousContents: previous, launchers: [launcher])
    #expect(detail.contains(String(decoding: source, as: UTF8.self)))
    #expect(detail.contains(String(decoding: previous, as: UTF8.self)))
    #expect(detail.contains(launcher.requirement))
    #expect(throws: (any Error).self) {
        try blessedScriptPhoneReviewDetail(path: "/fixture", declaration: declaration,
            contents: source + Data("changed".utf8), previousContents: nil, launchers: [])
    }
}

@Test func phoneBlessingNeverTruncatesAnOversizedReview() throws {
    let source = Data(("#!/usr/local/bin/av inject +FIXTURE /bin/sh\n" + String(repeating: "# fixture\n", count: 12000)).utf8)
    let declaration = try blessedScriptDeclaration(data: source)
    #expect(throws: (any Error).self) {
        try blessedScriptPhoneReviewDetail(path: "/fixture", declaration: declaration,
            contents: source, previousContents: nil, launchers: [])
    }
    #expect(ApprovalServiceOperation(rawValue: "bless-phone") == .blessPhone)
}
