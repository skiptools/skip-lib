// Copyright 2023–2026 Skip
import Testing

@Suite struct BoolTests {
    @Test func boolInitializer() throws {
        let b = true
        #expect(Bool(b) == true)
        #expect(!Bool(false))
    }
}
