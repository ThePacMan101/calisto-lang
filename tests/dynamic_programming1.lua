-- Dynamic programming: LCS, edit distance, knapsack and coin change
local function max(a, b)
   if a > b then return a end
   return b
end

local function min3(a, b, c)
   return math.min(a, math.min(b, c))
end

local function table2d(n, m, v)
   local t = {}
   for i = 0, n do
      t[i] = {}
      for j = 0, m do
         t[i][j] = v
      end
   end
   return t
end

local function lcs(a, b)
   local dp = table2d(#a, #b, 0)
   for i = 1, #a do
      for j = 1, #b do
         if a:sub(i, i) == b:sub(j, j) then
            dp[i][j] = dp[i - 1][j - 1] + 1
         else
            dp[i][j] = max(dp[i - 1][j], dp[i][j - 1])
         end
      end
   end
   -- Rebuild the subsequence itself
   local out = ""
   local i = #a
   local j = #b
   while i > 0 and j > 0 do
      if a:sub(i, i) == b:sub(j, j) then
         out = a:sub(i, i) .. out
         i = i - 1
         j = j - 1
      elseif dp[i - 1][j] >= dp[i][j - 1] then
         i = i - 1
      else
         j = j - 1
      end
   end
   return out
end

local function edit_distance(a, b)
   local dp = table2d(#a, #b, 0)
   for i = 0, #a do dp[i][0] = i end
   for j = 0, #b do dp[0][j] = j end
   for i = 1, #a do
      for j = 1, #b do
         local cost = 1
         if a:sub(i, i) == b:sub(j, j) then cost = 0 end
         dp[i][j] = min3(dp[i - 1][j] + 1, dp[i][j - 1] + 1, dp[i - 1][j - 1] + cost)
      end
   end
   return dp[#a][#b]
end

local function knapsack(weights, values, capacity)
   local best = {}
   for c = 0, capacity do best[c] = 0 end
   for i = 1, #weights do
      for c = capacity, weights[i], -1 do
         best[c] = max(best[c], best[c - weights[i]] + values[i])
      end
   end
   return best[capacity]
end

local function coin_change_ways(coins, amount)
   local ways = {[0] = 1}
   for a = 1, amount do ways[a] = 0 end
   for i = 1, #coins do
      for a = coins[i], amount do
         ways[a] = ways[a] + ways[a - coins[i]]
      end
   end
   return ways[amount]
end

print(lcs("ABCBDAB", "BDCABA"), lcs("compiler", "complier"), lcs("abc", "xyz") == "")
print(edit_distance("kitten", "sitting"), edit_distance("", "abc"),
   edit_distance("flaw", "lawn"), edit_distance("calisto", "calisto"))
print(knapsack({1, 3, 4, 5}, {1, 4, 5, 7}, 7), knapsack({10, 20, 30}, {60, 100, 120}, 50))
print(coin_change_ways({1, 2, 5}, 5), coin_change_ways({2, 5, 3, 6}, 10),
   coin_change_ways({1, 5, 10, 25, 50}, 100))
