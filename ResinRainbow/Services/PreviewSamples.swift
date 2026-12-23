import SwiftUI
#if DEBUG
#Preview("Gallery") {NavigationStack{Gallery().environmentObject(PrismStore(url:FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))}}
#Preview("Harmony") {HarmonyScreen().environmentObject(PrismStore(url:FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))}
#Preview("Blend") {BlendScreen().environmentObject(PrismStore(url:FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))}
#Preview("Contrast") {ContrastScreen().environmentObject(PrismStore(url:FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))}
#Preview("Milestones") {AwardsScreen().environmentObject(PrismStore(url:FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))}
#Preview("Palette editor") {NavigationStack{PaletteEditor(value:Palette(name:"Prismatic notes")).environmentObject(PrismStore(url:FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))}}
#Preview("Swatch editor") {NavigationStack{SwatchEditor(value:Swatch(name:"Violet",rgb:RGB(137,91,226)),palette:UUID()).environmentObject(PrismStore(url:FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))}}
#Preview("Palette detail") {NavigationStack{PaletteDetail(id:UUID()).environmentObject(PrismStore(url:FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))}}
#Preview("Guide") {GuideScreen()}
#Preview("Onboarding") {Intro(finish:{}).environmentObject(PrismStore(url:FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))}
#endif
