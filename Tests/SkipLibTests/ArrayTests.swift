// Copyright 2023–2026 Skip
import Testing

@Suite struct ArrayTests {
    @Test func arrayLiteralInit() {
        let emptyArray: [Int] = []
        #expect(emptyArray.count == 0)

        let emptyArray2: Array<Int> = []
        #expect(emptyArray2.count == 0)

        let emptyArray3 = [Int]()
        #expect(emptyArray3.count == 0)

        let emptyArray4 = Array<Int>()
        #expect(emptyArray4.count == 0)

        let singleElementArray = [1]
        #expect(singleElementArray.count == 1)
        #expect(singleElementArray[0] == 1)

        let multipleElementArray = [1, 2]
        #expect(multipleElementArray.count == 2)
        #expect(multipleElementArray[0] == 1)
        #expect(multipleElementArray[1] == 2)
    }

    @Test func arrayIndex() {
        let a = [1, 2, 3]
        let index: Array.Index? = a.firstIndex(of: 2)
        #expect(index == 1)
    }

    @Test func optionalElements() {
        var optionalArray: [Int?] = [1, nil, 2]
        #expect(optionalArray.count == 3)
        #expect(optionalArray[0] == 1)
        #expect(optionalArray[1] == nil)
        #expect(optionalArray[2] == 2)

        optionalArray.append(nil)
        #expect(optionalArray[3] == nil)
    }

    @Test func append() {
        var array = [1, 2]
        array.append(3)
        #expect(array.count == 3)
        #expect(array[2] == 3)

        var array2 = array
        array2.append(4)
        #expect(array2.count == 4)
        #expect(array2[3] == 4)
        #expect(array.count == 3)

        var combined: [Int] = []
        combined.append(contentsOf: array)
        #expect(combined == [1, 2, 3])
        combined.append(contentsOf: array2)
        #expect(combined == [1, 2, 3, 1, 2, 3, 4])
    }

    @Test func add() {
        let array1 = [1, 2, 3]
        let array2 = [4, 5, 6]
        var combined = array1 + array2
        #expect(combined == [1, 2, 3, 4, 5, 6])
        combined += [7, 8]
        #expect(combined == [1, 2, 3, 4, 5, 6, 7, 8])
    }

    @Test func appendDidSet() {
        let holder = ArrayHolder()
        #expect(holder.arraySetCount == 0)

        holder.array.append(1)
        #expect(holder.array.count == 1)
        #expect(holder.arraySetCount == 1)

        var array = holder.array
        #expect(array.count == 1)
        array.append(2)
        #expect(array.count == 2)
        #expect(holder.array.count == 1)
        #expect(holder.arraySetCount == 1)

        holder.array.append(3)
        holder.array.append(4)
        #expect(holder.array.count == 3)
        #expect(holder.arraySetCount == 3)
        #expect(array.count == 2)
    }

    @Test func addDidSet() {
        let holder = ArrayHolder()
        #expect(holder.arraySetCount == 0)

        holder.array += [1, 2, 3]
        #expect(holder.array == [1, 2, 3])
        #expect(holder.arraySetCount == 1)

        var array = holder.array
        array += [4]
        #expect(array.count == 4)
        #expect(holder.array.count == 3)
        #expect(holder.arraySetCount == 1)

        holder.array += [4, 5]
        #expect(holder.array.count == 5)
        #expect(holder.arraySetCount == 2)
        #expect(array.count == 4)
    }

    @Test func subscriptDidSet() {
        let holder = ArrayHolder()
        holder.array.append(1)
        #expect(holder.array.count == 1)
        #expect(holder.arraySetCount == 1)

        var array = holder.array
        array[0] = 100
        #expect(holder.array[0] == 1)
        #expect(holder.array.count == 1)
        #expect(holder.arraySetCount == 1)

        holder.array[0] = 99
        #expect(holder.array[0] == 99)
        #expect(holder.array.count == 1)
        #expect(holder.arraySetCount == 2)
        #expect(array[0] == 100)
    }

    @Test func nestedSubscriptDidSet() {
        let holder = ArrayHolder()
        holder.arrayOfArrays.append([1, 2, 3])
        #expect(holder.arrayOfArrays.count == 1)
        #expect(holder.arraySetCount == 1)

        var array = holder.arrayOfArrays
        array[0][1] = 200
        #expect(holder.arrayOfArrays[0] == [1, 2, 3])
        #expect(holder.arrayOfArrays.count == 1)
        #expect(holder.arraySetCount == 1)

        holder.arrayOfArrays[0][1] = 199
        #expect(holder.arrayOfArrays[0][1] == 199)
        #expect(holder.arrayOfArrays.count == 1)
        #expect(holder.arraySetCount == 2)
        #expect(array[0][1] == 200)
    }

    @Test func deepNestedArrays() {
        var nested: [[[[[Int]]]]] = [[[[[1]]]]]
        let nested0: [[[Int]]] = [[[-1]]]

        nested[0][0][0][0][0] = nested[0][0][0][0][0] + 1
        nested[0][0] = nested0
        nested[0][0][0][0][0] = nested[0][0][0][0][0] + 1
        #expect(nested[0][0][0][0][0] == 0)
    }

