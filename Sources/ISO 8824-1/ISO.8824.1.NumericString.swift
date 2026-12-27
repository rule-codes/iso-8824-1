extension ISO.`8824`.`1` {

    public struct NumericString {

        public let bytes: ArraySlice<UInt8>

        @inlinable
        public init(contentBytes: ArraySlice<UInt8>) throws(ISO.`8824`.`1`.Error) {
            self.bytes = contentBytes
            guard Self._isValid(self.bytes) else {
                throw ISO.`8824`.`1`.Error.invalidStringRepresentation(
                    reason: "Invalid bytes for NumericString"
                )
            }
        }
    }
}

extension ISO.`8824`.`1`.NumericString {

    @inlinable
    public static var defaultIdentifier: ISO.`8824`.`1`.Identifier {
        .numericString
    }

    @inlinable
    public init(_ string: String) throws(ISO.`8824`.`1`.Error) {
        try self.init(contentBytes: ArraySlice(string.utf8))
    }

    @inlinable
    package static func _isValid(_ bytes: ArraySlice<UInt8>) -> Bool {
        bytes.allSatisfy {
            switch $0 {
            case UInt8(ascii: "0")...UInt8(ascii: "9"), UInt8(ascii: " "):
                return true

            default:
                return false
            }
        }
    }
}

extension ISO.`8824`.`1`.NumericString: Hashable {}

extension ISO.`8824`.`1`.NumericString: Sendable {}
