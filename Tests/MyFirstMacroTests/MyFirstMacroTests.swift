import SwiftSyntaxMacros
import MyMacrosPlugin
import SwiftSyntaxMacrosTestSupport
import XCTest

final class AddInitMacroTests: XCTestCase {
    let testMacros: [String: Macro.Type] = [
        "AddInit": AddInitMacro.self,
    ]
    
    func testAddInitGeneratesInitializer() {
        assertMacroExpansion(
            """
            @AddInit
            struct User {
                let name: String
                let age: Int
            }
            """,
            expandedSource: """
            struct User {
                let name: String
                let age: Int
            
                init(name: String, age: Int) {
                    self.name = name
                    self.age = age
                }
            }
            """,
            macros: testMacros
        )
    }
    
    func testAddInitFailsOnClass() {
        assertMacroExpansion(
            """
            @AddInit
            class User {
                let name: String
            }
            """,
            expandedSource: """
            class User {
                let name: String
            }
            """,
            diagnostics: [
                DiagnosticSpec(message: "@AddInit can only be applied to a struct", line: 1, column: 1)
            ],
            macros: testMacros
        )
    }
}
