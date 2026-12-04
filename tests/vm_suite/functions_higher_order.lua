-- Functions passed as arguments and returned as values (no captured variables)

function double(x) return x * 2 end
function square(x) return x * x end
function is_even(x) return x % 2 == 0 end
function add(a, b) return a + b end
function max(a, b) if a > b then return a end return b end

function apply(f, x)
  return f(x)
end
if apply(double, 5) ~= 10 then local _ = nil + 1 end
if apply(square, 5) ~= 25 then local _ = nil + 1 end

function apply_n(f, x, n)
  for i = 1, n do
    x = f(x)
  end
  return x
end
if apply_n(double, 1, 10) ~= 1024 then local _ = nil + 1 end
if apply_n(square, 2, 3) ~= 256 then local _ = nil + 1 end

function map(f, t)
  local out = {}
  for i = 1, #t do
    out[i] = f(t[i])
  end
  return out
end

function filter(pred, t)
  local out = {}
  for i = 1, #t do
    if pred(t[i]) then
      out[#out + 1] = t[i]
    end
  end
  return out
end

function reduce(f, t, acc)
  for i = 1, #t do
    acc = f(acc, t[i])
  end
  return acc
end

local nums = {1, 2, 3, 4, 5, 6}
local doubled = map(double, nums)
if #doubled ~= 6 or doubled[6] ~= 12 then local _ = nil + 1 end
local evens = filter(is_even, nums)
if #evens ~= 3 or evens[1] ~= 2 or evens[3] ~= 6 then local _ = nil + 1 end
if reduce(add, nums, 0) ~= 21 then local _ = nil + 1 end
if reduce(max, {3, 9, 2, 7}, 0) ~= 9 then local _ = nil + 1 end
if reduce(add, map(square, filter(is_even, nums)), 0) ~= 56 then local _ = nil + 1 end

-- Anonymous functions as arguments
if apply(function(x) return x + 100 end, 1) ~= 101 then local _ = nil + 1 end
if reduce(function(a, b) return a * b end, {1, 2, 3, 4}, 1) ~= 24 then local _ = nil + 1 end

-- Functions that return functions
function pick(name)
  if name == "double" then
    return double
  end
  return square
end
if pick("double")(7) ~= 14 then local _ = nil + 1 end
if pick("square")(7) ~= 49 then local _ = nil + 1 end
if pick("double") ~= double then local _ = nil + 1 end

function make_adder_fn()
  return function(a, b) return a + b end
end
if make_adder_fn()(2, 3) ~= 5 then local _ = nil + 1 end

-- Sorting with a comparator
function insertion_sort(t, less)
  for i = 2, #t do
    local key = t[i]
    local j = i - 1
    while j >= 1 and less(key, t[j]) do
      t[j + 1] = t[j]
      j = j - 1
    end
    t[j + 1] = key
  end
  return t
end
function ascending(a, b) return a < b end
function descending(a, b) return a > b end

local a = insertion_sort({5, 2, 9, 1, 7}, ascending)
if a[1] ~= 1 or a[2] ~= 2 or a[3] ~= 5 or a[4] ~= 7 or a[5] ~= 9 then local _ = nil + 1 end
local d = insertion_sort({5, 2, 9, 1, 7}, descending)
if d[1] ~= 9 or d[5] ~= 1 then local _ = nil + 1 end
local s = insertion_sort({"pear", "apple", "fig"}, ascending)
if s[1] ~= "apple" or s[3] ~= "pear" then local _ = nil + 1 end
