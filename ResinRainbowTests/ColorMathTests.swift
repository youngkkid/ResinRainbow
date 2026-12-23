import XCTest
@testable import ResinRainbow
final class ColorMathTests:XCTestCase {
    func testHex(){XCTAssertEqual(RGB(hex:"#FF0000"),RGB(255,0,0));XCTAssertNil(RGB(hex:"#GG0000"));XCTAssertNil(RGB(hex:"#ABC"));XCTAssertEqual(RGB(0,128,255).hex,"#0080FF")}
    func testHarmony(){let red=RGB(255,0,0);XCTAssertEqual(HarmonyKind.complementary.colors(red).last,RGB(0,255,255));XCTAssertEqual(HarmonyKind.triadic.colors(red),[red,RGB(0,255,0),RGB(0,0,255)]);XCTAssertEqual(HarmonyKind.analogous.colors(red),[RGB(255,0,128),red,RGB(255,128,0)]);XCTAssertEqual(RGB(128,128,128).shifted(180),RGB(128,128,128))}
    func testMix(){let a=RGB(0,0,0),b=RGB(255,255,255);XCTAssertEqual(RGB.mix(a,b,percent:50),RGB(128,128,128));XCTAssertEqual(RGB.mix(a,b,percent:0),a);XCTAssertEqual(RGB.mix(a,b,percent:100),b)}
    func testContrast(){let a=RGB(0,0,0),b=RGB(255,255,255);XCTAssertEqual(RGB.contrast(a,b),21,accuracy:0.000001);XCTAssertEqual(RGB.contrast(a,a),1,accuracy:0.000001);XCTAssertEqual(RGB.contrast(RGB(119,119,119),b),4.478,accuracy:0.002);XCTAssertEqual(RGB.contrast(a,b),RGB.contrast(b,a))}
    @MainActor func testPersistence() {let dir=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString);defer{try? FileManager.default.removeItem(at:dir)};let url=dir.appendingPathComponent("archive.json");let store=PrismStore(url:url);let p=Palette(name:"Study",note:"notes");XCTAssertFalse(store.savePalette(Palette(name:" ")));XCTAssertTrue(store.savePalette(p));let s=Swatch(name:"Blue",rgb:RGB(0,0,255));XCTAssertTrue(store.saveSwatch(s,palette:p.id));XCTAssertTrue(store.addResults([RGB(128,128,128)],to:p.id,badge:.blend));let restored=PrismStore(url:url);XCTAssertEqual(restored.palette(p.id)?.swatches.count,2);XCTAssertEqual(restored.palette(p.id)?.note,"notes");XCTAssertTrue(restored.archive.earned.contains(.blend));restored.deleteSwatch(s.id,palette:p.id);restored.deletePalette(p.id);let final=PrismStore(url:url);XCTAssertEqual(final.palettes.count,0);XCTAssertTrue(final.archive.earned.contains(.firstSwatch))}

    func testInputModePreservesInvalidDraft() {
        var draft=ColorInputDraft(RGB(0,128,255));draft.hex="#GGGGGG"
        XCTAssertFalse(draft.switchMode("RGB"));XCTAssertEqual(draft.mode,"HEX");XCTAssertNil(draft.color)
        draft.hex="#FF0080";XCTAssertTrue(draft.switchMode("RGB"));XCTAssertEqual(draft.r,"255")
        draft.r="256";XCTAssertFalse(draft.switchMode("HEX"));XCTAssertEqual(draft.mode,"RGB");XCTAssertNil(draft.color)
        draft.r="42";XCTAssertTrue(draft.switchMode("HEX"));XCTAssertEqual(draft.hex,"#2A0080")
    }
    @MainActor func testUnreadableArchiveProtectedAndRecovery() throws {
        let dir=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer{try? FileManager.default.removeItem(at:dir)}
        try FileManager.default.createDirectory(at:dir,withIntermediateDirectories:true)
        let url=dir.appendingPathComponent("archive.json");let damaged=Data("not json, preserve these bytes".utf8)
        try damaged.write(to:url)
        let store=PrismStore(url:url);XCTAssertTrue(store.archiveLocked)
        store.errorMessage=nil;XCTAssertFalse(store.savePalette(Palette(name:"New")));XCTAssertEqual(try Data(contentsOf:url),damaged)
        store.retryReading();XCTAssertTrue(store.archiveLocked);XCTAssertEqual(try Data(contentsOf:url),damaged)
        XCTAssertTrue(store.recoverWithBackup());XCTAssertFalse(store.archiveLocked)
        let backups=try FileManager.default.contentsOfDirectory(at:dir,includingPropertiesForKeys:nil).filter{$0.lastPathComponent.hasPrefix("archive-unreadable-")}
        XCTAssertEqual(backups.count,1);XCTAssertEqual(try Data(contentsOf:try XCTUnwrap(backups.first)),damaged)
        XCTAssertTrue(store.savePalette(Palette(name:"New")));XCTAssertEqual(PrismStore(url:url).palettes.count,1)
    }
    @MainActor func testLimitsHaveError() throws {
        let dir=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer{try? FileManager.default.removeItem(at:dir)}
        try FileManager.default.createDirectory(at:dir,withIntermediateDirectories:true)
        let url=dir.appendingPathComponent("archive.json")
        let palettes=(0..<100).map{Palette(name:"Palette "+String($0),swatches:(0..<50).map{Swatch(name:"Color "+String($0),rgb:RGB(0,0,0))})}
        try JSONEncoder().encode(Archive(palettes:palettes)).write(to:url)
        let store=PrismStore(url:url)
        XCTAssertFalse(store.savePalette(Palette(name:"Extra")));XCTAssertTrue(store.errorMessage?.contains("100-palette") ?? false)
        XCTAssertFalse(store.saveSwatch(Swatch(name:"Extra",rgb:RGB(0,0,0)),palette:palettes[0].id));XCTAssertTrue(store.errorMessage?.contains("50 colors") ?? false)
    }
}
