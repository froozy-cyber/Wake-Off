# Stage 1 Plan: Framework & CI

## Objective
Create repository structure, XcodeGen project, GitHub Actions workflow, and empty SwiftUI app that builds to an unsigned .ipa artifact downloadable from GitHub Actions.

---

## Checklist

### Repository Structure
- [x] Root directories: `ios/`, `agent/`, `helper/`, `docs/`, `.github/workflows/`
- [x] `.gitignore` with build artifacts, secrets, IDE files excluded

### iOS App (ios/)
- [x] `project.yml` — XcodeGen spec
  - [x] Name: PulseControl
  - [x] Deployment target: iOS 17.0
  - [x] Swift version: 5.9
  - [x] Xcode version: 15.4
  - [x] No code signing (`CODE_SIGNING_ALLOWED=NO`)
  - [x] Bundle ID: `com.pulsecontrol.app`
  - [x] Scheme: PulseControl (Debug/Release configs)
  - [x] Config files: `Configs/Debug.xcconfig`, `Configs/Release.xcconfig`
- [x] `PulseControlApp.swift` — `@main` entry point
- [x] `ContentView.swift` — Placeholder UI with feature list
- [x] `Info.plist` — Bundle metadata, ATS arbitrary loads allowed
- [x] `PulseControl.entitlements` — Minimal (keychain-access-groups only; removed macOS app-sandbox)
- [x] `Assets.xcassets/AppIcon.appiconset/Contents.json` — Icon slot structure
- [x] `Configs/Debug.xcconfig` & `Release.xcconfig` — No signing overrides

### GitHub Actions CI (.github/workflows/ios-build.yml)
- [x] Trigger: push to main, PR to main, workflow_dispatch
- [x] Runner: macos-14 (60 min timeout)
- [x] Pinned XcodeGen version: 2.42.0
- [x] Steps:
  - [x] Checkout
  - [x] Install XcodeGen via Homebrew
  - [x] Generate Xcode project (`xcodegen generate` in ios/)
  - [x] Build with xcodebuild (Release, CODE_SIGNING_ALLOWED=NO)
  - [x] Verify app bundle exists
  - [x] Package .ipa (Payload/ → zip)
  - [x] Verify IPA structure contains `Payload/PulseControl.app`
  - [x] Upload IPA artifact (30-day retention)
  - [x] Upload dSYM if exists (7-day retention)
- [x] Validation job (ubuntu-latest): actionlint on workflow file

### Documentation
- [x] `README.md` — Project overview, build/install instructions, architecture
- [x] `docs/WOL.md` — Comprehensive Wake-on-LAN guide (4 strategies, diagnostics, PC setup, warnings)
- [x] `DECISIONS.md` — Architecture decision log (14+ decisions documented)
- [x] `PROGRESS.md` — This tracking file

### Go Module Placeholders
- [x] `agent/go.mod` — Module `github.com/user/pulsecontrol/agent`
- [x] `helper/go.mod` — Module `github.com/user/pulsecontrol/helper`
- [ ] Local verification: `go mod tidy` in both directories (run on Windows)

### CI Execution
- [x] Commit all files (90b80ac + 43cb742)
- [x] Push to GitHub completed (single push)
- [x] CI triggered - monitor at https://github.com/froozy-cyber/Wake-Off/actions
- [ ] `gh run watch` — monitor build (run manually after `gh auth login`)
- [ ] If failed: `gh run view --log-failed` → fix → commit → push → repeat (max 8 iterations)
- [ ] Verify artifact: download .ipa, unzip, confirm `Payload/PulseControl.app/`

### Acceptance Criteria (All Required)
- [ ] CI passes (green checkmark on workflow)
- [ ] Unsigned .ipa artifact produced and downloadable
- [ ] IPA contains valid `Payload/PulseControl.app` bundle
- [ ] No High/Critical security findings
- [ ] PLAN.md, PROGRESS.md, DECISIONS.md, README.md updated
- [ ] Ready for Stage 2

---

## Commands Reference

```bash
# Local Go verification (Windows)
cd agent && go mod tidy
cd ../helper && go mod tidy

# Git workflow
git add -A
git commit -m "Stage 1: Framework & CI - XcodeGen, GitHub Actions, SwiftUI skeleton"
git push origin main

# Monitor CI
gh run watch

# If failed
gh run view --log-failed
# ... fix ...
git commit -am "fix: ..."
git push origin main
gh run watch

# Verify artifact
gh run download -n PulseControl-unsigned-ipa
unzip -l PulseControl.ipa
```

---

## Risks & Mitigations

| Risk | Mitigation |
|------|------------|
| macOS runner minutes exhausted | Group all changes in single push; validate workflow with actionlint first |
| XcodeGen version drift | Pinned to 2.42.0 in workflow env var |
| Unsigned .ipa rejected by Feather | Verified bundle ID, no paid entitlements, ATS allows arbitrary loads |
| Swift 5.9 / iOS 17 API unavailable on runner | macos-14 includes Xcode 15.4 with Swift 5.9 |

---

## Next Stage Preview (Stage 2)
- Go agent: REST API, Windows service, JWT auth
- iOS: Device screen, controls, volume, Keychain, mock agent
- Unit tests (Go + Swift logic)