# MyFirstMacro

A Swift Macro collection that simplifies common coding tasks, including stringification and automatic initializer generation for structs.

## Macros

### 1. #stringify
A freestanding expression macro that returns a tuple containing the result of an expression and its source code representation.

**Usage:**
```swift
let (result, code) = #stringify(a + b)
print("The value \(result) was produced by the code \"\(code)\"")
```

### 2. @AddInit
A member attribute macro that automatically generates a memberwise initializer for a `struct`.
This is useful for internal structs where you want a cleaner definition without manually writing the `init`.

**Usage:**
```swift
@AddInit
struct User {
    let name: String
    let age: Int
}

// Generates:
// init(name: String, age: Int) {
//     self.name = name
//     self.age = age
// }
```

### 3. @PublicInit
Similar to `@AddInit`, but generates a `public` initializer. This is essential for structs in a library or module that need to be instantiated from outside the module. It also respects default values provided in the property declarations.

**Usage:**
```swift
@PublicInit
public struct Settings {
    public let isEnabled: Bool
    public var maxRetries: Int = 3
}

// Generates:
// public init(isEnabled: Bool, maxRetries: Int = 3) {
//     self.isEnabled = isEnabled
//     self.maxRetries = maxRetries
// }
```

## Installation

### Swift Package Manager

Add the following to your `Package.swift` file's dependencies:

```swift
dependencies: [
    .package(url: "https://github.com/your-username/MyFirstMacro.git", from: "1.0.0")
]
```

And add the product to your target's dependencies:

```swift
targets: [
    .target(
        name: "YourTarget",
        dependencies: [
            .product(name: "MyFirstMacros", package: "MyFirstMacro")
        ]
    )
]
```
