# Blood is not Rust or TypeScript

ORC BLOOD pins **Blood 0.0.26**. Statements go one per line (`;` is optional, or separates statements on one line), comments are `//` and `///` only (no `/* */`), and there are no imports. Every `blood ok` block below passes `blood check` and every `blood fail <reason>` block fails with that diagnostic.

## Ask the compiler first

Inside a game folder, `blood` is not on `PATH`; read docs and signatures through `orc blood` (`map` and `show` from anywhere in the game's folder):

```sh
orc blood guide list                  # all topics (std, language, ownership, effects, traps, testing, ffi, packages, perf)
orc blood guide std                   # compact stdlib signatures
orc blood map --sig 'kit.*'           # list signatures in a package or module (e.g. 'std.text.*')
orc blood show --docs std.Vec.retain  # docs, signature, or callers (--sig, --callers)
```

## Write this, not that

### 1. No `use` or `import`; dotted paths (`.`), never `::`

For example, `Vec`, `Option`, `Result`, `Map`, `Set`, `Ordering`, `NotFound`, `Malformed`, `Eq`, `Ord`, `Show`, `Hash`, `Box`, and `u64.MAX` resolve bare. Name everything else by full dotted path.

Write:
```blood ok
namespace s01
pub fn room_left(m: Map<str, u64>) -> u64 {
    std.u64.MAX - m.len()
}
```
Not:
```blood fail Blood has no use
namespace s01_bad
use std::collections::HashMap
pub fn room_left() -> u64 { u64::MAX }
```

### 2. `let` is mutable by default — never write `let mut`

Write:
```blood ok
pub fn tick() -> u64 {
    let n: u64 = 0
    n += 1
    n
}
```
Not:
```blood fail old_syntax
pub fn tick() -> u64 {
    let mut n: u64 = 0
    n += 1
    n
}
```

### 3. `mut` is required at call sites; values passed to `push` / `insert` are moved

Parameters borrow by default. Dot calls supply receiver `mut` automatically, but non-receiver `mut` arguments still need `mut` (`g.draw(mut p)`). `move` is optional at call sites — the value is gone either way, so compute a new value before moving a key into `Map.insert` (or `.clone()`).

Write:
```blood ok
priv fn bump(mut n: u64) { n += 1 }
pub fn step(mut hits: Map<str, u64>, lane: str) -> u64 {
    let n: u64 = 0
    bump(mut n)
    let next = (hits.get(lane) ?? 0) + n
    hits.insert(lane.clone(), next)
    hits.get(lane) ?? 0
}
```
Not (missing `mut`):
```blood fail convention_mismatch
priv fn bump(mut n: u64) { n += 1 }
pub fn step() -> u64 {
    let n: u64 = 0
    bump(n)
    n
}
```
Not (use after `insert` moves the key):
```blood fail use_after_move
pub fn record(mut hits: Map<str, u64>, move lane: str) {
    hits.insert(lane, (hits.get(lane) ?? 0) + 1)
}
```

### 4. Methods are `Type.name(x: Type, ...)`; traits use `impl Trait for Type`; `self` is reserved

There is no inherent `impl Type { fn ...(&self) }` block. Free methods take the type first (`Type.method`). Trait implementations use `impl Trait for Type` with `Self`.

Write:
```blood ok
pub trait Mover { fn advance(mut m: Self, dx: f32) }
@derive(Copy)
pub struct Pos { x: f32, y: f32 }
pub fn Pos.shift(mut p: Pos, dx: f32) { p.x += dx }
impl Mover for Pos {
    fn advance(mut m: Self, dx: f32) { m.shift(dx) }
}
```
Not:
```blood fail self is a keyword
@derive(Copy)
pub struct Pos { x: f32, y: f32 }
pub fn Pos.shift(mut self: Pos, dx: f32) { self.x += dx }
```

### 5. Explicit types on `const`, no `as`, no `usize`, and no mixed number widths

Every `const` requires `: Type`. Convert with `.to_u64()`, `.to_i32()`, `.to_f32()`. Integer widths do not mix in arithmetic (`u32 + u64` fails); indexing requires unsigned integers (`i32` fails, `u32`/`u64` work). Integer `.to_*()` wraps silently; float `.to_*()` saturates (`NaN` -> `0`). Checked integer arithmetic traps on overflow, `/ 0`, and shift >= width; `@overflow(wrap)` wraps `+ - *`, unary `-`, and masks shifts, while `/ 0` and signed `MIN / -1` still trap (a trap ends the game). Floats never trap: they yield infinity or `NaN`.

Write:
```blood ok
pub const STEP: f32 = 1.0 / 60.0
pub fn scale(n: i32, a: u32, b: u64, xs: Vec<u64>) -> f32 {
    let idx: u32 = 0
    std.num.max(n, 0).to_u64().to_f32() + (a.to_u64() + b + xs[idx]).to_f32() * STEP
}
```
Not (missing type on `const`):
```blood fail expected :, found =
pub const STEP = 1.0 / 60.0
```
Not (`as` cast):
```blood fail Blood has no as
pub fn scale(n: i32) -> f32 { n as f32 }
```
Not (mixed integer widths):
```blood fail type_mismatch
pub fn mix(a: u32, b: u64) -> u64 { a + b }
```
Not (a list of plain numbers that is indexed at once; write the type on its first number, `[1u32, 2, 3][i]`):
```blood fail has no type
pub fn pick(i: u64) -> u32 { [1, 2, 3][i] }
```

### 6. Enum values need `.Variant` or `Enum.Variant` — never bare `Some` / `None`

Write:
```blood ok
pub fn maybe(hit: bool) -> Option<u64> {
    if hit { .Some(7) } else { .None }
}
```
Not:
```blood fail unbound_name: Some
pub fn maybe(hit: bool) -> Option<u64> {
    if hit { Some(7) } else { None }
}
```

### 7. Test patterns with `is` or `let ... else` — never `if let`

Write:
```blood ok
pub fn double_or_zero(o: Option<u64>) -> u64 {
    let .Some(v) = o else { return 0 }
    if o is .Some(w) && w > 0 { v * 2 } else { v }
}
```
Not:
```blood fail if let is written with is
pub fn double_or_zero(o: Option<u64>) -> u64 {
    if let Some(v) = o { v * 2 } else { 0 }
}
```

### 8. `@derive(Copy)` copies; `@derive(Eq)` enables `==`; never `@derive(Clone)`

`.clone()` is built in structurally for non-linear types. Your own structs and enums need `@derive(Eq)` for `==` / `!=` (pattern tests like `s is .Done` work without `Eq`).

Write:
```blood ok
@derive(Copy, Eq)
pub enum Phase { Play, Done }
pub struct Bag { items: Vec<u64> }
pub fn finished(p: Phase, b: Bag) -> (bool, Bag) { (p == .Done, b.clone()) }
```
Not (deriving `Clone`):
```blood fail derive_attr
@derive(Copy, Clone)
pub struct Tile { x: i32, y: i32 }
```
Not (`==` without `@derive(Eq)`):
```blood fail no impl of std.Eq
@derive(Copy)
pub enum Phase { Play, Done }
pub fn finished(p: Phase) -> bool { p == .Done }
```

### 9. Strings are `str` (no `String`, no `+`)

Interpolate with `"$name"` or `"${expr}"` (`"$p.x"` interpolates `p` then literal `".x"`). Append in place with `.push(...)`.

Write:
```blood ok
pub fn label(name: str, score: u64) -> str {
    let out: str = "player "
    out.push(name)
    out.push(": ${score + 1}")
    out
}
```
Not:
```blood fail str has no +
pub fn label(name: str) -> str {
    "player " + name
}
```

### 10. `-> Return` comes before `needs { ... }` and `fails { ... }`

Write:
```blood ok
pub struct Bad { code: u64 }
pub fn check_pos(n: i64) -> u64 fails { Bad } {
    if n < 0 { fail Bad { code: 1 } }
    n.to_u64()
}
```
Not:
```blood fail expected braced item body
pub struct Bad { code: u64 }
pub fn check_pos(n: i64) fails { Bad } -> u64 {
    if n < 0 { fail Bad { code: 1 } }
    n.to_u64()
}
```

### 11. No `std.io.println` — and no `std.sys.Stdio` inside game exports

Exported game functions may only need `extern service`, so `std.sys.Stdio` is refused in games. To inspect game state, report values in `numbers` and run `orc play --watch`. Use `dbg(expr)` only inside `blood test` (it prints nothing on Wasm or `--release`, and must be bound with `let _ = dbg(x)` if it is the last line of a test).

Write:
```blood ok
test "inspect in a unit test" {
    let n: u64 = 3
    let _ = dbg(n)
    assert n == 3
}
```
Not:
```blood fail unbound_name: std.io.println
pub fn log_tick(n: u64) {
    std.io.println("tick $n")
}
```

### 12. Errors use `fail`, `?`, `??`, and `try { ... } catch { ... }` — not `throw`

Write:
```blood ok
pub struct NoFuel { short_by: u64 }
priv fn burn(tank: u64, need: u64) -> u64 fails { NoFuel } {
    if tank < need { fail NoFuel { short_by: need - tank } }
    tank - need
}
pub fn try_burn(tank: u64, need: u64) -> u64 {
    let fallback = burn(tank, need) ?? 0
    try { burn(tank, need)? } catch { NoFuel { .. } => fallback }
}
```
Not:
```blood fail throw is fail
pub struct NoFuel { short_by: u64 }
pub fn burn(tank: u64, need: u64) -> u64 fails { NoFuel } {
    if tank < need { throw NoFuel { short_by: need - tank } }
    tank - need
}
```

### 13. Collections: `.len()`, `for x in xs`, `get_view` — no `.iter()`, no `m["k"]`, no `for k in map`

Walk a `Map` with `m.keys_view()`, `m.for_each { k, v => ... }`, or `for (k, v) in m.entries()` (clones). `v.get(i)?` and `m.get(k)?` clone and fail `NotFound`; prefer `v.get_view(i)` / `m.get_view(k)` (`Option<view T>`) or `v[i]` (borrows, traps out of bounds). Edit a `Vec` in place with `for x in mut xs` (do not mutate `xs` itself inside that loop).

Write:
```blood ok
pub fn total(xs: Vec<u64>, m: Map<str, u64>) -> u64 {
    let sum: u64 = 0
    for x in xs { sum += x }
    for k in m.keys_view() { if m.get_view(k) is .Some(v) { sum += v } }
    m.for_each { _, v => { sum += v } }
    sum + xs.len()
}
```
Not:
```blood fail no impl of std.Iter
pub fn total(m: Map<str, u64>) -> u64 {
    let count: u64 = 0
    for k in m { count += 1 }
    count
}
```

### 14. Closures are `{ x => body }` and `A -> B`; stored `fn(A) -> B` cannot capture

Parenthesize both trailing brace closures and struct literals inside `if`, `while`, `for`, and `match` headers: `if (xs.any { x => x > 0 })` and `if p == (Pos { x: 1.0, y: 2.0 })`.

Write:
```blood ok
@derive(Copy, Eq)
pub struct Pos { x: f32, y: f32 }
priv fn apply(x: u64, f: u64 -> u64) -> u64 { f(x) }
pub fn pick(xs: Vec<u64>, bias: u64, p: Pos) -> u64 {
    let inc: fn(u64) -> u64 = { x => x + 1 }
    if p == (Pos { x: 0.0, y: 0.0 }) && (xs.any { x => x > 0 }) {
        apply(xs[0], { x => x + bias + inc(0) })
    } else {
        0
    }
}
```
Not:
```blood fail unsupported closure
pub fn pick(xs: Vec<u64>, bias: u64) -> u64 {
    let add_bias: fn(u64) -> u64 = { x => x + bias }
    if (xs.any { x => x > 0 }) { add_bias(xs[0]) } else { 0 }
}
```

**A small helper for one function, as in a mesh, is a `fn` beside it.** It gets what it needs as arguments. A closure kept in a `let` needs its type there, as `inc` above, and even then it may capture nothing, as `add_bias` shows. Without that type it is refused, whether it captures something or not.

Write:
```blood ok
priv fn at(first: u32, wide: u64, row: u64, col: u64) -> u32 { first + (row * wide + col).to_u32() }
pub fn strip(first: u32, wide: u64) -> Vec<u32> {
    let out: Vec<u32> = []
    for c in 1..wide {
        for n in [at(first, wide, 0, c - 1), at(first, wide, 0, c), at(first, wide, 1, c)] { out.push(n) }
    }
    out
}
```
Not:
```blood fail unsupported closure
pub fn strip(first: u32, wide: u64) -> Vec<u32> {
    let at = { (row: u64, col: u64) -> u32 => first + (row * wide + col).to_u32() }
    [at(0, 0), at(0, 1), at(1, 1)]
}
```
```blood fail unsupported closure
pub fn twice(x: u64) -> u64 {
    let double = { (n: u64) -> u64 => n * 2 }     // captures nothing, but has no `: fn(u64) -> u64`
    double(x)
}
```

### 15. No `dyn` trait objects and no arithmetic operator overloading

Use an `enum`, `<T: Trait>`, or a `service` + `layer` for polymorphism, and named methods (`a.plus(b)` in `kit`) for vector math.

Write:
```blood ok
@derive(Copy)
pub struct Vec2 { x: f32, y: f32 }
pub fn Vec2.add(a: Vec2, b: Vec2) -> Vec2 { Vec2 { x: a.x + b.x, y: a.y + b.y } }
@derive(Copy)
pub enum Body { Ball(f32), Box(Vec2) }
pub fn extent(b: Body) -> f32 {
    match b { .Ball(r) => r, .Box(v) => v.x }
}
```
Not:
```blood fail unsupported_type: dyn Shape
pub trait Shape { fn extent(s: Self) -> f32 }
pub fn read_extent(s: dyn Shape) -> f32 { s.extent() }
```

### 16. Stateful loops use `loop (i: u64 = 0) { ... continue(i + 1) }` — no `recur`

Every `loop` must have a `break` or `return` path, and every branch of a stateful `loop` must end in `continue(...)`, `break`, or `return`.

Write:
```blood ok
pub fn drain_ticks(steps: u64, fuel: u64) -> u64 {
    loop (i: u64 = 0, left: u64 = fuel) {
        if i >= steps || left == 0 { break left }
        continue(i + 1, left - 1)
    }
}
```
Not:
```blood fail recur was removed
pub fn drain_ticks(steps: u64, fuel: u64) -> u64 {
    loop (i: u64 = 0, left: u64 = fuel) {
        if i >= steps || left == 0 { break left }
        recur(i + 1, left - 1)
    }
}
```

### 17. Split long fluent chains (expression nesting depth)

Chaining more than some 500 builder calls in one expression (such as `.model(...)` and `.sound_file(...)` on `kit.about(...)`) hits Blood 0.0.26's expression nesting ceiling (`nesting exceeds maximum resolve depth`). Split the chain every ~200 calls by binding and reassigning a `let` variable (or pass a slice to `.add_models([...])`). Positional `.Model(n)` and `.Own(n)` indices stay the same.

Write:
```blood ok
pub struct Bag { items: Vec<str> }
pub fn Bag.add(move b: Bag, item: str) -> Bag { b.items.push(item.clone()); b }
pub fn build_bag() -> Bag {
    let b = Bag { items: [] }.add("a.glb").add("b.glb")
    b = b.add("c.glb").add("d.glb")
    b
}
```

### 18. A bare name in a pattern's braces is always a new name

`{ FULL }` in a pattern takes whatever is there and calls it `FULL`, also when there is a `const FULL`. With `is` nothing tells you: the test is then always true. To compare with the `const`, write `{ FULL: FULL }`. `.Some(FULL)` and `{ left: FULL }` compare, too.

Write:
```blood ok
const FULL: u32 = 5
pub enum Ammo { Left { FULL: u32 }, Out }
pub fn is_full(a: Ammo) -> bool { a is .Left { FULL: FULL } }
```
Not:
```blood fail unreachable_match_arm
const FULL: u32 = 5
pub enum Ammo { Left { FULL: u32 }, Out }
pub fn is_full(a: Ammo) -> bool {
    match a { .Left { FULL } => true, .Left { .. } => false, .Out => false }
}
```
