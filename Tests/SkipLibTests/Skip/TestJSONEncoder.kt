// Copyright 2026 Skip
package skip.lib

import kotlin.reflect.KClass

/// A minimal JSON encoder for testing SkipLib's Codable dispatch without depending on SkipFoundation.
///
/// It produces compact JSON with sorted object keys, matching Foundation's `JSONEncoder` with `.sortedKeys`
/// for the simple values used in tests. It does not escape strings or format floating point numbers like Foundation.
class TestJSONEncoder: TopLevelEncoder<String>() {
    override fun encoder(): Encoder = TestJSONEncoderImpl()

    override fun output(from: Encoder): String = (from as TestJSONEncoderImpl).json()
}

internal abstract class TestJSONNode {
    abstract fun json(): String
}

internal class TestJSONScalar(val text: String): TestJSONNode() {
    override fun json(): String = text
}

internal class TestJSONArray: TestJSONNode() {
    val elements = mutableListOf<TestJSONNode>()

    override fun json(): String = elements.joinToString(",", "[", "]") { it.json() }
}

internal class TestJSONObject: TestJSONNode() {
    val members = mutableMapOf<String, TestJSONNode>()

    override fun json(): String = members.keys.sorted().joinToString(",", "{", "}") { "\"$it\":" + members[it]!!.json() }
}

private fun testJSONNode(value: Any?): TestJSONNode {
    return when (value) {
        null -> TestJSONScalar("null")
        is String -> TestJSONScalar("\"$value\"")
        is Boolean, is Byte, is Short, is Int, is Long, is Float, is Double, is UByte, is UShort, is UInt, is ULong -> TestJSONScalar(value.toString())
        is Encodable -> TestJSONEncoderImpl().also { value.encode(it) }
        else -> throw IllegalArgumentException("TestJSONEncoder cannot encode value of type ${value::class.qualifiedName}: $value")
    }
}

/// An encoder is itself a node whose value is whatever its containers encode.
internal class TestJSONEncoderImpl: TestJSONNode(), Encoder {
    var value: TestJSONNode? = null

    override val codingPath: Array<CodingKey> = Array()
    override val userInfo: Dictionary<CodingUserInfoKey, Any> = Dictionary()

    override fun json(): String = value?.json() ?: "{}"

    override fun <Key> container(keyedBy: KClass<Key>): KeyedEncodingContainer<Key> where Key: CodingKey {
        val obj = value as? TestJSONObject ?: TestJSONObject().also { value = it }
        return KeyedEncodingContainer(TestJSONKeyedContainer(obj))
    }

    override fun unkeyedContainer(): UnkeyedEncodingContainer {
        val array = value as? TestJSONArray ?: TestJSONArray().also { value = it }
        return UnkeyedEncodingContainer(TestJSONUnkeyedContainer(array))
    }

    override fun singleValueContainer(): SingleValueEncodingContainer = SingleValueEncodingContainer(TestJSONSingleValueContainer(this))
}

internal class TestJSONKeyedContainer(val obj: TestJSONObject): KeyedEncodingContainerProtocol<CodingKey> {
    override val codingPath: Array<CodingKey> = Array()

    private fun put(value: Any?, key: CodingKey) {
        obj.members[key.stringValue] = testJSONNode(value)
    }

    override fun encodeNil(forKey: CodingKey) = put(null, forKey)
    override fun encode(value: Boolean, forKey: CodingKey) = put(value, forKey)
    override fun encode(value: String, forKey: CodingKey) = put(value, forKey)
    override fun encode(value: Double, forKey: CodingKey) = put(value, forKey)
    override fun encode(value: Float, forKey: CodingKey) = put(value, forKey)
    override fun encode(value: Byte, forKey: CodingKey) = put(value, forKey)
    override fun encode(value: Short, forKey: CodingKey) = put(value, forKey)
    override fun encode(value: Int, forKey: CodingKey) = put(value, forKey)
    override fun encode(value: Long, forKey: CodingKey) = put(value, forKey)
    override fun encode(value: UByte, forKey: CodingKey) = put(value, forKey)
    override fun encode(value: UShort, forKey: CodingKey) = put(value, forKey)
    override fun encode(value: UInt, forKey: CodingKey) = put(value, forKey)
    override fun encode(value: ULong, forKey: CodingKey) = put(value, forKey)
    override fun <T> encode(value: T?, forKey: CodingKey) where T: Any = put(value, forKey)

