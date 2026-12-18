-- Recursive functions (global, so they don't need closures to see themselves)

function fact(n)
  if n <= 1 then
    return 1
  end
  return n * fact(n - 1)
end
if fact(0) ~= 1 then local _ = nil + 1 end
if fact(5) ~= 120 then local _ = nil + 1 end
if fact(10) ~= 3628800 then local _ = nil + 1 end

-- Two recursive calls per level
function fib(n)
  if n < 2 then
    return n
  end
  return fib(n - 1) + fib(n - 2)
end
if fib(1) ~= 1 then local _ = nil + 1 end
if fib(10) ~= 55 then local _ = nil + 1 end
if fib(20) ~= 6765 then local _ = nil + 1 end

function gcd(a, b)
  if b == 0 then
    return a
  end
  return gcd(b, a % b)
end
if gcd(48, 18) ~= 6 then local _ = nil + 1 end
if gcd(17, 5) ~= 1 then local _ = nil + 1 end

-- Fast exponentiation
function power(base, exp)
  if exp == 0 then
    return 1
  end
  local half = power(base, exp // 2)
  if exp % 2 == 0 then
    return half * half
  end
  return half * half * base
end
if power(2, 10) ~= 1024 then local _ = nil + 1 end
if power(3, 5) ~= 243 then local _ = nil + 1 end

-- Mutual recursion
function is_even(n)
  if n == 0 then return true end
  return is_odd(n - 1)
end
function is_odd(n)
  if n == 0 then return false end
  return is_even(n - 1)
end
if not is_even(10) then local _ = nil + 1 end
if is_even(7) then local _ = nil + 1 end
if not is_odd(7) then local _ = nil + 1 end

-- Nested recursive calls as arguments
function ackermann(m, n)
  if m == 0 then
    return n + 1
  elseif n == 0 then
    return ackermann(m - 1, 1)
  end
  return ackermann(m - 1, ackermann(m, n - 1))
end
if ackermann(2, 3) ~= 9 then local _ = nil + 1 end
if ackermann(3, 3) ~= 61 then local _ = nil + 1 end

-- Recursion over a table
function sum_from(t, i)
  if i > #t then
    return 0
  end
  return t[i] + sum_from(t, i + 1)
end
if sum_from({1, 2, 3, 4, 5}, 1) ~= 15 then local _ = nil + 1 end
if sum_from({}, 1) ~= 0 then local _ = nil + 1 end

-- Recursion building a string
function to_binary(n)
  if n < 2 then
    return "" .. n
  end
  return to_binary(n // 2) .. n % 2
end
if to_binary(0) ~= "0" then local _ = nil + 1 end
if to_binary(10) ~= "1010" then local _ = nil + 1 end
if to_binary(255) ~= "11111111" then local _ = nil + 1 end

-- Recursion that mutates a shared table
function hanoi(n, from, to, via, moves)
  if n == 0 then return end
  hanoi(n - 1, from, via, to, moves)
  moves[#moves + 1] = from .. to
  hanoi(n - 1, via, to, from, moves)
end
local moves = {}
hanoi(4, "A", "C", "B", moves)
if #moves ~= 15 then local _ = nil + 1 end
if moves[1] ~= "AB" then local _ = nil + 1 end
if moves[8] ~= "AC" then local _ = nil + 1 end

-- Deep recursion
function count_down(n)
  if n == 0 then
    return 0
  end
  return 1 + count_down(n - 1)
end
if count_down(5000) ~= 5000 then local _ = nil + 1 end
