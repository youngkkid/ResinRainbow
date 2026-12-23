import Foundation
import SwiftUI
@MainActor final class PrismStore: ObservableObject {
    @Published private(set) var archive=Archive()
    @Published var errorMessage:String?
    @Published private(set) var archiveLocked=false
    @Published private(set) var recoveryNotice:String?
    let url:URL
    init(url:URL?=nil) {
        let base=FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0]
        self.url=url ?? base.appendingPathComponent("ResinRainbow/archive.json")
        loadArchive(initial:true)
    }
    private func loadArchive(initial:Bool=false) {
        do {
            let bytes=try Data(contentsOf:url)
            archive=try JSONDecoder().decode(Archive.self,from:bytes)
            archiveLocked=false
        } catch {
            if initial, (error as NSError).domain==NSCocoaErrorDomain,
               (error as NSError).code==NSFileReadNoSuchFileError { return }
            archiveLocked=true
            errorMessage="Could not read the palette archive. Saving is locked to preserve the original file. Retry reading it or contact support."
        }
    }
    func retryReading() {loadArchive()}
    @discardableResult func recoverWithBackup()->Bool {
        guard archiveLocked else{return false}
        let backup=url.deletingLastPathComponent().appendingPathComponent("archive-unreadable-"+UUID().uuidString+".json")
        do {
            try FileManager.default.copyItem(at:url,to:backup)
            let bytes=try JSONEncoder().encode(Archive())
            try bytes.write(to:url,options:.atomic)
            archive=Archive()
            archiveLocked=false
            recoveryNotice="Started a new gallery. Your original archive is preserved locally as "+backup.lastPathComponent+"."
            return true
        } catch {
            errorMessage="Recovery could not preserve the archive safely. Saving remains locked; original file was not intentionally replaced."
            return false
        }
    }
    var palettes:[Palette] {archive.palettes}
    func palette(_ id:UUID)->Palette? {palettes.first{$0.id==id}}
    @discardableResult private func commit(_ candidate:Archive)->Bool {
        guard !archiveLocked else {errorMessage="Saving is locked. Retry reading the archive or preserve a backup and start fresh in Prism Studio.";return false}
        var next=candidate
        if !next.palettes.isEmpty {next.earned.insert(.firstPalette)}
        let count=next.palettes.reduce(0){$0+$1.swatches.count}
        if count>0 {next.earned.insert(.firstSwatch)}
        if count>=5 {next.earned.insert(.spectrum)}
        do {try FileManager.default.createDirectory(at:url.deletingLastPathComponent(),withIntermediateDirectories:true); try JSONEncoder().encode(next).write(to:url,options:.atomic); archive=next; return true}
        catch {errorMessage="Could not save your changes. Try again.";return false}
    }
    static func validName(_ s:String,max:Int)->Bool {let t=s.trimmingCharacters(in:.whitespacesAndNewlines);return !t.isEmpty && t.count<=max}
    func savePalette(_ p:Palette)->Bool {guard Self.validName(p.name,max:50),p.note.count<=500 else{return false};var n=archive;var clean=p;clean.name=p.name.trimmingCharacters(in:.whitespacesAndNewlines)
        if let i=n.palettes.firstIndex(where:{$0.id==p.id}) {clean.swatches=n.palettes[i].swatches;n.palettes[i]=clean} else {guard n.palettes.count<100 else{errorMessage="The 100-palette limit is reached. Delete an unused collection before adding another.";return false};n.palettes.append(clean)};return commit(n)
    }
    @discardableResult func deletePalette(_ id:UUID)->Bool {var n=archive;n.palettes.removeAll{$0.id==id};return commit(n)}
    func saveSwatch(_ s:Swatch,palette id:UUID)->Bool {guard Self.validName(s.name,max:40),let i=archive.palettes.firstIndex(where:{$0.id==id}) else{return false};var n=archive;var clean=s;clean.name=s.name.trimmingCharacters(in:.whitespacesAndNewlines);if let j=n.palettes[i].swatches.firstIndex(where:{$0.id==s.id}) {n.palettes[i].swatches[j]=clean} else {guard n.palettes[i].swatches.count<50 else{errorMessage="This palette has 50 colors. Remove an unused color before adding another.";return false};n.palettes[i].swatches.append(clean)};return commit(n)}
    func deleteSwatch(_ id:UUID,palette p:UUID) {guard let i=archive.palettes.firstIndex(where:{$0.id==p}) else{return};var n=archive;n.palettes[i].swatches.removeAll{$0.id==id};commit(n)}
    func addResults(_ colors:[RGB],to id:UUID,badge:Badge)->Bool {guard let i=archive.palettes.firstIndex(where:{$0.id==id}),!colors.isEmpty,archive.palettes[i].swatches.count+colors.count<=50 else{return false};var n=archive;n.palettes[i].swatches.append(contentsOf:colors.enumerated().map {Swatch(name:"\(badge.rawValue) \($0.offset+1)",rgb:$0.element)});n.earned.insert(badge);return commit(n)}
    #if DEBUG
    func installSamples() {guard palettes.isEmpty else{return};var n=Archive();n.palettes=[Palette(name:"Prismatic study",note:"Three colors to explore.",swatches:[Swatch(name:"Tangerine",rgb:RGB(246,102,53)),Swatch(name:"Lilac",rgb:RGB(143,102,209)),Swatch(name:"Lagoon",rgb:RGB(35,184,179))])];commit(n)}
    #endif
}
