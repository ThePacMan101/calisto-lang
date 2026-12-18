-- Sieve of Eratosthenes, trial division and prime factorization
local function sieve(n)
   local is_prime = {}
   for i = 2, n do
      is_prime[i] = true
   end
   local p = 2
   while p * p <= n do
      if is_prime[p] then
         for m = p * p, n, p do
            is_prime[m] = false
         end
      end
      p = p + 1
   end
   local primes = {}
   for i = 2, n do
      if is_prime[i] then
         primes[#primes + 1] = i
      end
   end
   return primes
end

local function is_prime(n)
   if n < 2 then
      return false
   end
   local d = 2
   while d * d <= n do
      if n % d == 0 then
         return false
      end
      d = d + 1
   end
   return true
end

local function factorize(n)
   local factors = {}
   local d = 2
   while d * d <= n do
      while n % d == 0 do
         factors[#factors + 1] = d
         n = n // d
      end
      d = d + 1
   end
   if n > 1 then
      factors[#factors + 1] = n
   end
   return factors
end

local primes = sieve(100)
print(#primes .. " primes below 100:")
print(table.concat(primes, " "))

local big = sieve(10000)
print("primes below 10000:", #big, "largest:", big[#big])

-- Cross-check the sieve against trial division
local ok = true
local idx = 1
for n = 1, 10000 do
   if is_prime(n) then
      if big[idx] ~= n then
         ok = false
      end
      idx = idx + 1
   end
end
print("sieve agrees with trial division:", ok)

local nums = {12, 97, 360, 1001, 65536, 999983, 600851475143}
for i = 1, #nums do
   print(nums[i] .. " = " .. table.concat(factorize(nums[i]), " * "))
end

-- Twin primes
local twins = {}
for i = 1, #primes - 1 do
   if primes[i + 1] - primes[i] == 2 then
      twins[#twins + 1] = "(" .. primes[i] .. "," .. primes[i + 1] .. ")"
   end
end
print(table.concat(twins, " "))
