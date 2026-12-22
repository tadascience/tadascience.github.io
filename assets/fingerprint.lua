-- Runs after each render (see _quarto.yml). Pages ask for styles.css?v=...,
-- where v comes from its content: a browser that kept the previous
-- stylesheet does not use it for pages that need the new one.

local function read(path)
  local file = assert(io.open(path, "rb"))
  local text = file:read("a")
  file:close()
  return text
end

local version = pandoc.utils.sha1(read("styles.css")):sub(1, 10)

for path in os.getenv("QUARTO_PROJECT_OUTPUT_FILES"):gmatch("[^\r\n]+") do
  if path:match("%.html$") then
    local html, n = read(path):gsub('(href="[%./]*styles%.css)[^"]*"', "%1?v=" .. version .. '"')
    if n > 0 then
      local file = assert(io.open(path, "wb"))
      file:write(html)
      file:close()
    end
  end
end
