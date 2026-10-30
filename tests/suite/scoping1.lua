-- Local scoping, shadowing, do blocks and globals
x = "global x"
local y = "outer local y"

print(x, y)
do
   local x = "block x"
   local y = "block y"
   print(x, y)
   do
      local x = "inner x"
      print(x, y)
      y = "modified block y"
   end
   print(x, y)
end
print(x, y)

-- Shadowing inside a function and its parameters
local function shadow(x)
   print("param:", x)
   local x = x .. " shadowed"
   print("local:", x)
   if true then
      local x = 123
      print("if-block:", x)
   end
   return x
end
print(shadow("arg"))
print(x)

-- Globals created inside functions
local function make_global()
   created_global = "I was created in a function"
end
print(created_global)
make_global()
print(created_global)

-- Locals referring to the previous binding of the same name
local z = 1
local z = z + 1
local z = z * 10
print(z)

-- Loop variables do not leak
local i = "outside"
for i = 1, 3 do
   local i = i * 100
   io.write(i, " ")
end
print(i)

-- A local declared without a value is nil
local nothing
print(nothing)

-- Upvalue vs global with the same name
counter = 1000
local counter = 0
local function bump()
   counter = counter + 1
   return counter
end
bump()
bump()
print(counter, _G.counter)

-- Nested functions see enclosing locals
local function outer()
   local secret = "outer secret"
   local function middle()
      local function inner()
         return secret .. " seen from inner"
      end
      return inner()
   end
   return middle()
end
print(outer());
