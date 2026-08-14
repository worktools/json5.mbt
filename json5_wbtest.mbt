///|
test "json5 basic parsing" {
  let val = parse("{\"foo\": \"bar\", \"baz\": 123.0}")
  match val {
    Object(obj) => {
      assert_true(obj.get("foo") == Some(Json5Value::String("bar")))
      assert_true(obj.get("baz") == Some(Json5Value::Number(123.0)))
    }
    _ => fail("expected object")
  }
}

///|
test "json5 advanced parsing" {
  let val = parse("{\"foo\": 'bar', \"inf\": Infinity, \"nan\": NaN}")
  match val {
    Object(obj) => {
      assert_true(obj.get("foo") == Some(Json5Value::String("bar")))
      assert_true(obj.get("inf") == Some(Json5Value::Number(1.0 / 0.0)))
      match obj.get("nan") {
        Some(Json5Value::Number(n)) => assert_true(n.is_nan())
        _ => fail("expected NaN")
      }
    }
    _ => fail("expected object")
  }
}

///|
test "json5 stringify" {
  let obj = Map::new()
  obj.set("foo", Json5Value::String("bar"))
  obj.set("baz", Json5Value::Number(123.0))
  let val = Object(obj)
  let s = stringify(val)
  // valid identifiers are written unquoted in JSON5
  assert_true(s.contains("foo:\"bar\""))
  assert_true(s.contains("baz:123"))
}

///|
test "json5 unquoted keys and trailing comma object" {
  let val = parse("{foo: 1, bar: 'x',}")
  match val {
    Object(obj) => {
      assert_true(obj.get("foo") == Some(Json5Value::Number(1.0)))
      assert_true(obj.get("bar") == Some(Json5Value::String("x")))
    }
    _ => fail("expected object")
  }
}

///|
test "json5 trailing comma array" {
  let val = parse("[1, 2, 3,]")
  match val {
    Array(arr) => {
      assert_eq(arr.length(), 3)
      assert_eq(arr[0], Json5Value::Number(1.0))
      assert_eq(arr[2], Json5Value::Number(3.0))
    }
    _ => fail("expected array")
  }
}

///|
test "json5 line and block comments" {
  let text = "{\n// line comment\nfoo: 1, /* block comment */ bar: 2\n}"
  let val = parse(text)
  match val {
    Object(obj) => {
      assert_true(obj.get("foo") == Some(Json5Value::Number(1.0)))
      assert_true(obj.get("bar") == Some(Json5Value::Number(2.0)))
    }
    _ => fail("expected object")
  }
}

///|
test "json5 hex number" {
  let val = parse("{hex: 0x10}")
  match val {
    Object(obj) => assert_true(obj.get("hex") == Some(Json5Value::Number(16.0)))
    _ => fail("expected object")
  }
}

///|
test "json5 value to_json" {
  let val = parse("{foo: [1, true, 'x'], bar: null}")
  let json = val.to_json()
  @json.json_inspect(json, content={ "foo": [1, true, "x"], "bar": null })
}

///|
test "json5 value from_json" {
  let json : Json = { "foo": [1, false, { "k": "v" }], "bar": null }
  let val : Json5Value = @json.from_json(json)
  match val {
    Object(obj) => {
      assert_true(obj.get("bar") == Some(Json5Value::Null))
      match obj.get("foo") {
        Some(Array(arr)) => {
          assert_eq(arr.length(), 3)
          assert_eq(arr[0], Json5Value::Number(1.0))
          assert_eq(arr[1], Json5Value::False)
          assert_eq(
            arr[2],
            Json5Value::Object({ "k": Json5Value::String("v") }),
          )
        }
        _ => fail("expected foo array")
      }
    }
    _ => fail("expected object")
  }
}

///|
test "json5 parse_json helper" {
  let json = parse_json("{foo: 1, bar: [true, 'x',],}")
  @json.json_inspect(json, content={ "foo": 1, "bar": [true, "x"] })
}

///|
test "json5 stringify_json helper" {
  let text = stringify_json({ "foo": 1, "bar": [true, "x"] })
  // valid identifiers are written unquoted in JSON5
  assert_true(text.contains("foo:1"))
  assert_true(text.contains("bar:[true,\"x\"]"))
}

///|
test "json5 parse empty object" {
  let val = parse("{}")
  match val {
    Object(obj) => assert_eq(obj.length(), 0)
    _ => fail("expected object")
  }
}

///|
test "json5 parse empty array" {
  let val = parse("[]")
  match val {
    Array(arr) => assert_eq(arr.length(), 0)
    _ => fail("expected array")
  }
}

///|
test "json5 parse false and null" {
  let val = parse("{ok: false, x: null}")
  match val {
    Object(obj) => {
      assert_true(obj.get("ok") == Some(Json5Value::False))
      assert_true(obj.get("x") == Some(Json5Value::Null))
    }
    _ => fail("expected object")
  }
}

///|
test "json5 parse fails on invalid character" {
  let res = try? parse("@")
  assert_true(res is Err(_))
}

///|
test "json5 parse fails on unclosed string" {
  let res = try? parse("{a: 'abc}")
  assert_true(res is Err(_))
}

///|
test "json5 parse fails on newline in string" {
  let res = try? parse("{a: 'ab\ncd'}")
  assert_true(res is Err(_))
}

///|
test "json5 parse fails on unsupported unicode escape" {
  let res = try? parse("{a: '\\u0041'}")
  assert_true(res is Err(_))
}

///|
test "json5 parse fails on missing colon" {
  let res = try? parse("{a 1}")
  assert_true(res is Err(_))
}

