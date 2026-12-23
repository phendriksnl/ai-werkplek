-- Zet de laatste hoofdstukken (begrippen/naslag) als bijlage met \appendix.
local appendix_started = false
function Header(el)
  if el.level == 1 and not appendix_started then
    local text = pandoc.utils.stringify(el.content)
    if text:match("^Naslag") then
      appendix_started = true
      return { pandoc.RawBlock("latex", "\\appendix"), el }
    end
  end
  return el
end
