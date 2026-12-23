import SwiftUI
struct HexInput:View {let title:String; @Binding var hex:String
    var body:some View {VStack(alignment:.leading,spacing:7){Text(title).font(.subheadline.bold());HStack {TextField("#RRGGBB",text:$hex).modifier(PrismField()).textInputAutocapitalization(.characters).autocorrectionDisabled().accessibilityIdentifier(title);RoundedRectangle(cornerRadius:10).fill(RGB(hex:hex)?.color ?? .gray).frame(width:50,height:46).overlay {if RGB(hex:hex)==nil{Image(systemName:"xmark").foregroundStyle(.white)}}.accessibilityHidden(true)};if RGB(hex:hex)==nil{Text("Enter six hexadecimal digits.").font(.caption).foregroundStyle(Prism.error)}}}
}
struct ResultsSaver:View {
    @EnvironmentObject var store:PrismStore
    let colors:[RGB], badge:Badge
    @State private var selection:UUID?
    @State private var message=""
    var body:some View {VStack(alignment:.leading,spacing:10){
        if store.palettes.isEmpty {Text("Create a palette in Prism Studio to save results.").font(.subheadline).foregroundStyle(Prism.muted)}
        else {Picker("Save to palette",selection:$selection){Text("Choose a collection").tag(UUID?.none);ForEach(store.palettes){p in Text(p.name).tag(Optional(p.id))}}.pickerStyle(.menu).accessibilityIdentifier("resultPalette")
            Button("Save colors"){if let id=selection{message=store.addResults(colors,to:id,badge:badge) ? "Colors saved.":"Could not save. Palette limit is 50 colors."}}.buttonStyle(PrismButton()).disabled(selection==nil || colors.isEmpty || store.archiveLocked).opacity(selection==nil || colors.isEmpty || store.archiveLocked ? 0.5:1).accessibilityIdentifier("saveResults")
        }
        if !message.isEmpty{Text(message).font(.subheadline).foregroundStyle(Prism.muted).accessibilityIdentifier("saveStatus")}
    }}
}
struct HarmonyScreen:View {
    @State var hex="#FF0000"
    @State var kind=HarmonyKind.complementary
    @FocusState var focus:Bool
    var colors:[RGB] {RGB(hex:hex).map{kind.colors($0)} ?? []}
    var body:some View {PaperScreen {
        Text("Hue harmonies").font(.system(.largeTitle,design:.serif,weight:.black))
        Text("Rotate the hue around a color wheel while keeping saturation and value.").foregroundStyle(Prism.muted)
        HexInput(title:"Base HEX",hex:$hex).focused($focus)
        Button("Done typing"){focus=false}.disabled(!focus)
        Picker("Harmony",selection:$kind){ForEach(HarmonyKind.allCases){k in Text(k.rawValue).tag(k)}}.pickerStyle(.menu).accessibilityIdentifier("harmonyKind")
        HStack(spacing:5){ForEach(Array(colors.enumerated()),id:\.offset){entry in RoundedRectangle(cornerRadius:15).fill(entry.element.color).frame(minHeight:88).accessibilityLabel(entry.element.hex)}}
        ForEach(Array(colors.enumerated()),id:\.offset){entry in HStack{Circle().fill(entry.element.color).frame(width:30,height:30);Text(entry.element.hex).font(.headline.monospaced());Spacer()}.padding(12).background(.white,in:RoundedRectangle(cornerRadius:12))}
        ResultsSaver(colors:colors,badge:.harmony)
    }.navigationBarTitleDisplayMode(.inline)}
}
struct BlendScreen:View {
    @State var start="#000000"
    @State var end="#FFFFFF"
    @State var percent=50
    @FocusState var focus:Bool
    var mix:RGB? {guard let a=RGB(hex:start),let b=RGB(hex:end) else{return nil};return RGB.mix(a,b,percent:percent)}
    var body:some View {PaperScreen {
        Text("Blend lab").font(.system(.largeTitle,design:.serif,weight:.black));Text("Digital sRGB channel interpolation. Not a physical pigment or resin recipe.").foregroundStyle(Prism.muted)
        HexInput(title:"Start HEX",hex:$start).focused($focus);HexInput(title:"End HEX",hex:$end).focused($focus)
        Button("Done typing"){focus=false}.disabled(!focus)
        if let a=RGB(hex:start),let b=RGB(hex:end){RoundedRectangle(cornerRadius:22).fill(LinearGradient(colors:[a.color,b.color],startPoint:.leading,endPoint:.trailing)).frame(height:72).accessibilityHidden(true)}
        Stepper("Mix: \(percent)% end",value:$percent,in:0...100,step:5).font(.headline).accessibilityIdentifier("mixStepper")
        Slider(value:Binding(get:{Double(percent)},set:{percent=Int($0.rounded())}),in:0...100,step:1).accessibilityLabel("End color percentage")
        if let c=mix{ColorTile(rgb:c,caption:"Interpolated result",showHex:true).accessibilityIdentifier("blendResult")}
        ResultsSaver(colors:mix.map{[$0]} ?? [],badge:.blend)
    }.navigationBarTitleDisplayMode(.inline)}
}
struct ContrastScreen:View {
    @State var fg="#000000"
    @State var bg="#FFFFFF"
    @FocusState var focus:Bool
    var pair:[RGB] {if let a=RGB(hex:fg),let b=RGB(hex:bg){return [a,b]};return []}
    var body:some View {PaperScreen {
        Text("Contrast lens").font(.system(.largeTitle,design:.serif,weight:.black))
        Text("WCAG relative luminance ratio for this color pair; other accessibility requirements also apply.").foregroundStyle(Prism.muted)
        HexInput(title:"Foreground HEX",hex:$fg).focused($focus);HexInput(title:"Background HEX",hex:$bg).focused($focus)
        HStack{Button("Done typing"){focus=false}.disabled(!focus);Spacer();Button{let old=fg;fg=bg;bg=old}label:{Label("Swap",systemImage:"arrow.up.arrow.down")}.accessibilityIdentifier("swapContrast")}
        if pair.count==2{let ratio=RGB.contrast(pair[0],pair[1]);VStack(alignment:.leading,spacing:10){Text("Aa").font(.system(size:54,weight:.bold));Text("Preview text").font(.headline);Text("A color pair in context.").font(.body)}.foregroundStyle(pair[0].color).frame(maxWidth:.infinity,alignment:.leading).padding(20).background(pair[1].color,in:RoundedRectangle(cornerRadius:18)).overlay{RoundedRectangle(cornerRadius:18).strokeBorder(Prism.ink.opacity(0.15))}
            Text(String(format:"%.2f : 1",locale:Locale(identifier:"en_US"),ratio)).font(.system(.largeTitle,design:.monospaced,weight:.bold)).accessibilityIdentifier("contrastRatio")
            ForEach([("Normal AA",4.5),("Normal AAA",7.0),("Large AA",3.0),("Large AAA",4.5)],id:\.0){label,threshold in HStack{Text(label);Spacer();Label(ratio>=threshold ? "Pass":"Below",systemImage:ratio>=threshold ? "checkmark.circle.fill":"minus.circle").foregroundStyle(ratio>=threshold ? Prism.success:Prism.muted)}.font(.subheadline.weight(.medium)).padding(12).background(.white,in:RoundedRectangle(cornerRadius:11))}
        };ResultsSaver(colors:pair,badge:.contrast)
    }.navigationBarTitleDisplayMode(.inline)}
}
