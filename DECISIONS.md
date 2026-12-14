# Architecture Decisions Log

## 2024-12-14: Stage 1 - Framework & CI

| ID | Decision | Rationale | Alternatives Considered |
|----|----------|-----------|------------------------|
| 001 | **Repository structure**: `ios/`, `agent/`, `helper/`, `docs/` at root | Clear separation of concerns; matches product architecture (iOS client, Go agent, optional helper, documentation) | Monorepo with nested folders; separate repos |
| 002 | **iOS Build**: XcodeGen + GitHub Actions (macos-14) → unsigned .ipa | No local macOS; free GitHub Actions minutes; Feather-compatible sideload | Local Mac build; paid CI (Bitrise, CircleCI); Expo/EAS |
| 003 | **No code signing in CI**: `CODE_SIGNING_ALLOWED=NO` | Free Apple Developer account only; Feather re-signs later | Ad-hoc signing; self-signed cert (requires paid account for device install) |
| 004 | **Deployment target**: iOS 17+ | iPhone 14 Pro Max ships with iOS 16, user targets iOS 26+; iOS 17 gives modern SwiftUI APIs, 6+ year support window | iOS 16 (legacy); iOS 18 (too new, less tested) |
| 005 | **SwiftUI + MVVM, no external dependencies** | Reduces build complexity, binary size, supply chain risk; native performance | UIKit + VIPER; TCA/Composable Architecture; React Native |
| 006 | **XcodeGen version pinned**: 2.42.0 | Reproducible CI builds; avoids breaking changes in xcodegen | Latest (unstable); no pin (risk of drift) |
| 007 | **GitHub Actions workflow**: Separate `validate` job with actionlint | Fast feedback on workflow syntax without consuming macOS minutes | No validation; only macOS job |
| 008 | **Xcode version**: 15.4 in project.yml | Stable release on macos-14 runner; matches XcodeGen 2.42 compatibility | 15.3 (older); 16.x (beta, not on runners yet) |
| 009 | **Bundle ID**: `com.pulsecontrol.app` | Unique, descriptive, follows reverse-DNS convention | `com.example.pulsecontrol` (placeholder) |
| 010 | **App Transport Security**: `NSAllowsArbitraryLoads = YES` | Agent runs on Tailscale/localhost with self-signed cert; no public CA | Certificate pinning only (Stage 2+); per-domain exceptions |
| 011 | **Entitlements**: Minimal (keychain group, network client, sandbox) | No paid account features (push, multicast, app groups, network extensions) | Full entitlements (requires paid account) |
| 015 | **Entitlements fix**: Removed `com.apple.security.app-sandbox` and `com.apple.security.network.server` | macOS-only entitlements cause build warnings/errors on iOS; unsigned Feather build needs only keychain-access-groups | Keep macOS entitlements (risk of CI failure); add iOS-specific entitlements (requires paid account for some) |
| 012 | **Go modules**: `agent/` and `helper/` separate `go.mod` | Independent versioning, builds, dependencies; helper is optional | Single go.mod at root (couples unrelated components) |
| 013 | **CI artifact retention**: IPA 30 days, dSYM 7 days | IPA needed for Feather install within signing window; dSYM for crash analysis if needed | No artifacts; longer retention (storage costs) |
| 014 | **Branch strategy**: Direct push to main, gh run watch loop | Solo project, fast iteration; PRs add overhead | Feature branches + PRs (standard team flow) |

---

## 2024-12-14: Network & Wake-on-LAN (Stage 3 Preview)

| ID | Decision | Rationale | Alternatives Considered |
|----|----------|-----------|------------------------|
| 101 | **WakeProvider abstraction** with 4 strategies (A–D) | Router capabilities vary; user chooses working method; no single solution works for all | Single hardcoded method; only local broadcast |
| 102 | **Strategy A (Router UDP Forward)** as primary | Works over WAN (mobile data); no Local Network permission needed; standard magic packet | Strategy B only (requires router API); Strategy C only (LAN only) |
| 103 | **Static ARP to ff:ff:ff:ff:ff:ff** for broadcast simulation | Most routers can't forward to x.x.x.255; static ARP entry makes unicast act as broadcast | Forward to subnet broadcast (rarely supported); forward to PC IP (needs ARP persistence) |
| 104 | **Strategy B (Router HTTP Webhook)** as fallback | Many routers have WOL in web UI/API; no port forward/ARP complexity | Only if router vendor provides API |
| 105 | **Strategy C (Local Broadcast)** as last resort | Works at home for testing; simple implementation | Not reliable for production remote access |
| 106 | **Strategy D (External Wake-Helper)** optional | For future when user has always-on device; not required for MVP | Required component (blocks Stage 3 without VPS/NAS) |
| 107 | **Diagnostics built into app + docs/WOL.md** | User is not network expert; guided troubleshooting prevents support burden | Docs only; no in-app diagnostics |
| 108 | **Tailscale for management plane** (shutdown/volume/screen) | Zero-config mesh VPN; works through CGNAT; free for personal use | Raw WireGuard (manual keys); VPN server; port forwarding |
| 109 | **App knows nothing about Tailscale** | Decoupling; app just hits configured host:port; Tailscale is infra detail | App embeds Tailscale SDK (complex, larger binary) |

---

## 2024-12-14: Security & Privacy

| ID | Decision | Rationale | Alternatives Considered |
|----|----------|-----------|------------------------|
| 201 | **Tokens/PIN in iOS Keychain** | Hardware-backed, survives app reinstall, not in backups | UserDefaults (insecure); file (insecure) |
| 202 | **Agent config with restricted permissions** (Windows ACL) | Prevents token theft by other users/processes | Plain text config; env vars |
| 203 | **Pairing via one-time PIN or QR** | No pre-shared secrets; MITM-resistant with TLS pinning | Static token; password auth |
| 204 | **Self-signed cert with pinning** acceptable | No public CA needed for local/Tailscale IPs; pinning prevents MITM | Let's Encrypt (needs domain); full CA |
| 205 | **Rate limiting + power command audit log** | Prevents accidental/abusive shutdowns; accountability | No limits; only confirm dialog |
| 206 | **Agent binds to Tailscale/localhost only** | No exposure to public internet | 0.0.0.0 (dangerous) |
| 207 | **Screen streaming: read-only protocol** | Explicit requirement; prevents scope creep | Full remote control (Steam Link exists) |
| 208 | **No secrets in repo**: .gitignore + gitleaks check | Prevents credential leaks | Manual review only |
| 209 | **Magic packet contains no secrets** | Safe to log/debug; no sensitive data in WOL | N/A |

---

## Future Decisions (Placeholder)

| ID | Topic | Stage | Status |
|----|-------|-------|--------|
| 301 | Screen capture: MJPEG vs WebRTC | 4 | Pending |
| 302 | FPS/quality adaptation algorithm | 4 | Pending |
| 303 | Localization: RU/EN string extraction | 5 | Pending |
| 304 | App icon design | 5 | Pending |
| 305 | Windows service installer (MSI vs sc.exe) | 2 | Pending |