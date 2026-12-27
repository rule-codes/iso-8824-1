extension ISO.`8824`.`1`.Integer {

    public struct Bytes<Integer: FixedWidthInteger> {
        @usableFromInline var integer: Integer

        @inlinable
        public init(_ integer: Integer) {
            self.integer = integer
        }
    }
}

extension ISO.`8824`.`1`.Integer.Bytes: Hashable {}

extension ISO.`8824`.`1`.Integer.Bytes: Sendable where Integer: Sendable {}

extension ISO.`8824`.`1`.Integer.Bytes: RandomAccessCollection {
    @inlinable
    public var startIndex: Index {
        return Index(byteNumber: Int(self.integer.neededBytes))
    }

    @inlinable
    public var endIndex: Index {
        return Index(byteNumber: 0)
    }

    @inlinable
    public subscript(index: Index) -> UInt8 {

        let (shift, overflow) = (index._byteNumber &- 1).multipliedReportingOverflow(by: 8)
        return overflow ? 0 : UInt8(truncatingIfNeeded: Integer.Magnitude(truncatingIfNeeded: self.integer) >> shift)
    }
}

extension FixedWidthInteger {

    @inlinable
    package var neededBytes: Int {
        let neededBits = self.bitWidth - self.leadingZeroBitCount
        return (neededBits + 7) / 8
    }
}