    @Test func arrayReferences() {
        var arr: [Int] = []
        arr.append(1)
        var arr2 = arr
        arr2.append(2)
        var arr3 = arr2
        arr3.append(3)

        arr.append(0)

        #expect(arr.count == 2)
        #expect(arr2.count == 2)
        #expect(arr3.count == 3)
    }

    @Test func insert() {
        var array = [1, 2]
        array.insert(3, at: 1)
        #expect(array.count == 3)
        #expect(array[0] == 1)
        #expect(array[1] == 3)
        #expect(array[2] == 2)

        var array2 = array
        array2.insert(4, at: 2)
        #expect(array2.count == 4)
        #expect(array2[0] == 1)
        #expect(array2[1] == 3)
        #expect(array2[2] == 4)
        #expect(array2[3] == 2)

        #expect(array.count == 3)
    }

    @Test func equalsSharedStorage() {
        let counter = EqualityCounter()
        let a = [CountedEquatable(1, counter), CountedEquatable(2, counter), CountedEquatable(3, counter)]
        let b = a
        // Copies share storage, so == should not compare elements
        #expect(a == b)
        #expect(counter.count == 0)

        let holder = CountedArrayHolder()
        holder.array = a
        #expect(holder.array == a)
        #expect(counter.count == 0)
    }

    @Test func equalsSharedReadOnlyStorage() {
        let counter = EqualityCounter()
        let a = Array(repeating: CountedEquatable(1, counter), count: 3)
        var b = a
        #expect(a == b)
        #expect(counter.count == 0)

        b[0] = CountedEquatable(2, counter)
        #expect(a != b)
        #expect(a[0].value == 1)
        #expect(b[0].value == 2)
    }

    @Test func equalsAfterMutation() {
        let counter = EqualityCounter()
        let a = [CountedEquatable(1, counter), CountedEquatable(2, counter), CountedEquatable(3, counter)]
        var b = a
        b[1] = CountedEquatable(4, counter)
        #expect(a != b)
        #expect(a[1].value == 2)
        #expect(b[1].value == 4)
        #expect(counter.count > 0)

        var c = a
        c[2].value = 5
        #expect(a != c)
        #expect(a[2].value == 3)

        var d = a
        d.append(CountedEquatable(4, counter))
        d.removeLast()
        #expect(a == d)
    }

    @Test func equalsDifferentCount() {
        let counter = EqualityCounter()
        let a = [CountedEquatable(1, counter), CountedEquatable(2, counter), CountedEquatable(3, counter)]
        var b = a
        b.append(CountedEquatable(4, counter))
        // Different counts should be unequal without comparing elements
        #expect(a != b)
        #expect(b != a)
        #expect(counter.count == 0)

        #expect([Int]() != [1])
        #expect([1, 2] != [1, 2, 3])
    }

    @Test func equalsSeparateStorage() {
        let counter = EqualityCounter()
        let a = [CountedEquatable(1, counter), CountedEquatable(2, counter), CountedEquatable(3, counter)]
        let b = a.map { CountedEquatable($0.value, counter) }
        #expect(a == b)
        #expect(counter.count == 3)

        let c = a.map { CountedEquatable($0.value == 3 ? 4 : $0.value, counter) }
        #expect(a != c)

        #expect([1, 2, 3] == [1, 2, 3])
        #expect([1, 2, 3] != [1, 2, 4])
        #expect([[1, 2], [3]] == [[1, 2], [3]])
        #expect([Int]() == [Int]())
    }

    @Test func equalsNonArraySequence() {
        #if SKIP
        // Kotlin Array.equals also accepts non-Array Sequences
        let a = [1, 2, 3]
        #expect(a.equals(stride(from: 1, through: 3, by: 1)))
        #expect(!a.equals(stride(from: 1, through: 4, by: 1)))
        #expect(!a.equals(stride(from: 1, through: 2, by: 1)))
        #endif
    }

    @Test func equalsSliceSharingStorage() {
        #if SKIP
        // Slices share the array's backing list but have their own bounds
        let a = [1, 2, 3]
        #expect(!a.equals(a[1...]))
        #expect(!a.equals(a[..<2]))
        #expect(a.equals(a[0...]))
        #endif
    }
}

private final class EqualityCounter {
    var count = 0
}

private struct CountedEquatable: Equatable {
    var value: Int
    let counter: EqualityCounter

    init(_ value: Int, _ counter: EqualityCounter) {
        self.value = value
        self.counter = counter
    }

    static func ==(lhs: CountedEquatable, rhs: CountedEquatable) -> Bool {
        lhs.counter.count += 1
        return lhs.value == rhs.value
    }
}

private class CountedArrayHolder {
    var array: [CountedEquatable] = []
}

// Ensure that array generic extensions are transpiled correctly
extension Array {
    var forceFirst: Element? {
        return self[0]
    }
}

private class ArrayHolder {
    var array: [Int] = [] {
        didSet {
            arraySetCount += 1
        }
    }
    var arraySetCount = 0

    var arrayOfArrays: [[Int]] = [] {
        didSet {
            arraySetCount += 1
        }
    }
}
