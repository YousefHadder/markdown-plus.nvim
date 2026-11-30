-- HTML parsing helpers for markdown-plus.nvim smart paste
-- Extracts page titles from HTML content using meta tags and <title> element

local M = {}

---Unescape common HTML entities
---@param s string HTML string
---@return string Unescaped string
function M.html_unescape(s)
  s = s:gsub("&amp;", "&")
  s = s:gsub("&lt;", "<")
  s = s:gsub("&gt;", ">")
  s = s:gsub("&quot;", '"')
  s = s:gsub("&#39;", "'")
  s = s:gsub("&apos;", "'")
  s = s:gsub("&#x27;", "'")
  s = s:gsub("&nbsp;", " ")
  return s
end

---Check whether a byte is HTML whitespace
---@param byte integer|nil Character byte
---@return boolean
local function is_html_space(byte)
  return byte == 32 or byte == 9 or byte == 10 or byte == 12 or byte == 13
end

---@param byte integer|nil Character byte
---@return boolean
local function is_ascii_alpha(byte)
  return byte ~= nil and ((byte >= 65 and byte <= 90) or (byte >= 97 and byte <= 122))
end

---Find the closing angle bracket while respecting quoted attribute values
---@param html string HTML document
---@param tag_start integer Start of the meta tag
---@return integer|nil Tag end position
local function find_tag_end(html, tag_start)
  local quote
  local position = tag_start + 1

  while position <= #html do
    local byte = html:byte(position)
    if quote then
      if byte == quote then
        quote = nil
      end
    elseif byte == 34 or byte == 39 then
      quote = byte
    elseif byte == 62 then
      return position
    end
    position = position + 1
  end

  return nil
end

---Find the end tag for an element whose contents are raw text
---@param html string HTML document
---@param lower_html string Lowercase HTML document
---@param tag_name string Raw-text element name
---@param position integer Search position
---@return integer|nil End tag end position
local function find_raw_text_end(html, lower_html, tag_name, position)
  local closing_tag = "</" .. tag_name

  while true do
    local closing_start = lower_html:find(closing_tag, position, true)
    if not closing_start then
      return nil
    end

    local next_byte = lower_html:byte(closing_start + #closing_tag)
    if next_byte == 62 or next_byte == 47 or is_html_space(next_byte) then
      return find_tag_end(html, closing_start)
    end

    position = closing_start + 2
  end
end

local RAW_TEXT_TAGS = {
  iframe = true,
  noembed = true,
  noframes = true,
  script = true,
  style = true,
  textarea = true,
  title = true,
  xmp = true,
}

---Find the next meta tag while skipping comments and non-meta element contents
---@param html string HTML document
---@param lower_html string Lowercase HTML document
---@param position integer Search position
---@return integer|nil start, integer|nil finish
local function find_next_meta_tag(html, lower_html, position)
  while true do
    local markup_start = html:find("<", position, true)
    if not markup_start then
      return nil
    end

    if html:sub(markup_start, markup_start + 3) == "<!--" then
      local comment_end = html:find("-->", markup_start + 4, true)
      if not comment_end then
        return nil
      end
      position = comment_end + 3
    else
      local first_byte = html:byte(markup_start + 1)
      if first_byte == 33 or first_byte == 63 then
        local markup_end = find_tag_end(html, markup_start)
        if not markup_end then
          return nil
        end
        position = markup_end + 1
      else
        local closing_tag = first_byte == 47
        local name_start = markup_start + (closing_tag and 2 or 1)
        if not is_ascii_alpha(html:byte(name_start)) then
          position = markup_start + 1
        else
          local name_end = name_start

          while name_end <= #html do
            local byte = html:byte(name_end)
            if is_html_space(byte) or byte == 47 or byte == 62 then
              break
            end
            name_end = name_end + 1
          end

          local tag_name = html:sub(name_start, name_end - 1):lower()
          local tag_end = find_tag_end(html, markup_start)
          if not tag_end then
            return nil
          end

          if not closing_tag and tag_name == "meta" then
            return markup_start, tag_end
          end

          if not closing_tag and RAW_TEXT_TAGS[tag_name] then
            local raw_text_end = find_raw_text_end(html, lower_html, tag_name, tag_end + 1)
            if not raw_text_end then
              return nil
            end
            position = raw_text_end + 1
          else
            position = tag_end + 1
          end
        end
      end
    end
  end
end

---Extract the relevant title attributes from a meta tag without scanning beyond it
---@param tag string HTML meta tag
---@return string|nil title, string|nil source
local function parse_meta_title(tag)
  local attributes = {}
  local position = 6

  while position < #tag do
    local byte = tag:byte(position)
    if is_html_space(byte) or byte == 47 then
      position = position + 1
    else
      local name_start = position
      while position < #tag do
        byte = tag:byte(position)
        if is_html_space(byte) or byte == 61 or byte == 47 or byte == 62 then
          break
        end
        position = position + 1
      end

      if position == name_start then
        position = position + 1
      else
        local name = tag:sub(name_start, position - 1)
        while is_html_space(tag:byte(position)) do
          position = position + 1
        end

        if tag:byte(position) == 61 then
          position = position + 1
          while is_html_space(tag:byte(position)) do
            position = position + 1
          end

          local quote = tag:byte(position)
          if quote == 34 or quote == 39 then
            local value_start = position + 1
            local value_end = tag:find(string.char(quote), value_start, true)
            if not value_end then
              break
            end

            if (name == "property" or name == "name" or name == "content") and not attributes[name] then
              attributes[name] = tag:sub(value_start, value_end - 1)
            end
            position = value_end + 1
          else
            while position < #tag and not is_html_space(tag:byte(position)) and tag:byte(position) ~= 62 do
              position = position + 1
            end
          end
        end
      end
    end
  end

  local content = attributes.content
  if not content then
    return nil
  end

  content = vim.trim(M.html_unescape(content))
  if content == "" then
    return nil
  end

  if attributes.property == "og:title" then
    return content, "og"
  end
  if attributes.name == "twitter:title" then
    return content, "twitter"
  end

  return nil
end

---Extract title from HTML content
---Tries og:title, twitter:title, then <title> tag
---@param html string HTML content
---@return string|nil Title or nil if not found
function M.parse_title(html)
  if not html or html == "" then
    return nil
  end

  -- Normalize newlines
  local h = html:gsub("\r\n", "\n")
  local lower_h = h:lower()

  local twitter_title
  local position = 1
  while true do
    local tag_start, tag_end = find_next_meta_tag(h, lower_h, position)
    if not tag_start then
      break
    end

    local title, source = parse_meta_title(h:sub(tag_start, tag_end))
    if source == "og" then
      return title
    end
    if source == "twitter" and not twitter_title then
      twitter_title = title
    end

    position = tag_end + 1
  end

  if twitter_title then
    return twitter_title
  end

  -- Try <title> tag (case-insensitive)
  local t = h:match("<[Tt][Ii][Tt][Ll][Ee][^>]*>(.-)</[Tt][Ii][Tt][Ll][Ee]>")
  if t then
    t = vim.trim(M.html_unescape(t:gsub("%s+", " ")))
    if t ~= "" then
      return t
    end
  end

  return nil
end

return M
