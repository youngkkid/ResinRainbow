import SwiftUI
struct AwardsScreen:View {
    @EnvironmentObject var store:PrismStore
    var body:some View {PaperScreen {Text("Milestones").font(.system(.largeTitle,design:.serif,weight:.black));Text("\(store.archive.earned.count) of \(Badge.allCases.count) collected").font(.headline.monospaced()).foregroundStyle(Prism.muted)
        ForEach(Badge.allCases){badge in let earned=store.archive.earned.contains(badge);HStack(alignment:.top,spacing:16){Image(systemName:earned ? "sparkles":"lock").font(.title2).foregroundStyle(earned ? Prism.accent:Prism.muted).frame(width:46,height:46).background(earned ? Color.purple.opacity(0.12):Color.gray.opacity(0.12),in:Circle());VStack(alignment:.leading,spacing:4){Text(badge.rawValue).font(.headline);Text(badge.detail).font(.subheadline).foregroundStyle(Prism.muted);Text(earned ? "Collected":"Not yet collected").font(.caption.monospaced()).foregroundStyle(Prism.muted)};Spacer(minLength:0)}.padding(14).background(.white,in:RoundedRectangle(cornerRadius:18)).accessibilityElement(children:.combine)}
    }.navigationBarTitleDisplayMode(.inline)}
}
struct SettingsScreen:View {
    @AppStorage("showHex") var showHex=true
    @EnvironmentObject var store:PrismStore
    var body:some View {PaperScreen {Text("Settings").font(.system(.largeTitle,design:.serif,weight:.black))
        Toggle("Show HEX on saved color tiles",isOn:$showHex).padding(14).background(.white,in:RoundedRectangle(cornerRadius:15)).accessibilityIdentifier("hexToggle")
        NavigationLink{GuideScreen()}label:{ToolRow(number:"?",title:"Color notebook",subtitle:"Math, ratios and how to use the tools",symbol:"book",tint:.white)}
        NavigationLink { PrivacyPolicyView() } label: { ToolRow(number:"§",title:"Privacy Policy",subtitle:"Read the policy in this app",symbol:"doc.text",tint:.white) }.accessibilityIdentifier("privacyPolicy")
        NavigationLink { PrivacyPolicyView(online: false) } label: { Text("Read policy offline").font(.caption).frame(minHeight:44) }.accessibilityIdentifier("privacyPolicyOffline")
        VStack(alignment:.leading,spacing:8){Text("Local data").font(.headline);Text("Your palettes and milestones are kept on this device. No account, analytics or app backend. The optional online privacy policy is hosted separately. Delete collections from their details.").foregroundStyle(Prism.muted);Text("\(store.palettes.count) collections").font(.caption.monospaced());Text("Version 1.0").font(.caption.monospaced())}.padding(18).background(.white,in:RoundedRectangle(cornerRadius:18))
    }.navigationBarTitleDisplayMode(.inline)}
}
struct GuideScreen:View {var body:some View {PaperScreen {Text("Color notebook").font(.system(.largeTitle,design:.serif,weight:.black));ForEach([("HEX and RGB","Six hexadecimal digits encode red, green and blue, each from 0 to 255."),("Hue harmonies","Complementary: 180° rotation. Analogous: −30° and +30°. Triadic: 120° and 240°. Gray stays gray."),("Blend lab","Each encoded sRGB channel is weighted between start and end. The midpoint between black and white is #808080. This is not a physical pigment formula."),("Contrast lens","Relative luminance linearizes sRGB, then the lighter luminance plus 0.05 is divided by the darker plus 0.05. Normal text AA: 4.5, AAA: 7. Large text AA: 3, AAA: 4.5. Contrast alone does not establish full WCAG compliance.")],id:\.0){title,body in VStack(alignment:.leading,spacing:8){Text(title).font(.headline);Text(body).foregroundStyle(Prism.muted)}.padding(16).background(.white,in:RoundedRectangle(cornerRadius:18))}}.navigationBarTitleDisplayMode(.inline)}}
#Preview {NavigationStack{SettingsScreen().environmentObject(PrismStore(url:FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))}}
