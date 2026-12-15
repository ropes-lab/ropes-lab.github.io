-- On a project page: add area tags above the content and a
-- "Selected research products" list built from the `papers:` front matter.
local s = pandoc.utils.stringify

function Pandoc(doc)
  local m = doc.meta
  -- area tags (keys as in research/areas.yml)
  local labels = { methods = "Methods", energy = "Energy", policy = "Policy", industry = "Industry", education = "Education" }
  local colors = { methods = "#6a4c9c", energy = "#2f5f9e", policy = "#a07a1f", industry = "#a07a1f", education = "#3c7a45" }
  if m.areas then
    local list = m.areas
    if type(list) ~= "table" or list.t then list = { list } end
    local html = '<div class="hl-areas">'
    for _, a in ipairs(list) do
      a = s(a)
      if labels[a] then
        html = html .. '<span class="area-tag" style="--c: ' .. colors[a] .. '">' .. labels[a] .. '</span>'
      end
    end
    table.insert(doc.blocks, 1, pandoc.RawBlock("html", html .. '</div>'))
  end
  if m.papers and #m.papers > 0 then
    local items = {}
    local function full(v, base)
      v = s(v)
      if v:match("^https?:") then return v end
      return base .. v
    end
    for _, p in ipairs(m.papers) do
      local inl = { pandoc.Str(s(p.text)) }
      local tags = {
        { p.arxiv, "arXiv", "https://arxiv.org/abs/" },
        { p.doi,   "DOI",   "https://doi.org/" },
        { p.git,   "code",  "" },
        { p.docs,  "docs",  "" },
        { p.url,   "link",  "" },
      }
      for _, t in ipairs(tags) do
        if t[1] then
          inl[#inl + 1] = pandoc.Space()
          inl[#inl + 1] = pandoc.Link(t[2], full(t[1], t[3]), "", pandoc.Attr("", { "paper-tag" }))
        end
      end
      table.insert(items, { pandoc.Plain(inl) })
    end
    doc.blocks:insert(pandoc.Header(2, "Selected research products"))
    doc.blocks:insert(pandoc.BulletList(items))
  end
  doc.blocks:insert(pandoc.Para({ pandoc.Link("← All research", "../index.html") }))
  return doc
end
