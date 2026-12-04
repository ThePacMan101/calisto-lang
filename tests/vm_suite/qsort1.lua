-- Swaps the elements at positions i and j.
function swap(arr, i, j)
  local tmp = arr[i]
  arr[i] = arr[j]
  arr[j] = tmp
end

-- Lomuto partition: uses the last element as the pivot.
-- Moves every element <= pivot to its left and returns
-- the pivot's final index.
function partition(arr, low, high)
  local pivot = arr[high]
  local i = low - 1
  for j = low, high - 1 do
    if arr[j] <= pivot then
      i = i + 1
      swap(arr, i, j)
    end
  end
  swap(arr, i + 1, high)
  return i + 1
end

-- Recursively sorts arr[low..high] in place.
function quicksort_range(arr, low, high)
  if low < high then
    local p = partition(arr, low, high)
    quicksort_range(arr, low, p - 1)
    quicksort_range(arr, p + 1, high)
  end
end

-- Entry point: sorts the whole array in place and returns it.
function quicksort(arr)
  quicksort_range(arr, 1, #arr)
  return arr
end

-- Prints the array as a comma-separated list.
function print_array(arr)
  local out = ""
  for i = 1, #arr do
    if i > 1 then
      out = out .. ", "
    end
    out = out .. arr[i]
  end
  print(out)
end

-- Example usage
local numbers = { 38, 27, 43, 3, 9, 82, 10, 3 }
-- quicksort(numbers)
print_array(numbers) -- 3, 3, 9, 10, 27, 38, 43, 82
