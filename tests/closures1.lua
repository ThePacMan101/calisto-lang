local x = 10
local y = 11
local z = 12
local function foo(a,b)
   print(y)
   print(z)
   print(x)
   return a+b+x+y+z
end

print(foo(13,14))
