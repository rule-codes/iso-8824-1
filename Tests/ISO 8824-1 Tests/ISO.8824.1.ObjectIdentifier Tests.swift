import ISO_8824_1
import Testing

@Suite
struct `ISO.8824.1.ObjectIdentifier Tests` {
    static let values: [UInt] = {
        var values: [UInt] = [0, 1, 127, 128, 16383, 16384, 1 << 62, (1 << 63) - 1, 1 << 63, .max - 1, .max]
        var next: UInt = 1
        for step in 0..<200 {
            next = next &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            values.append(next >> (step % UInt.bitWidth))
        }
        return values
    }()

    static func sevenBitDigits(_ value: UInt) -> [UInt8] {
        var digits = [UInt8(value % 128)]
        var rest = value / 128
        while rest > 0 {
            digits.insert(UInt8(rest % 128) + 128, at: 0)
            rest /= 128
        }
        return digits
    }

    @Test
    func `a number is written in base 128, and one below 2^63 is read back without the bytes after it`() throws {
        for value in Self.values {
            var written: [UInt8] = []
            written.writeUsing7BitBytesASN1Discipline(unsignedInteger: value)
            #expect(written == Self.sevenBitDigits(value))
            var content = ([9] + written + [7, 8]).dropFirst()
            guard value < 1 << 63 else {
                #expect(throws: ISO.`8824`.`1`.Error.self) { try content.readUIntUsing8BitBytesASN1Discipline() }
                continue
            }
            #expect(try content.readUIntUsing8BitBytesASN1Discipline() == value)
            #expect(content == [7, 8])
        }
    }

    @Test(arguments: [
        [UInt8](), [0x81], [0x80, 0x01], [0x81, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x00], Array(repeating: 0xFF, count: 40),
    ])
    func `bytes that end early, start with a zero or exceed 63 bits are refused and stay unread`(_ bytes: [UInt8]) {
        var content = bytes[...]
        #expect(throws: ISO.`8824`.`1`.Error.self) { try content.readUIntUsing8BitBytesASN1Discipline() }
        #expect(content == bytes[...])
    }
}
