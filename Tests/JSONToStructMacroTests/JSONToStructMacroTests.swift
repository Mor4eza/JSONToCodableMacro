import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros
import SwiftSyntaxMacrosTestSupport
import XCTest

import JSONToStructMacroMacros

let testMacros: [String: Macro.Type] = [
    "JSONToStruct": JSONToStructMacro.self,
]

final class JSONToStructMacroTests: XCTestCase {
    
    func testBasicJSONToStruct() {
        assertMacroExpansion(
            """
            #JSONToStruct("{\\"name\\": \\"John\\", \\"age\\": 30}")
            """,
            expandedSource: """
            struct GeneratedStruct: Codable {
                let name: String
                let age: Int
            }
            """,
            macros: testMacros
        )
    }
    
    func testNestedJSONToStruct() {
        assertMacroExpansion(
            """
            #JSONToStruct("{\\"user\\": {\\"name\\": \\"Alice\\", \\"active\\": true}}")
            """,
            expandedSource: """
            struct GeneratedStruct: Codable {
                let user: [String: Any]
            }
            """,
            macros: testMacros
        )
    }
    
    func testArrayJSONToStruct() {
        assertMacroExpansion(
            """
            #JSONToStruct("{\\"tags\\": [\\"swift\\", \\"macro\\"]}")
            """,
            expandedSource: """
            struct GeneratedStruct: Codable {
                let tags: [String]
            }
            """,
            macros: testMacros
        )
    }
    
    func testComplexJSONToStruct() {
        assertMacroExpansion(
            """
            #JSONToStruct("{\\"name\\": \\"Bob\\", \\"age\\": 25, \\"isStudent\\": false, \\"grades\\": [85.5, 92.0, 78.5]}")
            """,
            expandedSource: """
            struct GeneratedStruct: Codable {
                let name: String
                let age: Int
                let isStudent: Bool
                let grades: [Double]
            }
            """,
            macros: testMacros
        )
    }
    
    func testInvalidJSON() {
        assertMacroExpansion(
            """
            #JSONToStruct("invalid json")
            """,
            expandedSource: """
            #JSONToStruct("invalid json")
            """,
            diagnostics: [
                DiagnosticSpec(message: "JSON parsing failed: The data couldn't be read because it isn't in the correct format.", line: 1, column: 1)
            ],
            macros: testMacros
        )
    }
}
