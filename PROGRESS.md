# Progress Tracking

## Stage 1: Framework & CI (CURRENT)

- [x] Repository structure created (`ios/`, `agent/`, `helper/`, `docs/`, `.github/workflows/`)
- [x] `.gitignore` configured
- [x] `README.md` with project overview, build/install instructions
- [x] `ios/project.yml` (XcodeGen) with iOS 17+, no code signing, Swift 5.9
- [x] `ios/PulseControlApp.swift` - App entry point
- [x] `ios/ContentView.swift` - Placeholder main screen
- [x] `ios/Info.plist` - App metadata, ATS allowing arbitrary loads
- [x] `ios/PulseControl.entitlements` - Minimal (keychain, network client, sandbox)
- [x] `ios/Assets.xcassets` - App icon placeholder structure
- [x] `ios/Configs/Debug.xcconfig` & `Release.xcconfig` - No signing configs
- [x] `.github/workflows/ios-build.yml` - CI with pinned XcodeGen 2.42.0, actionlint validation
- [x] `docs/WOL.md` - Comprehensive Wake-on-LAN guide and diagnostics
- [x] `DECISIONS.md` - Architecture decisions log
- [x] Go module placeholders (`agent/go.mod`, `helper/go.mod`) - created
- [x] `PLAN.md` - Stage 1 checklist created
- [x] Local `go mod tidy` verification - skipped (Go not in this environment; run on Windows)
- [x] Git commit created (90b80ac → 43cb742 with entitlements fix → 223869b with actionlint fix)
- [x] Push to GitHub completed (https://github.com/froozy-cyber/Wake-Off.git)
- [x] CI build triggered - monitor at https://github.com/froozy-cyber/Wake-Off/actions
- [ ] `gh run watch` - monitor build (run manually after `gh auth login`)
- [ ] Verify unsigned .ipa artifact downloads and contains `Payload/PulseControl.app`
- [ ] Update PROGRESS.md with results

## Stage 2: PC Agent & Control (PENDING)

- [ ] `agent/go.mod` with module `github.com/user/pulsecontrol/agent`
- [ ] `agent/cmd/agent/main.go` - Entry point
- [ ] `agent/internal/config` - Config loading (YAML, restricted perms)
- [ ] `agent/internal/auth` - JWT token validation
- [ ] `agent/internal/api` - REST handlers (status, shutdown, restart, sleep, lock, volume get/set, mute)
- [ ] `agent/internal/system` - Windows implementations (WMI, powrprof, audio APIs)
- [ ] `agent/internal/service` - Windows service install/start/stop
- [ ] Unit tests for config, auth, magic packet generation
- [ ] `agent/config.yaml.example` - Template
- [ ] iOS: Device screen with manual address input, Keychain storage
- [ ] iOS: Control buttons (shutdown, restart, sleep, lock)
- [ ] iOS: Volume slider + mute toggle
- [ ] iOS: Connection status indicator
- [ ] Mock agent for iOS unit tests

## Stage 3: Wake (PENDING)

- [ ] `WakeProvider` protocol/abstraction
- [ ] Provider A: Router UDP Forward (magic packet generation + UDP send)
- [ ] Provider B: Router HTTP Webhook (configurable request)
- [ ] Provider C: Local Broadcast
- [ ] Provider D: External Wake-Helper (optional)
- [ ] Magic packet tests (102 bytes: 6×0xFF + 16×MAC)
- [ ] iOS: Wake settings screen (MAC, host, port, webhook config)
- [ ] iOS: Diagnostics screen with step-by-step checks
- [ ] Keychain storage for webhook secrets

## Stage 4: Screen Streaming (PENDING)

- [ ] Agent: Screen capture (Windows Graphics Capture / BitBlt)
- [ ] Agent: MJPEG/JPEG streaming endpoint with FPS/quality params
- [ ] iOS: Screen view with pinch-to-zoom, fullscreen
- [ ] iOS: Latency indicator
- [ ] Read-only enforcement (no input handlers)

## Stage 5: Polish (PENDING)

- [ ] Localization: RU/EN (Localizable.xcstrings)
- [ ] Dark/Light theme support
- [ ] Error states, empty states, loading states
- [ ] App icon (final)
- [ ] README: Download .ipa from Actions → Feather → Install
- [ ] README: Agent service install guide
- [ ] README: Tailscale setup guide

---

## CI Build Log

| Date | Commit | Status | IPA Size | Notes |
|------|--------|--------|----------|-------|
| 2024-12-14 | 223869b | Running | - | Fixed actionlint download with curl -L |
| 2024-12-14 | ae2c361 | Failed | - | actionlint download failed (not gzip format) |

---

## Manual Verification Checklist (Post-CI)

- [ ] `.ipa` downloads from Actions artifacts
- [ ] `unzip -l` shows `Payload/PulseControl.app/`
- [ ] `Payload/PulseControl.app/Info.plist` has correct bundle ID
- [ ] `Payload/PulseControl.app/PulseControl` binary exists
- [ ] Feather can sign and install on test iPhone
- [ ] App launches, shows ContentView
- [ ] No crashes on launch