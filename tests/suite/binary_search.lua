-- Iterative and recursive binary search over a sorted array
local function binary_search(t, target)
   local lo = 1
   local hi = #t
   while lo <= hi do
      local mid = (lo + hi) // 2
      if t[mid] == target then
         return mid
      elseif t[mid] < target then
         lo = mid + 1
      else
         hi = mid - 1
      end
   end
   return nil
end

local function bsearch_rec(t, target, lo, hi)
   if lo > hi then
      return nil
   end
   local mid = (lo + hi) // 2
   if t[mid] == target then
      return mid
   elseif t[mid] < target then
      return bsearch_rec(t, target, mid + 1, hi)
   end
   return bsearch_rec(t, target, lo, mid - 1)
end

-- Lower bound: first index with t[i] >= target
local function lower_bound(t, target)
   local lo = 1
   local hi = #t + 1
   while lo < hi do
      local mid = (lo + hi) // 2
      if t[mid] < target then
         lo = mid + 1
      else
         hi = mid
      end
   end
   return lo
end

local arr = {}
for i = 1, 50 do
   arr[i] = i * 3
end

local queries = {3, 4, 30, 75, 150, 151, 0, 99}
for i = 1, #queries do
   local q = queries[i]
   print(q, binary_search(arr, q), bsearch_rec(arr, q, 1, #arr), lower_bound(arr, q))
end

-- Integer square root by binary search
local function isqrt(n)
   local lo = 0
   local hi = n
   while lo < hi do
      local mid = (lo + hi + 1) // 2
      if mid * mid <= n then
         lo = mid
      else
         hi = mid - 1
      end
   end
   return lo
end
print(isqrt(0), isqrt(1), isqrt(15), isqrt(16), isqrt(1000000), isqrt(999999))
