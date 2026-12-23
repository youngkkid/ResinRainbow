import Foundation
import SwiftUI

struct RGB: Codable, Hashable {
    let r: Int, g: Int, b: Int
    init(_ r: Int, _ g: Int, _ b: Int) { self.r=max(0,min(255,r)); self.g=max(0,min(255,g)); self.b=max(0,min(255,b)) }
    init?(hex: String) {
        let s=hex.trimmingCharacters(in:.whitespacesAndNewlines)
        let raw=s.hasPrefix("#") ? String(s.dropFirst()) : s
        guard raw.count == 6, raw.utf8.allSatisfy({ (48...57).contains($0) || (65...70).contains($0) || (97...102).contains($0) }), let number=Int(raw,radix:16) else { return nil }
        self.init((number >> 16)&255,(number >> 8)&255,number&255)
    }
    var hex: String { String(format:"#%02X%02X%02X",r,g,b) }
    var color: Color { Color(red:Double(r)/255,green:Double(g)/255,blue:Double(b)/255) }
    var luminance: Double {
        func linear(_ n:Int)->Double { let x=Double(n)/255; return x <= 0.04045 ? x/12.92 : pow((x+0.055)/1.055,2.4) }
        return 0.2126*linear(r)+0.7152*linear(g)+0.0722*linear(b)
    }
    var labelColor: Color { RGB.contrast(self,RGB(0,0,0)) >= RGB.contrast(self,RGB(255,255,255)) ? .black : .white }
    static func contrast(_ a:RGB,_ b:RGB)->Double { (max(a.luminance,b.luminance)+0.05)/(min(a.luminance,b.luminance)+0.05) }
    static func mix(_ a:RGB,_ b:RGB,percent:Int)->RGB {
        let t=Double(max(0,min(100,percent)))/100
        func ch(_ x:Int,_ y:Int)->Int { Int((Double(x)*(1-t)+Double(y)*t).rounded()) }
        return RGB(ch(a.r,b.r),ch(a.g,b.g),ch(a.b,b.b))
    }
    func shifted(_ degrees:Double)->RGB {
        let x=Double(r)/255,y=Double(g)/255,z=Double(b)/255
        let v=max(x,y,z), d=v-min(x,y,z)
        if d == 0 { return self }
        var h:Double
        if v == x { h=60*((y-z)/d).truncatingRemainder(dividingBy:6) }
        else if v == y { h=60*((z-x)/d+2) }
        else { h=60*((x-y)/d+4) }
        h=(h+degrees).truncatingRemainder(dividingBy:360); if h<0 {h+=360}
        let q=d*(1-abs((h/60).truncatingRemainder(dividingBy:2)-1)), m=v-d
        let triple:(Double,Double,Double)
        switch h { case 0..<60: triple=(d,q,0); case 60..<120: triple=(q,d,0); case 120..<180:triple=(0,d,q); case 180..<240:triple=(0,q,d); case 240..<300:triple=(q,0,d); default:triple=(d,0,q) }
        return RGB(Int(((triple.0+m)*255).rounded()),Int(((triple.1+m)*255).rounded()),Int(((triple.2+m)*255).rounded()))
    }
}
enum HarmonyKind:String,CaseIterable,Identifiable { case complementary="Complementary", analogous="Analogous", triadic="Triadic"
    var id:String { rawValue }
    func colors(_ base:RGB)->[RGB] { switch self {case .complementary:return [base,base.shifted(180)];case .analogous:return [base.shifted(-30),base,base.shifted(30)];case .triadic:return [base,base.shifted(120),base.shifted(240)]} }
}
struct Swatch: Codable,Identifiable,Hashable { var id=UUID(); var name:String; var rgb:RGB }
struct Palette:Codable,Identifiable,Hashable { var id=UUID(); var name:String; var note:String=""; var swatches:[Swatch]=[] }
enum Badge:String, Codable,CaseIterable,Identifiable { case firstPalette="First Palette", firstSwatch="First Swatch", harmony="Harmony Maker", blend="Blend Lab", contrast="Legibility Lens", spectrum="Full Spectrum"
    var id:String { rawValue }
    var detail:String { switch self {case .firstPalette:return "Create a palette";case .firstSwatch:return "Save your first swatch";case .harmony:return "Save a calculated harmony";case .blend:return "Save an interpolated color";case .contrast:return "Save a contrast pair";case .spectrum:return "Have five saved swatches"} }
}
struct Archive: Codable { var palettes:[Palette]=[]; var earned:Set<Badge>=[] }

struct ColorInputDraft {
    var hex:String
    var r:String, g:String, b:String
    private(set) var mode="HEX"
    init(_ color:RGB){hex=color.hex;r=String(color.r);g=String(color.g);b=String(color.b)}
    var color:RGB? {
        if mode=="HEX" {return RGB(hex:hex)}
        guard let x=Int(r),let y=Int(g),let z=Int(b),(0...255).contains(x),(0...255).contains(y),(0...255).contains(z) else{return nil}
        return RGB(x,y,z)
    }
    mutating func switchMode(_ next:String)->Bool {
        guard next != mode else{return true}
        guard ["HEX","RGB"].contains(next),let value=color else{return false}
        hex=value.hex;r=String(value.r);g=String(value.g);b=String(value.b)
        mode=next;return true
    }
}
