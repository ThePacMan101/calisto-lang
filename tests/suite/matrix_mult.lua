-- Matrix creation, multiplication, transposition and powers
local function new_matrix(rows, cols, f)
   local m = {}
   for i = 1, rows do
      m[i] = {}
      for j = 1, cols do
         m[i][j] = f(i, j)
      end
   end
   return m
end

local function multiply(a, b)
   local rows = #a
   local cols = #b[1]
   local inner = #b
   return new_matrix(rows, cols, function(i, j)
      local sum = 0
      for k = 1, inner do
         sum = sum + a[i][k] * b[k][j]
      end
      return sum
   end)
end

local function transpose(m)
   return new_matrix(#m[1], #m, function(i, j) return m[j][i] end)
end

local function identity(n)
   return new_matrix(n, n, function(i, j)
      if i == j then
         return 1
      end
      return 0
   end)
end

local function mat_pow(m, e)
   local result = identity(#m)
   local base = m
   while e > 0 do
      if e % 2 == 1 then
         result = multiply(result, base)
      end
      base = multiply(base, base)
      e = e // 2
   end
   return result
end

local function show(name, m)
   print(name .. ":")
   for i = 1, #m do
      local row = {}
      for j = 1, #m[i] do
         row[j] = string.format("%6s", tostring(m[i][j]))
      end
      print(table.concat(row))
   end
end

local a = new_matrix(2, 3, function(i, j) return i + j end)
local b = new_matrix(3, 2, function(i, j) return i * j end)
show("A", a)
show("B", b)
show("A x B", multiply(a, b))
show("B x A", multiply(b, a))
show("transpose(A)", transpose(a))

-- Fibonacci numbers through matrix exponentiation
local fib_m = {{1, 1}, {1, 0}}
local fibs = {}
for n = 1, 15 do
   fibs[n] = mat_pow(fib_m, n)[1][2]
end
print(table.concat(fibs, " "))
print("fib(90) =", mat_pow(fib_m, 90)[1][2])

-- Float matrices: rotation by 90 degrees four times is the identity
local rot = {{0.0, -1.0}, {1.0, 0.0}}
show("rot^4", mat_pow(rot, 4))
