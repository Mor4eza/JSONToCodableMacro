// The Swift Programming Language
// https://docs.swift.org/swift-book

/// A macro that produces both a value and a string containing the
/// source code that generated the value. For example,
///
///     #stringify(x + y)
///
/// produces a tuple `(x + y, "x + y")`.
import Foundation

@freestanding(expression)
public macro JSONToStruct(_ json: String) -> Any = #externalMacro(module: "JSONToStructMacroMacros", type: "JSONToStructMacro")
