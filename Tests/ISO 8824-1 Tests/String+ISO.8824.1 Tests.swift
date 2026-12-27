import ISO_8824_1
import Testing

@Suite
struct `String+ISO.8824.1 Tests` {
    @Test
    func `a valid literal holds its text`() {
        let ia5: ISO.`8824`.`1`.IA5String = "a@b"
        let printable: ISO.`8824`.`1`.PrintableString = "a b"
        let visible: ISO.`8824`.`1`.VisibleString = "a*b"
        let utf8: ISO.`8824`.`1`.UTF8String = "a中"
        #expect([String(ia5), String(printable), String(visible), String(utf8)] == ["a@b", "a b", "a*b", "a中"])
    }

    @Test
    func `valid bytes become the content`() throws {
        let ia5 = try ISO.`8824`.`1`.IA5String(contentBytes: [0x7F])
        let printable = try ISO.`8824`.`1`.PrintableString(contentBytes: [0x42])
        let visible = try ISO.`8824`.`1`.VisibleString(contentBytes: [0x2A])
        let utf8 = try ISO.`8824`.`1`.UTF8String(contentBytes: [0xC3, 0xA9])
        #expect([String(ia5), String(printable), String(visible), String(utf8)] == ["\u{7F}", "B", "*", "é"])
    }
}