///|
test "json5 parse fails on invalid array separator" {
  let res = try? parse("[1;2]")
  assert_true(res is Err(_))
}

///|
test "json5 parse fails on trailing tokens" {
  let res = try? parse("{}x")
  assert_true(res is Err(_))
}

///|
test "json5 stringify special values" {
  assert_eq(stringify(Json5Value::Null), "null")
  assert_eq(stringify(Json5Value::False), "false")
  assert_eq(stringify(Json5Value::Number(1.0 / 0.0)), "Infinity")
  assert_eq(stringify(Json5Value::Number(-1.0 / 0.0)), "-Infinity")
  assert_eq(stringify(Json5Value::Number(0.0 / 0.0)), "NaN")
}

///|
test "json5 stringify escapes backslash" {
  let text = stringify(Json5Value::String("a\\b"))
  assert_eq(text, "\"a\\\\b\"")
}

///|
test "json5 to_json false branch" {
  let json = Json5Value::False.to_json()
  @json.json_inspect(json, content=false)
}

///|
test "json5 slash at eof is invalid" {
  let res = try? parse("/")
  assert_true(res is Err(_))
}

///|
test "json5 lowercase hex parsing" {
  let val = parse("{hex: 0x1a}")
  match val {
    Object(obj) => assert_true(obj.get("hex") == Some(Json5Value::Number(26.0)))
    _ => fail("expected object")
  }
}

///|
test "json5 invalid short hex" {
  let res = try? parse("{x: 0x}")
  assert_true(res is Err(_))
}

// ---- stringify_pretty tests ------------------------------------------------

///|
test "json5 stringify_pretty default indent" {
  let value = parse("{foo: 1, bar: [true, \"x\"]}")
  let text = stringify_pretty(value)
  // default indent_size is 2
  assert_true(text.contains("foo: 1"))
  assert_true(text.contains("  bar: [\n"))
  assert_true(text.contains("    true"))
}

///|
test "json5 stringify_pretty explicit indent" {
  let value = parse("{a: {b: 1}}")
  let text = stringify_pretty(value, indent_size=4)
  // outer key: 4 spaces, nested key: 8 spaces
  assert_true(text.contains("    a: {\n"))
  assert_true(text.contains("        b: 1"))
}

///|
test "json5 stringify_pretty indentation structure" {
  let value = parse("{a: {b: 1}}")
  let text = stringify_pretty(value)
  // outer: 2-space indent, inner: 4-space indent
  assert_true(text.contains("  a: {\n"))
  assert_true(text.contains("    b: 1\n"))
}

///|
test "json5 stringify_pretty unquoted and quoted keys" {
  // identifier keys: unquoted; non-identifier keys: quoted
  let value = parse("{foo: 1, \"foo-bar\": 2, _baz: 3}")
  let text = stringify_pretty(value)
  assert_true(text.contains("foo: 1"))
  assert_true(text.contains("\"foo-bar\": 2"))
  assert_true(text.contains("_baz: 3"))
}

///|
test "json5 stringify_pretty empty containers" {
  assert_true(stringify_pretty(Array([])) == "[]\n")
  assert_true(stringify_pretty(Object(Map::new())) == "{}\n")
}

///|
test "json5 stringify_pretty special numbers" {
  assert_true(stringify_pretty(Number(1.0 / 0.0)).contains("Infinity"))
  assert_true(stringify_pretty(Number(-1.0 / 0.0)).contains("-Infinity"))
  assert_true(stringify_pretty(Number(0.0 / 0.0)).contains("NaN"))
}

///|
test "json5 stringify_json_pretty default indent" {
  let text = stringify_json_pretty({ "name": "moonbit", "version": 1 })
  assert_true(text.contains("name: \"moonbit\""))
  assert_true(text.contains("version: 1"))
}

///|
test "json5 stringify_json_pretty custom indent" {
  let text = stringify_json_pretty({ "x": 1 }, indent_size=4)
  assert_true(text.contains("    x: 1"))
}

///|
test "json5 stringify_json no raise" {
  // stringify_json is now total (no longer raises)
  let text = stringify_json({ "key": "value", "ok": true })
  assert_true(text.contains("key:\"value\""))
  assert_true(text.contains("ok:true"))
}

// ---- is_json5_identifier tests (whitebox) -----------------------------------

///|
test "json5 is_json5_identifier valid" {
  assert_true(is_json5_identifier("foo"))
  assert_true(is_json5_identifier("_bar"))
  assert_true(is_json5_identifier("$var"))
  assert_true(is_json5_identifier("foo123"))
  assert_true(is_json5_identifier("camelCase"))
  assert_true(is_json5_identifier("_"))
  assert_true(is_json5_identifier("$"))
}

///|
test "json5 is_json5_identifier invalid" {
  assert_true(!is_json5_identifier(""))
  assert_true(!is_json5_identifier("123start"))
  assert_true(!is_json5_identifier("foo-bar"))
  assert_true(!is_json5_identifier("foo bar"))
  assert_true(!is_json5_identifier("foo.bar"))
}

///|
test "json5 stringify round trip" {
  let original = parse("{foo: [1, 2, 3], bar: \"hello\"}")
  let text = stringify(original)
  let reparsed = parse(text)
  assert_true(original == reparsed)
}

///|
test "json5 stringify_pretty round trip" {
  let original = parse("{foo: [1, 2, 3], bar: \"hello\"}")
  let text = stringify_pretty(original)
  let reparsed = parse(text)
  assert_true(original == reparsed)
}
