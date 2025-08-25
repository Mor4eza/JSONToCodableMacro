import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxMacros
import Foundation
@main
struct JSONToStructMacroPlugin: CompilerPlugin {
    let providingMacros: [Macro.Type] = [
        JSONToStructMacro.self,
    ]
}

public struct JSONToStructMacro: ExpressionMacro {
    public static func expansion(
        of node: some FreestandingMacroExpansionSyntax,
        in context: some MacroExpansionContext
    ) throws -> ExprSyntax {
        guard let jsonString = node.argumentList.first?.expression else {
            throw JSONToStructError.missingJSONArgument
        }
        
        guard let stringLiteral = jsonString.as(StringLiteralExprSyntax.self),
              let jsonText = stringLiteral.segments.first?.as(StringSegmentSyntax.self)?.content.text else {
            throw JSONToStructError.invalidJSONString
        }
        
        guard let jsonData = jsonText.data(using: .utf8) else {
            throw JSONToStructError.invalidJSONData
        }
        
        do {
            let jsonObject = try JSONSerialization.jsonObject(with: jsonData, options: [])
            let structDefinition = try generateStructDefinition(from: jsonObject, structName: "GeneratedStruct")
            return ExprSyntax(stringLiteral: structDefinition)
        } catch {
            throw JSONToStructError.jsonParsingFailed(error.localizedDescription)
        }
    }
    
    private static func generateStructDefinition(from jsonObject: Any, structName: String) throws -> String {
        guard let dictionary = jsonObject as? [String: Any] else {
            throw JSONToStructError.invalidJSONObject
        }
        
        var properties: [String] = []
        
        for (key, value) in dictionary {
            let type = swiftType(from: value)
            let property = "let \(key): \(type)"
            properties.append(property)
        }
        
        let propertiesString = properties.joined(separator: "\n    ")
        
        return """
        struct \(structName): Codable {
            \(propertiesString)
        }
        """
    }
    
    private static func swiftType(from value: Any) -> String {
        switch value {
        case is String:
            return "String"
        case is Int:
            return "Int"
        case is Double:
            return "Double"
        case is Bool:
            return "Bool"
        case let array as [Any]:
            if let first = array.first {
                let elementType = swiftType(from: first)
                return "[\(elementType)]"
            }
            return "[Any]"
        case let dictionary as [String: Any]:
            return "[String: Any]"
        default:
            return "Any"
        }
    }
}

enum JSONToStructError: Error, CustomStringConvertible {
    case missingJSONArgument
    case invalidJSONString
    case invalidJSONData
    case jsonParsingFailed(String)
    case invalidJSONObject
    
    var description: String {
        switch self {
        case .missingJSONArgument:
            return "Missing JSON string argument"
        case .invalidJSONString:
            return "Invalid JSON string format"
        case .invalidJSONData:
            return "Failed to convert JSON string to data"
        case .jsonParsingFailed(let error):
            return "JSON parsing failed: \(error)"
        case .invalidJSONObject:
            return "JSON must be a dictionary object"
        }
    }
}