    override fun <NestedKey> nestedContainer(keyedBy: KClass<NestedKey>, forKey: CodingKey): KeyedEncodingContainer<NestedKey> where NestedKey: CodingKey {
        val nested = TestJSONObject()
        obj.members[forKey.stringValue] = nested
        return KeyedEncodingContainer(TestJSONKeyedContainer(nested))
    }

    override fun nestedUnkeyedContainer(forKey: CodingKey): UnkeyedEncodingContainer {
        val nested = TestJSONArray()
        obj.members[forKey.stringValue] = nested
        return UnkeyedEncodingContainer(TestJSONUnkeyedContainer(nested))
    }

    override fun superEncoder(): Encoder = superEncoder(DictionaryCodingKey("super"))

    override fun superEncoder(forKey: CodingKey): Encoder {
        val encoder = TestJSONEncoderImpl()
        obj.members[forKey.stringValue] = encoder
        return encoder
    }
}

internal class TestJSONUnkeyedContainer(val array: TestJSONArray): UnkeyedEncodingContainerProtocol {
    override val codingPath: Array<CodingKey> = Array()
    override val count: Int
        get() = array.elements.size

    private fun append(value: Any?) {
        array.elements.add(testJSONNode(value))
    }

    override fun encodeNil() = append(null)
    override fun encode(value: Boolean) = append(value)
    override fun encode(value: String) = append(value)
    override fun encode(value: Double) = append(value)
    override fun encode(value: Float) = append(value)
    override fun encode(value: Byte) = append(value)
    override fun encode(value: Short) = append(value)
    override fun encode(value: Int) = append(value)
    override fun encode(value: Long) = append(value)
    override fun encode(value: UByte) = append(value)
    override fun encode(value: UShort) = append(value)
    override fun encode(value: UInt) = append(value)
    override fun encode(value: ULong) = append(value)
    override fun <T> encode(value: T) where T: Any = append(value)

    override fun <NestedKey> nestedContainer(keyedBy: KClass<NestedKey>): KeyedEncodingContainer<NestedKey> where NestedKey: CodingKey {
        val nested = TestJSONObject()
        array.elements.add(nested)
        return KeyedEncodingContainer(TestJSONKeyedContainer(nested))
    }

    override fun nestedUnkeyedContainer(): UnkeyedEncodingContainer {
        val nested = TestJSONArray()
        array.elements.add(nested)
        return UnkeyedEncodingContainer(TestJSONUnkeyedContainer(nested))
    }

    override fun superEncoder(): Encoder {
        val encoder = TestJSONEncoderImpl()
        array.elements.add(encoder)
        return encoder
    }
}

internal class TestJSONSingleValueContainer(val encoder: TestJSONEncoderImpl): SingleValueEncodingContainerProtocol {
    override val codingPath: Array<CodingKey> = Array()

    private fun set(value: Any?) {
        encoder.value = testJSONNode(value)
    }

    override fun encodeNil() = set(null)
    override fun encode(value: Boolean) = set(value)
    override fun encode(value: String) = set(value)
    override fun encode(value: Double) = set(value)
    override fun encode(value: Float) = set(value)
    override fun encode(value: Byte) = set(value)
    override fun encode(value: Short) = set(value)
    override fun encode(value: Int) = set(value)
    override fun encode(value: Long) = set(value)
    override fun encode(value: UByte) = set(value)
    override fun encode(value: UShort) = set(value)
    override fun encode(value: UInt) = set(value)
    override fun encode(value: ULong) = set(value)
    override fun <T> encode(value: T) where T: Any = set(value)

    override fun <NestedKey> nestedContainer(keyedBy: KClass<NestedKey>): KeyedEncodingContainer<NestedKey> where NestedKey: CodingKey = encoder.container(keyedBy)

    override fun nestedUnkeyedContainer(): UnkeyedEncodingContainer = encoder.unkeyedContainer()
}
