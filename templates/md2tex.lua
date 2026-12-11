-- Lua filter cho Pandoc chuyển đổi Markdown mở rộng của TTDC sang macro dethi.sty

local function trim(s)
  return (s:gsub("^[ \t\r\n]+", ""):gsub("[ \t\r\n]+$", ""))
end

local function inlines_to_latex(inlines)
  if not inlines or #inlines == 0 then
    return ""
  end
  local out = pandoc.write(pandoc.Pandoc({ pandoc.Plain(inlines) }), "latex")
  return trim(out)
end

local function blocks_to_latex(blocks)
  if not blocks or #blocks == 0 then
    return ""
  end
  local out = pandoc.write(pandoc.Pandoc(blocks), "latex")
  return trim(out)
end

local function has_class(el, cls)
  if not el.classes then
    return false
  end
  for _, c in ipairs(el.classes) do
    if c == cls then
      return true
    end
  end
  return false
end

local function extract_list_items(blocks)
  local items = {}
  for _, b in ipairs(blocks) do
    if b.t == "BulletList" or b.t == "OrderedList" then
      for _, item_blocks in ipairs(b.content) do
        local is_correct = false
        -- Kiểm tra ký hiệu [x] / [X] / ☒ ở đầu item
        if #item_blocks > 0 and (item_blocks[1].t == "Plain" or item_blocks[1].t == "Para") then
          local inl = item_blocks[1].content
          if #inl >= 1 and inl[1].t == "Str" then
            local s = inl[1].text
            if s == "[x]" or s == "[X]" or s == "☒" then
              is_correct = true
              table.remove(inl, 1)
              if #inl >= 1 and inl[1].t == "Space" then
                table.remove(inl, 1)
              end
            elseif s == "[ ]" or s == "☐" then
              table.remove(inl, 1)
              if #inl >= 1 and inl[1].t == "Space" then
                table.remove(inl, 1)
              end
            elseif #inl >= 3 and inl[1].t == "Str" and inl[1].text == "[" and inl[2].t == "Space" and inl[3].t == "Str" and inl[3].text == "]" then
              table.remove(inl, 1)
              table.remove(inl, 1)
              table.remove(inl, 1)
              if #inl >= 1 and inl[1].t == "Space" then
                table.remove(inl, 1)
              end
            end
          end
        end
        local txt = blocks_to_latex(item_blocks)
        if is_correct and not txt:match("^\\dung%f[%A]") then
          txt = "\\dung " .. txt
        end
        table.insert(items, txt)
      end
    end
  end
  return items
end

local function handle_span(el)
  local inner = inlines_to_latex(el.content)
  if has_class(el, "kiemtra") then
    return pandoc.RawInline("latex", "\\kiemtra{" .. inner .. "}")
  elseif has_class(el, "traloi") then
    return pandoc.RawInline("latex", "\\traloi{" .. inner .. "}")
  elseif has_class(el, "dung") then
    return pandoc.RawInline("latex", "\\dung " .. inner)
  end
  return nil
end

local function handle_div(el)
  if has_class(el, "loigiai") then
    local body = blocks_to_latex(el.content)
    return pandoc.RawBlock("latex", "\\begin{loigiai}\n" .. body .. "\n\\end{loigiai}")
  end

  if has_class(el, "spss") then
    local title = el.attributes.title or ""
    local note = el.attributes.note
    local body = blocks_to_latex(el.content)
    -- Đổi longtable của Pandoc thành tabular vì môi trường spss dùng minipage
    body = body:gsub("{\\def\\LTcaptype{none}[^\n]*\n", "")
    body = body:gsub("\\begin{longtable}%[%]%b{}", function(m)
      return "\\begin{tabular}" .. m:sub(#"\\begin{longtable}[]" + 1)
    end)
    body = body:gsub("\\endhead\n?", "")
    body = body:gsub("\\bottomrule\\noalign{}\n\\endlastfoot\n?", "")
    body = body:gsub("\\end{longtable}\n}", "\\bottomrule\n\\end{tabular}")
    body = body:gsub("\\end{longtable}", "\\bottomrule\n\\end{tabular}")
    local res = "\\begin{spss}{" .. title .. "}\n" .. trim(body)
    if note and note ~= "" then
      res = res .. "\n\\par\\smallskip\n\\spssnote{" .. note .. "}"
    end
    res = res .. "\n\\end{spss}"
    return pandoc.RawBlock("latex", res)
  end

  if has_class(el, "phan") then
    local title = el.attributes.title or ""
    local reset = el.attributes.reset
    local body = blocks_to_latex(el.content)
    local res = "\\phan{" .. title .. "}{" .. body .. "}"
    if reset == "true" or reset == "1" then
      res = res .. "\n\\datlaicau"
    end
    return pandoc.RawBlock("latex", res)
  end

  if has_class(el, "cau") then
    local diem = el.attributes.diem
    local prefix = "\\cau"
    if diem and diem ~= "" then
      prefix = "\\cau[" .. diem .. "]"
    end
    local body = blocks_to_latex(el.content)
    return pandoc.RawBlock("latex", prefix .. " " .. body)
  end

  for _, macro in ipairs({ "choice", "choiceI", "choiceII", "choiceIV" }) do
    if has_class(el, macro) then
      local items = extract_list_items(el.content)
      if #items == 4 then
        local latex = string.format(
          "\\%s{%s}{%s}{%s}{%s}",
          macro,
          items[1],
          items[2],
          items[3],
          items[4]
        )
        return pandoc.RawBlock("latex", latex)
      end
    end
  end

  if has_class(el, "dungsai") then
    local items = extract_list_items(el.content)
    if #items == 4 then
      local latex = string.format(
        "\\dungsai{%s}{%s}{%s}{%s}",
        items[1],
        items[2],
        items[3],
        items[4]
      )
      return pandoc.RawBlock("latex", latex)
    end
  end

  return nil
end

local function handle_meta(meta)
  if meta.ketde then
    local s = trim(pandoc.utils.stringify(meta.ketde))
    if s == "hetde" then
      meta.ketde = pandoc.MetaInlines({ pandoc.RawInline("latex", "\\hetde") })
    elseif s == "hetsao" then
      meta.ketde = pandoc.MetaInlines({ pandoc.RawInline("latex", "\\hetsao") })
    elseif s == "hetdeco" then
      meta.ketde = pandoc.MetaInlines({ pandoc.RawInline("latex", "\\hetdeco") })
    elseif s == "khong" or s == "none" or s == "" then
      meta.ketde = nil
    end
  end
  return meta
end

return {
  { Meta = handle_meta },
  { Span = handle_span },
  { Div = handle_div },
}
