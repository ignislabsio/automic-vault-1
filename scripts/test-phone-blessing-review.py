#!/usr/bin/env python3
"""Lightweight regression checks using actual production parser/review sources."""
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
CORE = ROOT / 'src/menu-helper/Sources/MenubarHelperCore'


def section(text, start, end):
    return text[text.index(start):text.index(end)]


blessed = (CORE / 'BlessedScripts.swift').read_text()
dashboard = (CORE / 'DashboardSnapshot.swift').read_text()
source = '\n'.join([
    'import Foundation\nimport CryptoKit',
    section(dashboard, 'public enum SecretGateProtection:', 'public struct SecretGatePolicy:'),
    section(blessed, 'public struct BlessedScriptManifest:', 'public func launcherEndorsementsForReblessing('),
    section(blessed, 'public enum BlessedScriptManifestError:', 'public func loadBlessedScripts('),
    (CORE / 'BlessedScriptPhoneReview.swift').read_text(),
    r'''
let body = "#!/usr/local/bin/av inject +FIXTURE /bin/sh\n# --- automic-vault\n# capabilities: {}\n# ---\necho fixture\n"
let bytes = Data(body.utf8)
let declaration = try blessedScriptDeclaration(data: bytes)
let launcher = BlessedScriptLauncher(bundleIdentifier: "test.fixture", requirement: "identifier test.fixture and anchor apple generic")
let previous = Data("previous reviewed fixture".utf8)
let detail = try blessedScriptPhoneReviewDetail(path: "/fixture", declaration: declaration, contents: bytes, previousContents: previous, launchers: [launcher])
precondition(detail.contains(body))
precondition(detail.contains(String(decoding: previous, as: UTF8.self)))
precondition(detail.contains(launcher.requirement))
precondition(detail.contains("Secret Names: FIXTURE"))
precondition(detail.contains("Capability Inheritance: false"))
func mustReject(_ body: () throws -> String) {
    do { _ = try body(); fatalError("review must fail closed") } catch {}
}
mustReject { try blessedScriptPhoneReviewDetail(path: "/fixture", declaration: declaration, contents: Data((body + "changed").utf8), previousContents: nil, launchers: []) }
mustReject { try blessedScriptPhoneReviewDetail(path: "/fixture", declaration: declaration, contents: bytes, previousContents: Data([0xff]), launchers: []) }
let large = Data((body + String(repeating: "# fixture\n", count: 12000)).utf8)
let largeDeclaration = try blessedScriptDeclaration(data: large)
mustReject { try blessedScriptPhoneReviewDetail(path: "/fixture", declaration: largeDeclaration, contents: large, previousContents: nil, launchers: []) }
print("complete phone Blessing review checks passed")
''',
])

with tempfile.TemporaryDirectory(prefix='vault-phone-review-') as temp:
    temp = Path(temp)
    swift = temp / 'main.swift'
    swift.write_text(source)
    subprocess.run(['swiftc', str(swift), '-o', str(temp / 'review')], check=True)
    subprocess.run([str(temp / 'review')], check=True)
    rust = temp / 'bless.rs'
    rust.write_text('mod secrets { pub fn bless_script(_: &str, _: bool, _: bool) -> Result<bool, String> { panic!("no service access in parser tests") } }\n'
                    + '#[path = "' + str(ROOT / 'src/cli/bless.rs') + '"] mod bless;\n')
    subprocess.run(['rustc', '--edition=2021', '--test', str(rust), '-o', str(temp / 'bless')], check=True)
    subprocess.run([str(temp / 'bless')], check=True)
