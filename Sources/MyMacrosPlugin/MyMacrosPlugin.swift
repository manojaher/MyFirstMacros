//
//  MyMacrosPlugin.swift
//  MyFirstMacro
//
//  Created by Manoj Aher on 23/11/25.
//

import SwiftSyntax
import SwiftSyntaxMacros
import SwiftCompilerPlugin
import SwiftDiagnostics

// MARK: - StringifyMacro
public struct StringifyMacro: ExpressionMacro {
    public static func expansion(
        of node: some FreestandingMacroExpansionSyntax,
        in context: some MacroExpansionContext
    ) throws -> ExprSyntax {
        guard let argument = node.argumentList.first?.expression else {
            throw MacroError.missingArgument
        }
        
        return "(\(argument), \(literal: argument.description))"
    }
}


// MARK: - AddInitMacro
public struct AddInitMacro: MemberMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        guard let structDecl = declaration.as(StructDeclSyntax.self) else {
            throw MacroError.notAStruct
        }
        
        let members = structDecl.memberBlock.members
        let properties = members.compactMap { member -> (String, String)? in
            guard let variable = member.decl.as(VariableDeclSyntax.self),
                  let binding = variable.bindings.first,
                  let identifier = binding.pattern.as(IdentifierPatternSyntax.self),
                  let type = binding.typeAnnotation?.type else {
                return nil
            }
            return (identifier.identifier.text, type.description.trimmingCharacters(in: .whitespaces))
        }
        
        let parameters = properties
            .map { "\($0.0): \($0.1)" }
            .joined(separator: ", ")
        
        let assignments = properties
            .map { "self.\($0.0) = \($0.0)" }
            .joined(separator: "\n")
        
        let initializer: DeclSyntax = """
            init(\(raw: parameters)) {
                \(raw: assignments)
            }
            """
        
        return [initializer]
    }
}

// MARK: - AddInitMacro
public struct PublicInitMacro: MemberMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        guard let structDecl = declaration.as(StructDeclSyntax.self) else {
            context.diagnose(Diagnostic(
                node: node,
                message: MacroDiagnostic.notAStruct
            ))
            return []
        }
        
        let members = structDecl.memberBlock.members
        var properties: [(name: String, type: String, defaultValue: String?)] = []
        
        for member in members {
            guard let variable = member.decl.as(VariableDeclSyntax.self),
                  variable.bindingSpecifier.text == "var" || variable.bindingSpecifier.text == "let",
                  let binding = variable.bindings.first,
                  let identifier = binding.pattern.as(IdentifierPatternSyntax.self),
                  let type = binding.typeAnnotation?.type else {
                continue
            }
            
            // Skip computed properties
            if binding.accessorBlock != nil { continue }
            
            let defaultValue = binding.initializer?.value.description
            properties.append((
                name: identifier.identifier.text,
                type: type.description.trimmingCharacters(in: .whitespaces),
                defaultValue: defaultValue
            ))
        }
        
        let parameters = properties.map { prop in
            if let defaultValue = prop.defaultValue {
                return "\(prop.name): \(prop.type) = \(defaultValue)"
            }
            return "\(prop.name): \(prop.type)"
        }.joined(separator: ",\n        ")
        
        let assignments = properties
            .map { "self.\($0.name) = \($0.name)" }
            .joined(separator: "\n        ")
        
        let initializer: DeclSyntax = """
            public init(
                \(raw: parameters)
            ) {
                \(raw: assignments)
            }
            """
        
        return [initializer]
    }
}


enum MacroError: Error, CustomStringConvertible {
    case missingArgument
    case notAStruct
    
    var description: String {
        switch self {
        case .missingArgument:
            return "#stringify requires an argument"
        case .notAStruct:
            return "@AddInit can only be applied to a struct"
        }
    }
}

enum MacroDiagnostic: String, DiagnosticMessage {
    var diagnosticID: SwiftDiagnostics.MessageID {
        MessageID(domain: "MyFirstMacro", id: rawValue)
    }
    
    var severity: SwiftDiagnostics.DiagnosticSeverity {
        .error
    }
    
    case missingArgument
    case notAStruct
    
    var message: String {
        switch self {
        case .missingArgument:
            return "macro requires an argument"
        case .notAStruct:
            return "macro can be applied only on struct"
        }
    }
}

@main
struct MyMacrosPlugin: CompilerPlugin {
    let providingMacros: [Macro.Type] = [
        StringifyMacro.self,
        AddInitMacro.self,
        PublicInitMacro.self
    ]
}

