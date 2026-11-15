# VM suite

Programs that only use what the VM already implements: locals, numbers,
strings, table constructors, `#`, arithmetic/bitwise/comparison/logic
operators, `if`, `while`, numeric `for`, `break` and `do` blocks.

No globals, no function calls, no `t[k]` indexing (yet), so nothing can be
printed. Instead every program checks itself and crashes if a check fails:

```lua
if a ~= 7 then local _ = nil + 1 end
```

`nil + 1` is a runtime error in both lua and the VM, so a test passes when
`lua <test>.lua` and `./vm <test>.byte` both exit with status 0.

Checks are written as `if <value> ~= <expected> then` on purpose: wrapping
them in `not (...)` would make every check depend on unary operators.
