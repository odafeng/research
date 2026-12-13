-- {{< pubcount total|first|corresponding >}}
-- Counts the numbered entries in publications.qmd so the totals quoted on the
-- site always match the list. An entry counts as first / corresponding author
-- when its <small>[...]</small> tag contains "First" / "orresponding".

local function count_publications()
  local f = assert(io.open(quarto.project.directory .. "/publications.qmd", "r"))
  local text = f:read("a")
  f:close()

  local counts = { total = 0, first = 0, corresponding = 0 }
  for line in text:gmatch("[^\n]+") do
    if line:match("^%d+%. ") then
      counts.total = counts.total + 1
      local tag = line:match("<small>%[(.-)%]</small>") or ""
      if tag:match("First") then counts.first = counts.first + 1 end
      if tag:match("orresponding") then counts.corresponding = counts.corresponding + 1 end
    end
  end
  return counts
end

return {
  pubcount = function(args)
    local kind = pandoc.utils.stringify(args[1])
    local n = count_publications()[kind]
    if n == nil then
      error("pubcount: unknown kind '" .. kind .. "' (use total, first or corresponding)")
    end
    return pandoc.Str(tostring(n))
  end,
}
