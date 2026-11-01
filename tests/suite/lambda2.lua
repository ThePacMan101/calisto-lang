-- Church numerals, pipelines and other function-heavy code
local zero = function(f) return function(x) return x end end
local function succ(n)
   return function(f) return function(x) return f(n(f)(x)) end end
end
local function plus(m, n)
   return function(f) return function(x) return m(f)(n(f)(x)) end end
end
local function mult(m, n)
   return function(f) return m(n(f)) end
end
local function to_int(n)
   return n(function(k) return k + 1 end)(0)
end

local one = succ(zero)
local two = succ(one)
local three = plus(one, two)
print(to_int(zero), to_int(one), to_int(two), to_int(three))
print(to_int(mult(three, three)), to_int(plus(mult(two, three), one)))

-- Pipelines built from a list of functions
local function pipe(fns)
   return function(x)
      for i = 1, #fns do
         x = fns[i](x)
      end
      return x
   end
end
local process = pipe({
   function(s) return s:lower() end,
   function(s) return s:rep(2, "-") end,
   function(s) return "<" .. s .. ">" end,
})
print(process("LAMBDA"))

local numeric = pipe({
   function(n) return n + 3 end,
   function(n) return n * n end,
   function(n) return n // 2 end,
})
print(numeric(1), numeric(5), numeric(-3))

-- Partial application and flipping arguments
local function partial(f, a)
   return function(b) return f(a, b) end
end
local function flip(f)
   return function(a, b) return f(b, a) end
end
local sub = function(a, b) return a - b end
local pow = function(a, b) return a ^ b end
print(partial(sub, 10)(3), flip(sub)(10, 3), partial(flip(pow), 2)(5))

-- Fixed-point style recursion without naming the function
local function Y(f)
   local function g(x)
      return f(function(v) return g(x)(v) end)
   end
   return g(g)
end
local fact = Y(function(self)
   return function(n)
      if n == 0 then return 1 end
      return n * self(n - 1)
   end
end)
print(fact(5), fact(10))

-- Sorting with comparator functions
local people = {
   {name = "ana", age = 31}, {name = "bruno", age = 25},
   {name = "carla", age = 40}, {name = "davi", age = 19},
}
local function by(field)
   return function(a, b) return a[field] < b[field] end
end
table.sort(people, by("age"))
local names = {}
for i = 1, #people do names[i] = people[i].name end
print(table.concat(names, " "))
table.sort(people, flip(by("name")))
for i = 1, #people do names[i] = people[i].name end
print(table.concat(names, " "))
