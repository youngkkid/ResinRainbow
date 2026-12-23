# ResinRainbow — individual product specification
Bundle: com.balsamprism.resinrainbow. iOS 18.0+, English, iPhone, offline.
## Purpose
For designers and hobbyists, assemble digital color palettes, explore harmonies, interpolate two sRGB colors and evaluate legibility without network or registration. No chemical mixing, commerce, tracking or hidden features.
## Screens
| Screen | Function | State and transitions |
|---|---|---|
| Prism studio | Gallery of saved palettes; three color tool cards | Empty CTA or palette detail; Settings / Milestones |
| Palette editor | Name, note, validated save | Blank/over limit validation, cancel |
| Palette detail | Swatch grid, edit/delete, copy HEX, note | Swatch editor non-tab detail; delete confirm |
| Swatch editor | Name, 6-digit HEX or RGB fields | invalid data not saved, conversion synchronization |
| Harmony | HEX and harmony type | calculated results; save to palette |
| Blend | two HEX colors, slider and +/- percentage controls | sRGB interpolation (encoded channels) |
| Contrast | foreground/background, swap, live preview | WCAG ratio; normal text AA ≥4.5, AAA ≥7; large AA ≥3, AAA ≥4.5, not a compliance guarantee |
| Milestones | six real earned badges, persistent | dynamic counts |
| Settings | display HEX captions toggle, guide, local data details | preference persisted |
| Guide | math and contrast caveats | opens from Settings |
## Data and logic
Palette UUID, name 1–50 trimmed, note ≤500, swatches [UUID,name 1–40, RGB 0...255]. JSON atomic app-support file, store failures visible, awards Codable persistent. Delete confirmation; palette limit 100, swatches 50. Editor invalid input doesn't write. HEX accepts optional # and exactly six ASCII hex digits. RGB accepts integer 0...255. Harmony converts sRGB to HSV; hue offsets complementary 180, analogous -30/+30, triadic ±120; preserve S/V; grayscale remains gray. Blend encoded sRGB weights t=0...100% with nearest-channel rounding. Contrast linearizes sRGB channels via WCAG 0.04045 threshold then luminance .2126R + .7152G + .0722B, ratio (lighter+.05)/(darker+.05). Display 2 decimals and thresholds use unrounded ratio. Copy/export only explicit tap. Each tool save requires chosen existing palette and validation, stores actual results.
## Acceptance cases
- AC01 Debug onboarding sample optional; Release clean empty no sample prompt. Splash honors Reduce Motion.
- AC02 name blank invalid, create/edit/delete palette and swatch, preserve notes on relaunch.
- AC03 HEX #FF0000 = 255,0,0; invalid #GG0000, RGB -1/256 rejected. Harmony red complementary cyan #00FFFF, triadic #00FF00/#0000FF, analogous #FF0080/#FF8000. Save results.
- AC04 black/white blend 50% is #808080; endpoints equal input; controls keyboard/VoiceOver.
- AC05 contrast black/white 21.00, identical 1.00, #777777 on white approximately 4.48 and normal AA fails; swap symmetric.
- AC06 milestones First Palette, First Swatch, Harmony Maker, Blend Lab, Legibility Lens, Full Spectrum (5 saved swatches). Only real save actions earn persistent badge.
- AC07 settings captions persisted, copy only explicit, deletion confirmation.
- AC08 compact 375pt and modern screenshots, keyboard, touch targets, contrast and Dynamic Type, no external traffic/permissions; release metadata ID/icon/target/manifest.

- AC09: An unreadable archive locks all writes and remains unchanged after failed save/retry. Explicit confirmed recovery first preserves exact backup bytes then creates a fresh archive; any failure remains locked. Invalid HEX/RGB mode switch is rejected until input is corrected. Limit errors tell user how to free space.
