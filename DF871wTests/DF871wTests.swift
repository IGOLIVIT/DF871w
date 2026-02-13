//
//  DF871wTests.swift
//  DF871wTests
//

import Testing
@testable import DF871w

struct DF871wTests {
    
    @Test func appLaunches() async throws {
        // Smoke test - module loads
        #expect(Theme.accent != Theme.primaryText)
    }
}
