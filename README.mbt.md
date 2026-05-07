# tiye/json5

> This document was generated with AI assistance and then reviewed/edited for this project.
> Contributions are welcome via PRs, and AI-assisted review may be used during the review process.

A lightweight JSON5 parser/serializer for MoonBit.

This package lets you parse JSON5 input (comments, trailing commas, single-quoted strings, unquoted keys, hex numbers, `Infinity`, `NaN`) and work with either:

- `Json5Value` (package-native value tree), or
- core `Json` (via helper APIs and traits).

## Features

- Parse JSON5 object/array/value syntax
- Support line comments `// ...` and block comments `/* ... */`
- Support trailing commas in objects and arrays
- Support unquoted object keys (identifier style)
- Support single-quoted strings
- Support number forms: decimal, exponent, hex (`0x10`), `Infinity`, `NaN`
- Convert between `Json5Value` and core `Json` using `ToJson` / `FromJson`

## Installation

Add this package to your MoonBit module dependencies (according to your workspace setup), then import and use:

```mbt nocheck
///|
let value = @json5.parse("{foo: 'bar'}")
```

## Quick Start

### Parse to `Json5Value`

```mbt check
///|
test "readme parse json5 value" {
  let value = @json5.parse("{foo: 'bar', nums: [1, 2,],}")
  guard value is @json5.Object(obj)
  assert_true(obj.get("foo") is Some(_))
}
```

### Stringify from `Json5Value`

```mbt check
///|
test "readme stringify json5 value" {
  let value = @json5.parse("{ok: true}")
  let text = @json5.stringify(value)
  // valid identifiers are written unquoted in JSON5
  assert_true(text.contains("ok:true"))
}
```

### Parse directly to core `Json`

```mbt check
///|
test "readme parse json5 to json" {
  let json = @json5.parse_json("{foo: [1, true, 'x']}")
  @json.json_inspect(json, content={ "foo": [1, true, "x"] })
}
```

### Stringify from core `Json`

```mbt check
///|
test "readme stringify json" {
  let text = @json5.stringify_json({ "name": "moonbit", "v": 1 })
  // valid identifiers are written unquoted in JSON5
  assert_true(text.contains("name:\"moonbit\""))
}
```

## Public API

- `parse(input : String) -> Json5Value raise Error`
- `parse_json(input : String) -> Json raise Error`
- `stringify(val : Json5Value) -> String`
- `stringify_json(json : Json) -> String raise @json.JsonDecodeError`

Types:

- `pub enum Json5Value { Null | True | False | Number(Double) | String(String) | Array(Array[Json5Value]) | Object(Map[String, Json5Value]) }`

Traits:

- `impl ToJson for Json5Value`
- `impl @json.FromJson for Json5Value`

## Error Handling

- `parse` / `parse_json` raise `Error` for malformed JSON5 text.
- `stringify_json` raises `@json.JsonDecodeError` if conversion from core `Json` to `Json5Value` fails.

Use `try`/`catch` when you need resilient decoding.

## Current Limitations

- Unicode escape in strings (`\uXXXX`) is not implemented yet.
- Serializer currently outputs compact text only (no pretty formatting mode).

## Tests

Run:

```bash
moon test
```
