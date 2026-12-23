import ISO_8824_1
import ISO_8824_1_Test_Support
import Testing

@Suite
struct `ISO 8824-1 Tests` {
    @Test
    func `the module gives an object identifier at the path of part 1`() {
        let identifier: ISO.`8824`.`1`.ObjectIdentifier = "1.2.840.113549"
        #expect(identifier.oidComponents == [1, 2, 840, 113549])
        #expect(ISO.`8824`.`1`.Laws.bigEndianBytes(rebuild: 258))
    }
}
