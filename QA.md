# ResinRainbow QA — final
Xcode 27.3. iOS 18.0 deployment target; runtime actually tested was iOS 26.5 (iPhone 17e, SE 3rd-gen and iPhone 11 XR-size). iOS 18 runtime not installed; no iOS 18 execution claimed. No device/App Review or signing upload performed.

## Exact final source
- Debug simulator build PASS; simulator Release build PASS; unsigned generic iPhone Release build PASS.
- Eight unit tests PASS: valid/invalid HEX; complement, analogous, triadic hue rotation and gray; blend endpoints and midpoint; contrast ratios and symmetry; persistence and badge retention; invalid mode draft; capacity errors; unreadable archive byte-exact no-write/retry and explicit byte-exact backup recovery.
- Studio UI journey PASS, 21.7 s: onboarding, invalid name, create palette/swatches, relaunch and #808080 blend visualization.
- Separate final contrast visual UI PASS: 21.00 black/white and 4.48 #777777/white, corrected dark green/pass and muted Below labels visually inspected.
- Accessibility-large gallery screenshot inspected: hero text wraps naturally across full card, icons omitted from tool cards; content size restored to original.
- Release metadata exact bundle/display/18.0, Privacy Manifest, no demo button string in Release executable, 1024×1024 opaque original local icon (stored).
- Source correction moves invalid swatch feedback near top and closes keyboard; latest exact UI journey passes, independent invalid-input test was before this minor visual positioning change.

## Independent QA (iOS 26.5, compact SE and XR-size iPhone 11)
- SE palette UI test PASS, 81.7 s. Note persistence, HEX/RGB valid conversion, invalid HEX/RGB rejected, edit and relaunch.
- Verified complement cyan, analogous orange/pink, triadic green/blue; real saved harmony, blends and contrast pairs persisted. Blend values and actual 50% unit checked. Contrast #777777/white 4.48 ratio and AA/AAA threshold rows verified; inverse pair calculation symmetry unit verified. Rejected invalid mode switch preserved current draft.
- Settings HEX caption off persisted, explicit clipboard copy confirmation, swatch deletion and collection cascade persisted, actual six earned badges retained. Some split XCTest harness assertions stopped on scroll direction, approximate slider coordinates or premature animation assertion; independent persisted synthetic JSON and screenshots verified actual operations. Do not count those harness runs as passing test suites; logs retained for transparency.
- Independent clean XR-size iPhone 11 Release test PASS, 12.3 s (no sample action, empty gallery and no awards).
- Dynamic Type large screenshot initially showed cramped hero; corrected full-width layout rechecked on modern device; no exhaustive screen-by-screen large type sweep or hardware VoiceOver verification.

## Defects fixed
1. P1 unreadable archive no longer silently overwritten: mutation lock, persistent banner, retry read, explicitly confirmed recovery copies exact original to separately named backup before atomic reset. Tests prove failed writes preserve data and recovered backup bytes exact. UI forced-corruption scenario not exercised; tested deterministic storage layer.
2. Invalid HEX/RGB mode switch no longer silently falls back: preserved invalid draft and visible error until corrected; source unit and independent runtime test passed.
3. Capacity failures now explain freeing palette/swatches, modal inline errors, unit test.
4. Larger Dynamic Type hero/tool cards adapt; dark contrast text status, keyboard dismissal on invalid save; final visuals inspected.
5. Added isolated previews for main screens and forms.

## Evidence
QA/evidence contains initial / final XCTest results and logs, targeted final screenshot, independently supplied screenshots, actual passing palette and Release xcresults and all independent logs (including harness failures); no derived build/cache inside project. Explicit limitations above remain.

Repository packaging: QA evidence (logs, screenshots and result bundles) is retained locally under `QA/` and intentionally excluded from public source control.

## iPhone-only destination compatibility — 2026-12-23
- Xcode build settings verified for the app target in Debug and Release: TARGETED_DEVICE_FAMILY = 1 (iPhone), SUPPORTED_PLATFORMS = iphoneos iphonesimulator, SUPPORTS_MACCATALYST = NO, SUPPORTS_MAC_DESIGNED_FOR_IPHONE_IPAD = NO, SUPPORTS_XR_DESIGNED_FOR_IPHONE_IPAD = NO. Original bundle ID and iOS 18.0 deployment target retained.
- Exact intended revision: simulator Release build **PASS**; unsigned generic iPhone Release build **PASS**; both generated Info.plist UIDeviceFamily = [1]. No native iPad destination is declared. Xcode can list iPad as an executable compatibility destination even for an iPhone-only app.
- Independent compatibility check, iPad Air 11-inch (M4), iOS 26.5 simulator: exact unmodified Release app installed, launched and relaunched alive; core interaction flow **PASS** (29.989s): palette and swatch creation, relaunch, blend screen. No crash observed in these paths.
- This is simulator compatibility smoke/interaction testing, not native iPad layout validation, exhaustive crash assurance, physical iPad testing, an iOS 18 runtime run (not installed), or App Store review. Temporary build and test outputs are not added to source control.

## Display name and privacy-policy reader — 2026-12-23
- Debug/Release app display name set to Resin Rainbow; internal project, scheme, product file, repository and bundle identifier retained. Actual simulator and unsigned generic iPhone Release builds **PASS**; Info.plist display name, original bundle identifier, MinimumOSVersion 18.0 and UIDeviceFamily [1] verified in both built apps.
- [Separate public static privacy policy](https://youngkkid.github.io/ios-app-privacy-policies/resin-rainbow/) direct HTTP 200 confirmed by coordinator. Bundled policy HTML byte-identical to prepared page in both Release products. Dedicated nonpersistent WKWebView disables JavaScript, restricts main navigation to the exact HTTPS policy, and opens only allow-listed policy links when explicitly tapped. Online failure/non-2xx, offline fallback, retry and content-process termination handling implemented. No tracking, extra permissions or backend.
- Independent QA of exact simulator Release app on iPad Air 11-inch (M4), iOS 26.5: Settings → Privacy Policy, automatic bundled fallback, explicit offline reader, close and relaunch all **PASS**. The simulator used the fallback; a successful in-app online response, external-link default-browser handoff, and forced web-content termination were not independently exercised. Public host response was verified separately. Actual iOS 18 runtime and physical-device signing remain untested. No App Store action; no new heavy evidence in public source control.
