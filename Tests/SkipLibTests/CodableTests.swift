// Copyright 2024–2026 Skip
import Testing
#if !SKIP
import Foundation
#endif

/// Encodes `value` as compact JSON with sorted keys: with Foundation's `JSONEncoder` natively,
/// and with `TestJSONEncoder` (Skip/TestJSONEncoder.kt) on Android, so that the same expected
/// JSON checks SkipLib's Kotlin Codable dispatch against Swift's behavior.
func encodeTestJSON<T: Encodable>(_ value: T) throws -> String {
    #if SKIP
    return TestJSONEncoder().encode(value)
    #else
    let encoder = JSONEncoder()
    encoder.outputFormatting = .sortedKeys
    return String(data: try encoder.encode(value), encoding: .utf8)!
    #endif
}

@Suite struct CodableTests {
    @Test func encodeStruct() throws {
        let json = try encodeTestJSON(CodableTestsStruct(string: "a", int: 1, bool: true, optional: nil, array: ["b", "c"]))
        #expect(json == #"{"array":["b","c"],"bool":true,"int":1,"string":"a"}"#)
    }

    @Test func encodeNestedStruct() throws {
        let json = try encodeTestJSON(CodableTestsNested(child: CodableTestsStruct(string: "a", int: 1, bool: false, optional: "x", array: [])))
        #expect(json == #"{"child":{"array":[],"bool":false,"int":1,"optional":"x","string":"a"}}"#)
    }

    @Test func encodeEnum() throws {
        let json = try encodeTestJSON(CodableTestsEnum.int(2))
        #expect(json == #"{"type":"int","value":2}"#)
    }

    @Test func encodeNestedArrayWithNil() throws {
        let json = try encodeTestJSON(CodableTestsNestedArray(array: [["a", nil], []]))
        #expect(json == #"{"array":[["a",null],[]]}"#)
    }

    @Test func encodeStringKeyedDictionary() throws {
        let json = try encodeTestJSON(CodableTestsStringKeys(dict: ["k": "v"]))
        #expect(json == #"{"dict":{"k":"v"}}"#)
    }

    @Test func encodeIntKeyedDictionary() throws {
        let json = try encodeTestJSON(CodableTestsIntKeys(dict: [1: "v"]))
        #expect(json == #"{"dict":{"1":"v"}}"#)
    }

    @Test func encodeEnumKeyedDictionary() throws {
        let json = try encodeTestJSON(CodableTestsEnumKeys(dict: [CodableTestsColor.red: "v"]))
        #expect(json == #"{"dict":["red","v"]}"#)
    }

    @Test func encodeNilOptionalDictionary() throws {
        let json = try encodeTestJSON(CodableTestsOptionalStringKeys(dict: nil))
        #expect(json == #"{}"#)
    }

    @Test func encodeEmptyOptionalEnumKeyedDictionary() throws {
        let json = try encodeTestJSON(CodableTestsOptionalEnumKeys(dict: [:]))
        #expect(json == #"{"dict":[]}"#)
    }

    @Test func encodeEmptyOptionalOptionalKeyedDictionary() throws {
        let json = try encodeTestJSON(CodableTestsOptionalOptionalKeys(dict: [:]))
        #expect(json == #"{"dict":[]}"#)
    }

    @Test func encodeOptionalOptionalKeyedDictionary() throws {
        let json = try encodeTestJSON(CodableTestsOptionalOptionalKeys(dict: ["k": "v"]))
        #expect(json == #"{"dict":["k","v"]}"#)
    }

    @Test func encodeOptionalStringKeyedDictionary() throws {
        let json = try encodeTestJSON(CodableTestsOptionalStringKeys(dict: ["k": "v"]))
        #expect(json == #"{"dict":{"k":"v"}}"#)
    }

    @Test func encodeOptionalIntKeyedDictionary() throws {
        let json = try encodeTestJSON(CodableTestsOptionalIntKeys(dict: [1: "v"]))
        #expect(json == #"{"dict":{"1":"v"}}"#)
    }

    @Test func encodeOptionalEnumKeyedDictionary() throws {
        let json = try encodeTestJSON(CodableTestsOptionalEnumKeys(dict: [CodableTestsColor.red: "v"]))
        #expect(json == #"{"dict":["red","v"]}"#)
    }

    @Test func encodeDictionaryWithNilValue() throws {
        let json = try encodeTestJSON(CodableTestsNilValues(dict: ["k": nil]))
        #expect(json == #"{"dict":{"k":null}}"#)
    }

