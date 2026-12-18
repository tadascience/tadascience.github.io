-- The header of articles, drawn by assets/title-block.html.
--
-- An article that opens with an image shows it first, above its title:
-- the image, and the photo credit that follows it, if any, leave the body
-- for the lead-image variable.
--
-- Authors show with their avatar, from the avatars of posts/_metadata.yml,
-- in the article-authors variable.
--
-- At the end, cards of the three articles published before this one, read
-- from the front matter of the other articles when the site renders.

local function image_of(block)
  if block == nil then return nil end
  if block.t == "Figure" then
    local images = {}
    block:walk({ Image = function(image) table.insert(images, image) end })
    if #images == 1 then return images[1] end
    return nil
  end
  if (block.t == "Para" or block.t == "Plain") and #block.content == 1
      and block.content[1].t == "Image" then
    return block.content[1]
  end
  return nil
end

local function escape(text)
  return (text:gsub("&", "&amp;"):gsub('"', "&quot;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

local function authors(meta)
  local avatars = {}
  for name, path in pairs(meta.avatars or {}) do
    avatars[name] = pandoc.utils.stringify(path)
  end

  local list = meta.author or {}
  -- One author, as a name or with fields, is a list of one.
  if pandoc.utils.type(list) ~= "List" then list = { list } end

  local result = {}
  for _, author in ipairs(list) do
    local name = pandoc.utils.stringify(author.name or author)
    local entry = { name = pandoc.MetaString(name) }
    if avatars[name] then entry.avatar = pandoc.MetaString(avatars[name]) end
    table.insert(result, pandoc.MetaMap(entry))
  end
  return pandoc.MetaList(result)
end

local function lead_image(doc)
  local image = image_of(doc.blocks[1])
  if image == nil then return end

  local alt = image.attributes["fig-alt"] or pandoc.utils.stringify(image.caption)
  local style = ""
  if image.attributes["width"] then
    style = ' style="width: ' .. escape(image.attributes["width"]) .. 'px"'
  end
  local html = '<img src="' .. escape(image.src) .. '" alt="' .. escape(alt) .. '"' .. style .. ">"

  local taken = 1
  local credit = doc.blocks[2]
  if credit and credit.t == "Div" and credit.classes:includes("photo-credit") then
    html = html .. "\n" .. pandoc.write(pandoc.Pandoc({ credit }), "html")
    taken = 2
  end

  for _ = 1, taken do doc.blocks:remove(1) end
  doc.meta["lead-image"] = pandoc.MetaBlocks({ pandoc.RawBlock("html", html) })
end

local months = { "Jan", "Feb", "Mar", "Apr", "May", "Jun",
                 "Jul", "Aug", "Sep", "Oct", "Nov", "Dec" }

local function front_matter(path)
  local file = io.open(path, "r")
  if not file then return nil end
  local text = file:read("a")
  file:close()
  local yaml = text:match("^%-%-%-\n(.-\n)%-%-%-")
  if not yaml then return nil end
  return pandoc.read("---\n" .. yaml .. "---\n", "markdown").meta
end

local function previously(doc)
  local input = quarto.doc.input_file
  local here = pandoc.path.directory(input)
  local posts = pandoc.path.directory(here)
  -- The date as written in the article: Quarto has already formatted the
  -- one in doc.meta, as "Dec 17, 2026", which does not sort.
  local own = front_matter(input)
  local date = own and own.date and pandoc.utils.stringify(own.date) or ""
  if not date:match("^%d%d%d%d%-%d%d%-%d%d") then return end

  local articles = {}
  for _, name in ipairs(pandoc.system.list_directory(posts)) do
    local dir = pandoc.path.join({ posts, name })
    local meta = dir ~= here and front_matter(pandoc.path.join({ dir, "index.qmd" }))
    if meta and meta.date and not meta.draft then
      local when = pandoc.utils.stringify(meta.date)
      -- Before this article; on the same day, before it by folder name.
      if when < date or (when == date and name < pandoc.path.filename(here)) then
        table.insert(articles, { name = name, date = when, meta = meta })
      end
    end
  end
  if #articles == 0 then return end
  table.sort(articles, function(a, b)
    if a.date ~= b.date then return a.date > b.date end
    return a.name > b.name
  end)

  local escape = function(text)
    return (text:gsub("&", "&amp;"):gsub('"', "&quot;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
  end
  local cards = {}
  for i = 1, math.min(3, #articles) do
    local article = articles[i]
    local meta = article.meta
    local href = "../" .. article.name .. "/"
    local image = ""
    if meta.image then
      local src = pandoc.utils.stringify(meta.image)
      if not src:match("^https?://") and not src:match("^/") then
        src = href .. src
      end
      local alt = meta["image-alt"] and pandoc.utils.stringify(meta["image-alt"]) or ""
      image = '<img src="' .. escape(src) .. '" alt="' .. escape(alt) .. '" loading="lazy">'
    end
    local y, m, d = article.date:match("^(%d+)-(%d+)-(%d+)")
    local shown = y and (months[tonumber(m)] .. " " .. tonumber(d) .. ", " .. y) or article.date
    local description = meta.description and pandoc.utils.stringify(meta.description) or ""
    table.insert(cards, table.concat({
      '<div class="g-col-12 g-col-md-4">',
      '<a class="tada-card" href="' .. escape(href) .. '">',
      image,
      '<div class="tada-card-body">',
      '<div class="tada-card-date">' .. escape(shown) .. '</div>',
      '<div class="tada-card-title">' .. escape(pandoc.utils.stringify(meta.title or "")) .. '</div>',
      '<p>' .. escape(description) .. '</p>',
      '</div></a></div>'
    }, "\n"))
  end

  -- Raw HTML, so that the heading stays out of the table of contents.
  doc.blocks:insert(pandoc.RawBlock("html", table.concat({
    '<section class="tada-previously">',
    '<h2>Previously</h2>',
    '<div class="grid">',
    table.concat(cards, "\n"),
    '</div>',
    '</section>'
  }, "\n")))
end

function Pandoc(doc)
  lead_image(doc)
  doc.meta["article-authors"] = authors(doc.meta)
  previously(doc)
  return doc
end
