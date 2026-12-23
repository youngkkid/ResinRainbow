import SwiftUI
import UIKit
struct Gallery:View {
    @EnvironmentObject var store:PrismStore
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var create=false
    @State private var confirmRecovery=false
    private var heroText:some View {
        VStack(alignment:.leading,spacing:5) {
            Text("Your color, your rules.").font(.system(.title2,design:.serif,weight:.bold)).fixedSize(horizontal:false,vertical:true)
            Text("\(store.palettes.count) collections").font(dynamicTypeSize.isAccessibilitySize ? .subheadline : .subheadline.monospaced()).foregroundStyle(Prism.muted).fixedSize(horizontal:false,vertical:true)
        }
    }
    var body:some View { PaperScreen {
        HStack(alignment:.top){VStack(alignment:.leading,spacing:4){Text("COLOR ATELIER  /  01").font(.caption.monospaced().weight(.bold)).foregroundStyle(Prism.accent);Text("Prism Studio").font(.system(.largeTitle,design:.serif,weight:.black))};Spacer();NavigationLink{SettingsScreen()}label:{Image(systemName:"slider.horizontal.3").font(.title2).frame(width:48,height:48).background(.white,in:Circle())}.accessibilityLabel("Settings").accessibilityIdentifier("settingsLink")}
        if store.archiveLocked {
            VStack(alignment:.leading,spacing:10) {
                Text("Archive protected").font(.headline)
                Text("The saved file could not be read. All edits are locked; your original is preserved.").font(.subheadline)
                Button("Retry reading"){store.retryReading()}.buttonStyle(.bordered)
                Button("Preserve backup and start fresh…"){confirmRecovery=true}.buttonStyle(.bordered)
            }.padding(16).background(.white,in:RoundedRectangle(cornerRadius:15))
        }
        if let message=store.recoveryNotice {Text(message).font(.subheadline).padding(12).background(.white,in:RoundedRectangle(cornerRadius:10))}
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment:.leading,spacing:10) {heroText}
                    .frame(maxWidth:.infinity,alignment:.leading)
            } else {
                HStack(spacing:12){PrismMark().frame(width:92,height:92);heroText;Spacer(minLength:0)}
            }
        }.padding(18).background(.white,in:RoundedRectangle(cornerRadius:23))
        Text("TOOL BENCH").font(.caption.monospaced().weight(.heavy)).foregroundStyle(Prism.muted)
        NavigationLink{HarmonyScreen()}label:{ToolRow(number:"01",title:"Hue harmonies",subtitle:"Find neighboring & opposing hues",symbol:"circle.hexagongrid.fill",tint:Color(red:0.89,green:0.78,blue:1))}.accessibilityIdentifier("harmonyLink")
        NavigationLink{BlendScreen()}label:{ToolRow(number:"02",title:"Blend lab",subtitle:"Interpolate two sRGB colors",symbol:"drop.halffull",tint:Color(red:1,green:0.82,blue:0.66))}.accessibilityIdentifier("blendLink")
        NavigationLink{ContrastScreen()}label:{ToolRow(number:"03",title:"Contrast lens",subtitle:"Measure text legibility",symbol:"circle.lefthalf.filled",tint:Color(red:0.69,green:0.91,blue:0.88))}.accessibilityIdentifier("contrastLink")
        HStack{Text("Saved palettes").font(.title2.bold());Spacer();Button{create=true}label:{Label("New",systemImage:"plus").padding(10).background(Prism.ink,in:Capsule()).foregroundStyle(.white)}.accessibilityIdentifier("newPalette").disabled(store.archiveLocked) }
        if store.palettes.isEmpty {EmptyPanel(symbol:"swatchpalette",title:"A blank canvas",detail:"Create a collection to save colors from any tool.")}
        ForEach(store.palettes){p in NavigationLink{PaletteDetail(id:p.id)}label:{VStack(alignment:.leading,spacing:12){HStack(spacing:3){ForEach(p.swatches.prefix(8)){s in Rectangle().fill(s.rgb.color)}}.frame(height:62).clipShape(RoundedRectangle(cornerRadius:11)).overlay {if p.swatches.isEmpty{RoundedRectangle(cornerRadius:11).strokeBorder(Prism.ink.opacity(0.15),style:StrokeStyle(lineWidth:1,dash:[5]))}}
            HStack{Text(p.name).font(.headline);Spacer();Text("\(p.swatches.count) colors").font(.caption.monospaced());Image(systemName:"chevron.right")}}.padding(16).background(.white,in:RoundedRectangle(cornerRadius:18))}.accessibilityIdentifier("palette_\(p.name)")}
        NavigationLink{AwardsScreen()}label:{Label("Milestones",systemImage:"sparkles").font(.headline).frame(maxWidth:.infinity,alignment:.leading).padding(18).background(.white,in:RoundedRectangle(cornerRadius:18))}.accessibilityIdentifier("awardsLink")
    }.sheet(isPresented:$create){NavigationStack{PaletteEditor(value:Palette(name:""))}}.navigationBarHidden(true).confirmationDialog("Keep an exact backup of the unreadable file and create an empty gallery?",isPresented:$confirmRecovery,titleVisibility:.visible){Button("Preserve backup and start fresh"){store.recoverWithBackup()};Button("Cancel",role:.cancel){}} }
}
struct PaletteEditor:View {
    @EnvironmentObject var store:PrismStore
    @Environment(\.dismiss) var dismiss
    @State var value:Palette
    @State var attempted=false
    @State private var saveFailure:String?
    @FocusState var focused:Bool
    var valid:Bool {PrismStore.validName(value.name,max:50) && value.note.count<=500}
    var body:some View {PaperScreen {
        Text("Name your collection").font(.title2.bold())
        TextField("Palette name",text:$value.name).modifier(PrismField()).focused($focused).accessibilityIdentifier("paletteName")
        HStack{Text("Studio notes");Spacer();Button("Done typing"){focused=false}.disabled(!focused)}
        TextEditor(text:$value.note).frame(minHeight:110).scrollContentBackground(.hidden).padding(8).background(.white,in:RoundedRectangle(cornerRadius:12)).focused($focused).accessibilityIdentifier("paletteNote")
        Text("\(value.note.count)/500").font(.caption).foregroundStyle(Prism.muted)
        if attempted && !valid {Text("Enter a name of 1–50 characters and notes of up to 500 characters.").foregroundStyle(Prism.error)}
        if let message=saveFailure {Text(message).foregroundStyle(Prism.error)}
    }.navigationTitle("Palette").navigationBarTitleDisplayMode(.inline).toolbar {ToolbarItem(placement:.cancellationAction){Button("Cancel"){dismiss()}};ToolbarItem(placement:.confirmationAction){Button("Save"){attempted=true;saveFailure=nil;if valid {if store.savePalette(value){dismiss()}else{saveFailure=store.errorMessage ?? "Could not save this palette."}}}.accessibilityIdentifier("savePalette")}} }
}
struct PaletteDetail:View {
    @EnvironmentObject var store:PrismStore
    @Environment(\.dismiss) var dismiss
    @AppStorage("showHex") var showHex=true
    let id:UUID
    @State private var edit=false
    @State private var swatch:Swatch?
    @State private var confirm=false
    @State private var deleting:Swatch?
    @State private var copied=false
    var body:some View { PaperScreen {
        if let p=store.palette(id) {
            Text(p.name).font(.system(.largeTitle,design:.serif,weight:.black))
            if !p.note.isEmpty {Text(p.note).foregroundStyle(Prism.muted)}
            HStack {Button("Edit collection"){edit=true}.buttonStyle(.bordered);Spacer();Button("Delete",role:.destructive){confirm=true}.buttonStyle(.bordered)}
            if p.swatches.isEmpty {EmptyPanel(symbol:"paintpalette",title:"No colors yet",detail:"Add your own swatch or save results from the tool bench.")}
            LazyVGrid(columns:[GridItem(.adaptive(minimum:135),spacing:12)],spacing:12){ForEach(p.swatches){s in VStack(alignment:.leading,spacing:8){Button{swatch=s}label:{ColorTile(rgb:s.rgb,caption:s.name,showHex:showHex)}.accessibilityIdentifier("swatch_\(s.name)")
                HStack{Button {UIPasteboard.general.string=s.rgb.hex;copied=true} label:{Label("Copy",systemImage:"doc.on.doc").font(.caption)}.accessibilityLabel("Copy \(s.rgb.hex)");Spacer();Button(role:.destructive){deleting=s}label:{Image(systemName:"trash").padding(8)}.accessibilityLabel("Delete \(s.name)")}}.padding(8).background(.white,in:RoundedRectangle(cornerRadius:18))}}
            Button{swatch=Swatch(name:"",rgb:RGB(255,102,90))}label:{Label("Add swatch",systemImage:"plus")}.buttonStyle(PrismButton()).accessibilityIdentifier("addSwatch")
            if copied {Text("HEX copied to clipboard.").font(.caption).foregroundStyle(Prism.muted)}
        } else {Text("This collection was removed.")}
    }.navigationTitle("").navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented:$edit){if let p=store.palette(id){NavigationStack{PaletteEditor(value:p)}}}
        .sheet(item:$swatch){s in NavigationStack{SwatchEditor(value:s,palette:id)}}
        .confirmationDialog("Delete this palette and all its colors?",isPresented:$confirm,titleVisibility:.visible){Button("Delete palette",role:.destructive){if store.deletePalette(id){dismiss()}}}
        .confirmationDialog("Delete this swatch?",isPresented:Binding(get:{deleting != nil},set:{if !$0{deleting=nil}}),titleVisibility:.visible){Button("Delete swatch",role:.destructive){if let s=deleting{store.deleteSwatch(s.id,palette:id)};deleting=nil}}
    }
}
struct SwatchEditor:View {
    @EnvironmentObject var store:PrismStore
    @Environment(\.dismiss) var dismiss
    @State var value:Swatch
    let palette:UUID
    @State private var draft:ColorInputDraft
    @State private var switchError=false
    @State private var attempted=false
    @State private var saveFailure:String?
    @FocusState var focus:Bool
    init(value:Swatch,palette:UUID){_value=State(initialValue:value);self.palette=palette;_draft=State(initialValue:ColorInputDraft(value.rgb))}
    var rgb:RGB? {draft.color}
    var body:some View {PaperScreen {
        Text("A new shade").font(.title2.bold())
        if attempted && (rgb==nil || !PrismStore.validName(value.name,max:40)){Text("Enter a name (1–40 characters) and a valid HEX or RGB color.").foregroundStyle(Prism.error)}
        TextField("Swatch name",text:$value.name).modifier(PrismField()).focused($focus).accessibilityIdentifier("swatchName")
        Picker("Color input",selection:Binding(get:{draft.mode},set:{new in switchError = !draft.switchMode(new)})){Text("HEX").tag("HEX");Text("RGB").tag("RGB")}.pickerStyle(.segmented)
        if draft.mode=="HEX"{TextField("#RRGGBB",text:$draft.hex).modifier(PrismField()).textInputAutocapitalization(.characters).autocorrectionDisabled().focused($focus).accessibilityIdentifier("swatchHex")}else{ForEach(["Red","Green","Blue"],id:\.self){name in HStack{Text(name);Spacer();TextField("0–255",text:name=="Red" ? $draft.r:name=="Green" ? $draft.g:$draft.b).keyboardType(.numberPad).modifier(PrismField()).frame(maxWidth:145).focused($focus).accessibilityIdentifier("rgb\(name)")}}}
        Button("Done typing"){focus=false}.disabled(!focus)
        if let c=rgb{ColorTile(rgb:c,caption:"Preview",showHex:true).frame(minHeight:100)}
        if switchError && rgb==nil {Text("Correct the current color before changing input mode.").foregroundStyle(Prism.error).accessibilityIdentifier("modeError")}
        if let message=saveFailure {Text(message).foregroundStyle(Prism.error)}
    }.navigationTitle("Swatch").navigationBarTitleDisplayMode(.inline).toolbar{ToolbarItem(placement:.cancellationAction){Button("Cancel"){dismiss()}};ToolbarItem(placement:.confirmationAction){Button("Save"){attempted=true;focus=false;saveFailure=nil;if let c=rgb,PrismStore.validName(value.name,max:40){value.rgb=c;if store.saveSwatch(value,palette:palette){dismiss()}else{saveFailure=store.errorMessage ?? "Could not save this swatch."}}}.accessibilityIdentifier("saveSwatch")}}}
}
