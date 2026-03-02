///|
test "json5 basic parsing" {
  let val = parse("{\"foo\": \"bar\", \"baz\": 123.0}")
  match val {
    Object(obj) => {
      assert_eq(obj.get("foo"), Some(Json5Value::String("bar")))
      assert_eq(obj.get("baz"), Some(Json5Value::Number(123.0)))
    }
    _ => fail("expected object")
  }
}

///|
test "json5 advanced parsing" {
  let val = parse("{\"foo\": 'bar', \"inf\": Infinity, \"nan\": NaN}")
  match val {
    Object(obj) => {
      assert_eq(obj.get("foo"), Some(Json5Value::String("bar")))
      assert_eq(obj.get("inf"), Some(Json5Value::Number(1.0 / 0.0)))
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
  assert_true(s.contains("\"foo\":\"bar\""))
  assert_true(s.contains("\"baz\":123"))
}

///|
test "json5 unquoted keys and trailing comma object" {
  let val = parse("{foo: 1, bar: 'x',}")
  match val {
    Object(obj) => {
      assert_eq(obj.get("foo"), Some(Json5Value::Number(1.0)))
      assert_eq(obj.get("bar"), Some(Json5Value::String("x")))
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
      assert_eq(obj.get("foo"), Some(Json5Value::Number(1.0)))
      assert_eq(obj.get("bar"), Some(Json5Value::Number(2.0)))
    }
    _ => fail("expected object")
  }
}

///|
test "json5 hex number" {
  let val = parse("{hex: 0x10}")
  match val {
    Object(obj) => assert_eq(obj.get("hex"), Some(Json5Value::Number(16.0)))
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
      assert_eq(obj.get("bar"), Some(Json5Value::Null))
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
  assert_true(text.contains("\"foo\":1"))
  assert_true(text.contains("\"bar\":[true,\"x\"]"))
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
      assert_eq(obj.get("ok"), Some(Json5Value::False))
      assert_eq(obj.get("x"), Some(Json5Value::Null))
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
    Object(obj) => assert_eq(obj.get("hex"), Some(Json5Value::Number(26.0)))
    _ => fail("expected object")
  }
}

///|
test "json5 invalid short hex" {
  let res = try? parse("{x: 0x}")
  assert_true(res is Err(_))
}
