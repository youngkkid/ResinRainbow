import SwiftUI
@main struct ResinRainbowApp:App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @StateObject private var store=PrismStore()
    var body:some Scene { WindowGroup { RootView().environmentObject(store).preferredColorScheme(.light).environment(\.locale,Locale(identifier:"en_US")).alert("Storage error",isPresented:Binding(get:{store.errorMessage != nil},set:{if !$0{store.errorMessage=nil}})){Button("OK"){store.errorMessage=nil}} message:{Text(store.errorMessage ?? "")} } }
}
struct RootView:View {
    @EnvironmentObject var store:PrismStore
    @AppStorage("introComplete") var complete=false
    @Environment(\.accessibilityReduceMotion) var reduce
    @State private var splash=true
    var body:some View {
        Group { if splash {Splash()} else if !complete {Intro {complete=true}} else {NavigationStack {Gallery()}} }
            .task { if reduce {splash=false} else {try? await Task.sleep(for:.milliseconds(600));withAnimation(.easeOut(duration:0.22)){splash=false}} }
    }
}
struct Splash:View {
    @Environment(\.accessibilityReduceMotion) var reduce
    @State var expand=false
    var body:some View {
        ZStack { Prism.paper.ignoresSafeArea();VStack(spacing:24){PrismMark().frame(width:145,height:145).scaleEffect(expand ? 1:0.78);Text("Resin Rainbow").font(.system(.largeTitle,design:.serif,weight:.black));Text("A studio for color.").foregroundStyle(Prism.muted)} }
            .onAppear {withAnimation(reduce ? nil:.spring(response:0.5,dampingFraction:0.64)){expand=true}}
    }
}
struct Intro:View {
    @EnvironmentObject var store:PrismStore
    var finish:()->Void
    @State var page=0
    var body:some View { PaperScreen {
        PrismMark().frame(height:180).accessibilityHidden(true)
        Text(page==0 ? "Color is a language." : "Make it your own.").font(.system(.largeTitle,design:.serif,weight:.black))
        Text(page==0 ? "Build collections, explore hue relationships and find colors that work together." : "Blend digital colors, compare text legibility and save real results to your gallery. Everything stays on this device.").foregroundStyle(Prism.muted)
        HStack{ForEach(0..<2){i in Capsule().fill(i==page ? Prism.ink:Prism.ink.opacity(0.15)).frame(width:32,height:5)}}.accessibilityLabel("Page \(page+1) of 2")
        Button(page==0 ? "Continue": "Open Studio") {if page==0{withAnimation{page=1}}else{finish()}}.buttonStyle(PrismButton()).accessibilityIdentifier("introContinue")
        #if DEBUG
        if page==1 {Button("Explore sample palettes"){store.installSamples();finish()}.buttonStyle(.bordered)}
        #endif
    }}
}
