import SwiftUI
enum Prism { static let paper=Color(red:0.976,green:0.968,blue:0.951),ink=Color(red:0.106,green:0.09,blue:0.18),muted=Color(red:0.37,green:0.35,blue:0.43),accent=Color(red:0.47,green:0.24,blue:0.65),success=Color(red:0.12,green:0.40,blue:0.22),error=Color(red:0.63,green:0.12,blue:0.18) }
struct PrismMark:View {
    var body:some View {GeometryReader {g in ZStack {Circle().fill(Color(red:0.95,green:0.89,blue:1));ForEach(0..<6){i in Capsule().fill(Color(hue:Double(i)/6,saturation:0.71,brightness:0.92)).frame(width:g.size.width*0.52,height:g.size.width*0.19).offset(x:g.size.width*0.20).rotationEffect(.degrees(Double(i)*60))};Circle().fill(Prism.ink).frame(width:g.size.width*0.25,height:g.size.width*0.25);Circle().fill(.white).frame(width:g.size.width*0.09,height:g.size.width*0.09)}.frame(maxWidth:.infinity,maxHeight:.infinity)}.aspectRatio(1,contentMode:.fit).accessibilityHidden(true)}
}
struct PaperScreen<Content:View>:View {
    @ViewBuilder var content:()->Content
    var body:some View {ScrollView {VStack(alignment:.leading,spacing:18,content:content).padding(20).frame(maxWidth:630).frame(maxWidth:.infinity)}.scrollDismissesKeyboard(.interactively).background(Prism.paper.ignoresSafeArea()).foregroundStyle(Prism.ink).tint(Prism.accent)}
}
struct PrismButton:ButtonStyle {func makeBody(configuration:Configuration)->some View {configuration.label.font(.headline).multilineTextAlignment(.center).frame(maxWidth:.infinity,minHeight:52).padding(.horizontal,10).foregroundStyle(.white).background(Prism.ink.opacity(configuration.isPressed ? 0.78:1),in:RoundedRectangle(cornerRadius:15))}}
struct PrismField:ViewModifier {func body(content:Content)->some View {content.padding(14).background(.white,in:RoundedRectangle(cornerRadius:12)).overlay{RoundedRectangle(cornerRadius:12).strokeBorder(Prism.ink.opacity(0.15))}}}
struct ToolRow:View {let number:String,title:String,subtitle:String,symbol:String,tint:Color
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    var body:some View {HStack(alignment:.center,spacing:14){VStack(alignment:.leading,spacing:6){Text(number).font(.caption.monospaced().weight(.heavy));Text(title).font(.title3.bold());Text(subtitle).font(.subheadline)};Spacer(minLength:4);if !dynamicTypeSize.isAccessibilitySize {Image(systemName:symbol).font(.system(size:32)).accessibilityHidden(true);Image(systemName:"arrow.up.right").font(.caption.weight(.bold)).accessibilityHidden(true)}}.padding(18).background(tint,in:RoundedRectangle(cornerRadius:18)).foregroundStyle(Prism.ink)}
}
struct ColorTile:View {let rgb:RGB,caption:String,showHex:Bool
    var body:some View {VStack(alignment:.leading,spacing:8){RoundedRectangle(cornerRadius:12).fill(rgb.color).frame(height:76).overlay(alignment:.bottomLeading){if showHex{Text(rgb.hex).font(.caption.monospaced().weight(.semibold)).padding(8).foregroundStyle(rgb.labelColor)}};Text(caption).font(.subheadline.weight(.semibold)).foregroundStyle(Prism.ink)}.accessibilityElement(children:.combine).accessibilityLabel("\(caption), \(rgb.hex)")}
}
struct EmptyPanel:View {let symbol:String,title:String,detail:String
    var body:some View {VStack(alignment:.leading,spacing:10){Image(systemName:symbol).font(.title);Text(title).font(.title3.bold());Text(detail).font(.subheadline).foregroundStyle(Prism.muted)}.frame(maxWidth:.infinity,alignment:.leading).padding(20).background(.white,in:RoundedRectangle(cornerRadius:20))}
}
#Preview {ToolRow(number:"01",title:"Hue harmonies",subtitle:"Color relationships",symbol:"circle.hexagongrid.fill",tint:.purple.opacity(0.2))}
