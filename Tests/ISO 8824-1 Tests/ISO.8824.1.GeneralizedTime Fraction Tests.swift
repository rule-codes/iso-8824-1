import Testing

@testable import ISO_8824_1

enum `ISO.8824.1.GeneralizedTime Fraction Tests` {}

extension `ISO.8824.1.GeneralizedTime Fraction Tests` {
    @Suite
    struct `Generalized time small fractions` {
        @Test(arguments: [(0.00001, "00001"), (0.000015, "000015"), (0.5, "5"), (0.0001, "0001")])
        func `a small fraction is written as plain digits`(_ fraction: Double, _ digits: String) throws {
            let time = try ISO.`8824`.`1`.GeneralizedTime(
                year: 2020,
                month: 3,
                day: 3,
                hours: 3,
                minutes: 3,
                seconds: 3,
                fractionalSeconds: fraction
            )
            #expect(String(decoding: time._rawFractionalSeconds, as: UTF8.self) == digits)
        }

        @Test(arguments: [
            0, .leastNonzeroMagnitude, .leastNormalMagnitude, 1e-300, 1.5e-05, 9.999e-05, 0.0001, 0.1, 0.3333333333333333, 0.9999999999999999,
        ])
        func `a fraction is written as digits that read back as the same fraction`(_ fraction: Double) throws {
            let written = try Self.time(fraction)
            let read = try ISO.`8824`.`1`.GeneralizedTime(
                year: 2020,
                month: 3,
                day: 3,
                hours: 3,
                minutes: 3,
                seconds: 3,
                rawFractionalSeconds: written.rawFractionalSeconds
            )
            #expect(read.fractionalSeconds == fraction)
            #expect(read == written)
        }

        @Test(arguments: [-0.5, 1, .infinity, .nan])
        func `a fraction outside 0 to 1 is refused`(_ fraction: Double) {
            #expect(throws: ISO.`8824`.`1`.Error.self) { try Self.time(fraction) }
        }

        @Test
        func `a fraction of one has no digits`() {
            var digits = ArraySlice<UInt8>()
            #expect(throws: ISO.`8824`.`1`.Error.self) { try digits.append(fractionalSeconds: 1) }
            #expect(digits.isEmpty)
        }

        @Test
        func `digits that round to one whole second are refused`() {
            #expect(throws: ISO.`8824`.`1`.Error.self) {
                try ISO.`8824`.`1`.GeneralizedTime(
                    year: 2020,
                    month: 3,
                    day: 3,
                    hours: 3,
                    minutes: 3,
                    seconds: 3,
                    rawFractionalSeconds: ArraySlice(repeating: UInt8(ascii: "9"), count: 20)
                )
            }
        }

        static func time(_ fraction: Double) throws(ISO.`8824`.`1`.Error) -> ISO.`8824`.`1`.GeneralizedTime {
            try ISO.`8824`.`1`.GeneralizedTime(
                year: 2020,
                month: 3,
                day: 3,
                hours: 3,
                minutes: 3,
                seconds: 3,
                fractionalSeconds: fraction
            )
        }

        @Test(arguments: ["5e5", "5e-3", "+5", "5.5", "5 "])
        func `raw fractional seconds must be digits`(_ raw: String) {
            #expect(throws: ISO.`8824`.`1`.Error.self) {
                try ISO.`8824`.`1`.GeneralizedTime(
                    year: 2020,
                    month: 3,
                    day: 3,
                    hours: 3,
                    minutes: 3,
                    seconds: 3,
                    rawFractionalSeconds: ArraySlice(raw.utf8)
                )
            }
        }
    }
}
