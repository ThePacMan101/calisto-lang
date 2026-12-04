-- Returns the middle index between low and high.
function midpoint(low, high)
  return low + (high - low) // 2
end

-- Recursively searches for target in the sorted range arr[low..high].
-- Returns the index of target, or nil if it is not present.
function search_range(arr, target, low, high)
  if low > high then
    return nil
  end
  local mid = midpoint(low, high)
  local value = arr[mid]
  if value == target then
    return mid
  elseif value < target then
    return search_range(arr, target, mid + 1, high)
  else
    return search_range(arr, target, low, mid - 1)
  end
end

-- Entry point: searches the whole sorted array.
function binary_search(arr, target)
  return search_range(arr, target, 1, #arr)
end

-- Prints the result of a search in a readable form.
function print_result(target, index)
  if index then
    print("found " .. target .. " at index " .. index)
  else
    print(target .. " not found")
  end
end

-- Example usage
local numbers = { 3, 9, 10, 27, 38, 43, 82 }
print_result(27, binary_search(numbers, 27)) -- found 27 at index 4
print_result(5, binary_search(numbers, 5))   -- 5 not found
