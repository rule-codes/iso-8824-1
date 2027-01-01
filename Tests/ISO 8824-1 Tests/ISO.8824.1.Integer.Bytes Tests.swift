import ISO_8824_1
import Standard_Library_Extensions_Test_Support
import Testing

@Suite
struct `ISO.8824.1.Integer.Bytes Tests` {
    @Test
    func `a place outside the bytes of a number holds zero`() {
        let bytes = ISO.`8824`.`1`.Integer.Bytes(0x0102 as UInt)
        #expect(Array(bytes) == [1, 2])
        #expect(bytes[bytes.endIndex] == 0)
        #expect(bytes[bytes.startIndex.advanced(by: -1)] == 0)
        #expect(bytes[bytes.startIndex.advanced(by: -1000)] == 0)
        #expect(bytes[bytes.endIndex.advanced(by: .max)] == 0)
        #expect(bytes[bytes.endIndex.advanced(by: .max).advanced(by: 1)] == 0)
        #expect(bytes[bytes.endIndex.advanced(by: -.max)] == 0)
    }

    @Test
    func `every byte of the smallest and the largest number is given`() {
        #expect(Array(ISO.`8824`.`1`.Integer.Bytes(UInt8.max)) == [0xFF])
        #expect(Array(ISO.`8824`.`1`.Integer.Bytes(Int8.min)) == [0x80])
        #expect(Array(ISO.`8824`.`1`.Integer.Bytes(UInt128.max)) == Array(repeating: 0xFF, count: 16))
        #expect(Array(ISO.`8824`.`1`.Integer.Bytes(0x01_02_03_04_05_06_07_08 as UInt64)) == [1, 2, 3, 4, 5, 6, 7, 8])
    }

    @Test(.hang)
    func `an index moves as far as Int counts, and one step more traps`() async {
        let end = ISO.`8824`.`1`.Integer.Bytes(0).endIndex
        let far = end.advanced(by: -.max)
        #expect(far.distance(to: end) == .max)
        await #expect(processExitsWith: .failure) {
            print(ISO.`8824`.`1`.Integer.Bytes(0).endIndex.advanced(by: .min))
        }
        await #expect(processExitsWith: .failure) {
            let end = ISO.`8824`.`1`.Integer.Bytes(0).endIndex
            print(end.advanced(by: -.max).distance(to: end.advanced(by: 1)))
        }
    }
}
