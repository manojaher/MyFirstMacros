// MARK: - stringify
@freestanding(expression)
public macro stringify<T>(_ value: T) -> (T, String) = #externalMacro(
    module: "MyMacrosPlugin",
    type: "StringifyMacros"
)

// MARK: - AddInit
@attached(member, names: named(init))
public macro AddInit() = #externalMacro(
    module: "MyMacrosPlugin",
    type: "AddInitMacro"
)


// MARK: - PublicInit
@attached(member, names: named(init))
public macro PublicInit() = #externalMacro(
    module: "MyMacrosPlugin",
    type: "PublicInitMacro"
)
