import JSONToStructMacro

let userJSON = """
{
    "name": "John Doe",
    "age": 30,
    "email": "john@example.com",
    "isActive": true,
    "scores": [95, 87, 92]
}
"""

// This will generate a struct at compile time
let userStructType = #JSONToStruct(userJSON)
