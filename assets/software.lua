-- The software section: the cards of /software/, the header of the page of a
-- project (assets/software/title-block.html) and the articles about it.
--
-- Also used on articles, which end with cards of the software they are about.
-- An article is about a project when it has the project's category.
--
-- Projects are listed in software/_software.yml. Everything is read when the
-- site renders, so adding an article or a project needs no other change.

local str = pandoc.utils.stringify
local path = pandoc.path

local root = path.directory(path.directory(quarto.utils.resolve_path("software.lua")))

local function escape(text)
  return (text:gsub("&", "&amp;"):gsub('"', "&quot;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

local function read(file)
  local handle = io.open(file, "r")
  if not handle then return nil end
  local text = handle:read("a")
  handle:close()
  return text
end

-- Without smart typography, which would change the text of fields.
local function yaml(text)
  return pandoc.read("---\n" .. text .. "\n---\n", "markdown-smart").meta
end

local function front_matter(file)
  local text = read(file)
  local block = text and text:match("^%-%-%-\n(.-\n)%-%-%-")
  return block and yaml(block)
end

local function field(meta, name)
  return meta and meta[name] and str(meta[name]) or nil
end

-- A project, from its entry in _software.yml or the front matter of its page.
-- `up` is the way from the page being rendered to the root of the site.
local function project(entry, up)
  local page = field(entry, "page")
  local meta, name, description, url = entry, field(entry, "name"), field(entry, "description"), field(entry, "url")
  if page then
    local front = front_matter(path.join({ root, "software", page, "index.qmd" }))
    if not front then error("software/" .. page .. "/index.qmd does not exist") end
    meta, name, description = front.software, field(front, "title"), field(front, "description")
    url = up .. "software/" .. page .. "/"
  end
  local result = { name = name, description = description, url = url, page = page }
  for _, key in ipairs({ "language", "status", "logo", "category" }) do
    result[key] = field(meta, key)
  end
  for _, key in ipairs({ "name", "description", "url", "language", "status" }) do
    if not result[key] then error("software/_software.yml: no " .. key .. " for " .. (name or "?")) end
  end
  return result
end

local function groups()
  return yaml(read(path.join({ root, "software", "_software.yml" }))).groups
end

local function logo(item, up)
  if item.logo then
    return '<img class="tada-software-logo" src="' .. up .. "assets/images/software/" ..
      escape(item.logo) .. '" alt="">'
  end
  return '<span class="tada-software-logo tada-software-letter" aria-hidden="true">' ..
    escape(item.name:sub(1, 1):lower()) .. "</span>"
end

local function facts(item)
  return '<span>' .. escape(item.language) .. '</span>' ..
    '<span class="tada-status tada-status-' .. item.status:lower():gsub("%s+", "-") .. '">' ..
    escape(item.status) .. "</span>"
end

local function software_cards(items, up)
  local cards = {}
  for _, item in ipairs(items) do
    table.insert(cards, table.concat({
      '<li><a class="tada-software-card" href="' .. escape(item.url) .. '">',
      logo(item, up),
      '<span class="tada-software-body">',
      '<span class="tada-software-name">' .. escape(item.name) .. "</span>",
      '<span class="tada-software-description">' .. escape(item.description) .. "</span>",
      '<span class="tada-software-facts">' .. facts(item) .. "</span>",
      "</span></a></li>"
    }, "\n"))
  end
  return '<ul class="tada-software-cards">' .. table.concat(cards, "\n") .. "</ul>"
end

local function has_category(meta, category)
  for _, value in ipairs(meta.categories or {}) do
    if str(value) == category then return true end
  end
  return false
end

local months = { "Jan", "Feb", "Mar", "Apr", "May", "Jun",
                 "Jul", "Aug", "Sep", "Oct", "Nov", "Dec" }

-- The articles about a project, the latest first, as the cards of Previously
-- (assets/article.lua).
-- `elsewhere` has those published on other sites, which say where.
local function articles(category, elsewhere, up)
  local posts = path.join({ root, "posts" })
  local found = {}
  for _, name in ipairs(pandoc.system.list_directory(posts)) do
    local meta = front_matter(path.join({ posts, name, "index.qmd" }))
    if meta and meta.date and not meta.draft and category and has_category(meta, category) then
      table.insert(found, { name = name, date = str(meta.date), meta = meta, href = up .. "posts/" .. name .. "/" })
    end
  end
  for _, meta in ipairs(elsewhere or {}) do
    for _, key in ipairs({ "title", "url", "source", "date" }) do
      if not meta[key] then error("An article published elsewhere has no " .. key) end
    end
    table.insert(found, { name = str(meta.title), date = str(meta.date), meta = meta, href = str(meta.url) })
  end
  if #found == 0 then return nil end
  table.sort(found, function(a, b)
    if a.date ~= b.date then return a.date > b.date end
    return a.name > b.name
  end)

  local items = {}
  for _, article in ipairs(found) do
    local y, m, d = article.date:match("^(%d+)-(%d+)-(%d+)")
    local shown = y and (months[tonumber(m)] .. " " .. tonumber(d) .. ", " .. y) or article.date
    local href, source = article.href, field(article.meta, "source")
    if source then shown = shown .. " · " .. source end
    local image = ""
    local src = field(article.meta, "image")
    if src then
      if not src:match("^https?://") and not src:match("^/") then src = href .. src end
      image = '<img src="' .. escape(src) .. '" alt="' ..
        escape(field(article.meta, "image-alt") or "") .. '" loading="lazy">'
    end
    table.insert(items, table.concat({
      '<div class="g-col-12 g-col-md-4">',
      '<a class="tada-card" href="' .. escape(href) .. '">',
      image,
      '<div class="tada-card-body">',
      '<div class="tada-card-date">' .. escape(shown) .. "</div>",
      '<div class="tada-card-title">' .. escape(field(article.meta, "title") or article.name) .. "</div>",
      "<p>" .. escape(field(article.meta, "description") or "") .. "</p>",
      "</div></a></div>"
    }, "\n"))
  end
  return '<div class="grid">' .. table.concat(items, "\n") .. "</div>"
end

local function section(title, html)
  -- Raw HTML, so that the heading stays out of the table of contents.
  return pandoc.RawBlock("html",
    '<section class="tada-previously">\n<h2>' .. escape(title) .. "</h2>\n" .. html .. "\n</section>")
end

local function project_page(doc, name)
  local up = "../../"
  local item = project({ page = pandoc.MetaString(name) }, up)
  local meta = doc.meta.software

  local line = { facts(item) }
  local documentation, repository = field(meta, "documentation"), field(meta, "repository")
  if documentation then
    table.insert(line, '<a href="' .. escape(documentation) .. '">Documentation</a>')
  end
  if repository then
    table.insert(line, '<a href="https://github.com/' .. escape(repository) .. '">' ..
      '<i class="bi bi-github" aria-hidden="true"></i> ' .. escape(repository) .. "</a>")
  end
  local people = {}
  for _, person in ipairs(meta.people or {}) do
    local avatar = doc.meta.avatars and doc.meta.avatars[str(person)]
    table.insert(people, '<span class="tada-article-author">' ..
      (avatar and '<img src="' .. escape(str(avatar)) .. '" alt="">' or "") ..
      escape(str(person)) .. "</span>")
  end
  if field(meta, "contributors") == "true" and repository then
    table.insert(people, '<a href="https://github.com/' .. escape(repository) ..
      '/graphs/contributors">contributors</a>')
  end
  if #people > 0 then
    table.insert(line, '<span class="tada-article-authors">by ' .. table.concat(people, " and ") .. "</span>")
  end

  local raw = function(html) return pandoc.MetaBlocks({ pandoc.RawBlock("html", html) }) end
  doc.meta["software-page"] = true
  doc.meta["software-logo"] = raw(logo(item, up))
  doc.meta["software-facts"] = raw('<div class="tada-software-facts">' .. table.concat(line, "\n") .. "</div>")

  -- As written on the page: Quarto has processed doc.meta.
  local elsewhere = front_matter(quarto.doc.input_file).software.articles
  local list = articles(item.category, elsewhere, up)
  if list then doc.blocks:insert(section("Articles about " .. item.name, list)) end
end

local function article(doc)
  local up = "../../"
  local all = groups()
  local items = {}
  for _, group in pairs(all) do
    for _, entry in ipairs(group) do
      local item = project(entry, up)
      if item.category and has_category(doc.meta, item.category) then table.insert(items, item) end
    end
  end
  if #items == 0 then return end
  table.sort(items, function(a, b) return a.name < b.name end)
  doc.blocks:insert(section("In this article", software_cards(items, up)))
end

function Pandoc(doc)
  local directory = path.directory(quarto.doc.input_file)
  local parent = path.filename(path.directory(directory))
  if parent == "posts" then
    article(doc)
  elseif doc.meta.software then
    project_page(doc, path.filename(directory))
  else
    local all = groups()
    doc = doc:walk({
      Div = function(div)
        if not div.classes:includes("software-cards") then return nil end
        local group = all[div.attributes.group]
        if not group then error("software/_software.yml: no group " .. tostring(div.attributes.group)) end
        local items = {}
        for _, entry in ipairs(group) do table.insert(items, project(entry, "../")) end
        return pandoc.RawBlock("html", software_cards(items, "../"))
      end
    })
  end
  return doc
end
