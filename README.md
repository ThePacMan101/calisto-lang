# Calisto
Calisto is a subset of Lua implemented by myself as a college assignment. The objective is that it compiles itself at some point, ~and I'm getting close to that~ (as of 16/12/2026, it does so 🙂). The code generator is written in Lua, and the VM is written in C. I use my own IR, which uses instructions for a stack based machine.

There is also a testing suite that was made with help of LLMs (the rest of the work is completely handmade).

## To compile and run:
Use either:
```
./vm calistoc < source-code > bytecode
./vm bytecode
```
Or:
```
./vm calistoc < source-code | ./vm
```