    @Test func encodeOptionalDictionaryWithNilValue() throws {
        let json = try encodeTestJSON(CodableTestsOptionalNilValues(dict: ["k": nil]))
        #expect(json == #"{"dict":{"k":null}}"#)
    }

    @Test func encodeGenericKeyedDictionaryWithNilValue() throws {
        let json = try encodeTestJSON(CodableTestsGenericKeys<String>(dict: ["k": nil]))
        #expect(json == #"{"dict":{"k":null}}"#)
    }

    @Test func encodeNestedDictionary() throws {
        let json = try encodeTestJSON(CodableTestsNestedDictionary(dict: ["o": ["k": "v"]]))
        #expect(json == #"{"dict":{"o":{"k":"v"}}}"#)
    }

    @Test func encodeNestedEnumKeyedDictionary() throws {
        let json = try encodeTestJSON(CodableTestsNestedEnumKeys(dict: ["o": [CodableTestsColor.red: "v"]]))
        #expect(json == #"{"dict":{"o":["red","v"]}}"#)
    }

    @Test func encodeNestedDictionaryWithNilKey() throws {
        let nilKey: String? = nil
        let inner: [String?: String] = [nilKey: "a"]
        let json = try encodeTestJSON(CodableTestsNestedNilKey(dict: ["o": inner]))
        #expect(json == #"{"dict":{"o":[null,"a"]}}"#)
    }

    @Test func encodeArrayOfDictionaries() throws {
        let json = try encodeTestJSON(CodableTestsArrayOfDictionaries(array: [["k": "v"]]))
        #expect(json == #"{"array":[{"k":"v"}]}"#)
    }

    @Test func encodeArrayOfOptionalDictionaries() throws {
        let json = try encodeTestJSON(CodableTestsArrayOfOptionalDictionaries(array: [["k": "v"], nil]))
        #expect(json == #"{"array":[{"k":"v"},null]}"#)
    }
}

struct CodableTestsStruct: Encodable {
    var string: String
    var int: Int
    var bool: Bool
    var optional: String?
    var array: [String]
}

struct CodableTestsNested: Encodable {
    var child: CodableTestsStruct
}

struct CodableTestsNestedArray: Encodable {
    var array: [[String?]]
}

enum CodableTestsColor: String, Codable {
    case red
}

struct CodableTestsStringKeys: Encodable {
    var dict: [String: String]
}

struct CodableTestsIntKeys: Encodable {
    var dict: [Int: String]
}

struct CodableTestsEnumKeys: Encodable {
    var dict: [CodableTestsColor: String]
}

struct CodableTestsOptionalStringKeys: Encodable {
    var dict: [String: String]?
}

struct CodableTestsOptionalIntKeys: Encodable {
    var dict: [Int: String]?
}

struct CodableTestsOptionalEnumKeys: Encodable {
    var dict: [CodableTestsColor: String]?
}

struct CodableTestsOptionalOptionalKeys: Encodable {
    var dict: [String?: String]?
}

struct CodableTestsNilValues: Encodable {
    var dict: [String: String?]
}

struct CodableTestsOptionalNilValues: Encodable {
    var dict: [String: String?]?
}

struct CodableTestsGenericKeys<K: Hashable & Encodable>: Encodable {
    var dict: [K: String?]
}

struct CodableTestsNestedDictionary: Encodable {
    var dict: [String: [String: String]]
}

struct CodableTestsNestedEnumKeys: Encodable {
    var dict: [String: [CodableTestsColor: String]]
}

struct CodableTestsNestedNilKey: Encodable {
    var dict: [String: [String?: String]]
}

struct CodableTestsArrayOfDictionaries: Encodable {
    var array: [[String: String]]
}

struct CodableTestsArrayOfOptionalDictionaries: Encodable {
    var array: [[String: String]?]
}

// Just verify that this transpiles into valid code
enum CodableTestsEnum: Codable {
    case string(String?)
    case int(Int?)

    enum RawType: String, Codable {
        case string
        case int
    }

    enum CodingKeys: String, CodingKey {
        case type
        case value
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let rawType: RawType = try container.decode(RawType.self, forKey: .type)
        switch rawType {
        case .int:
            self = .int(try container.decodeIfPresent(Int.self, forKey: .value))
        case .string:
            self = .string(try container.decodeIfPresent(String.self, forKey: .value))
        }
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        let rawType: RawType
        switch self {
        case let .string(value):
            rawType = .string
            try container.encodeIfPresent(value, forKey: .value)
        case let .int(value):
            rawType = .int
            try container.encodeIfPresent(value, forKey: .value)
        }
        try container.encode(rawType, forKey: .type)
    }
}
