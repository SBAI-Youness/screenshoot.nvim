-- Create a module table that will be returned at the end
local M = {}

-- Get the text currently visually selected in the buffer
local function get_visual_selection()
  local buf = 0

  -- position where visual selection started
  local start = vim.fn.getpos("v")
  -- current cursor position
  local finish = vim.fn.getpos(".")

  local start_line = start[2]
  local start_col  = start[3]
  local end_line   = finish[2]
  local end_col    = finish[3]

  -- normalize order (important!)
  -- swap if selection is backwards
  if start_line > end_line or (start_line == end_line and start_col > end_col) then
    start_line, end_line = end_line, start_line
    start_col, end_col = end_col, start_col
  end

  -- get all lines in selection
  local lines = vim.fn.getline(start_line, end_line)
  if #lines == 0 then
    return {}, start_line
  end

  -- trim first line to selection start
  lines[1] = string.sub(lines[1], start_col)

  -- trim last line to selection start
  if #lines == 1 then
    lines[1] = string.sub(lines[1], 1, end_col - start_col + 1)
  else
    lines[#lines] = string.sub(lines[#lines], 1, end_col)
  end

  return lines, start_line
end

-- Get current file path relative to current working directory
local function get_relative_path()
  local full_path = vim.fn.expand("%:p")
  return vim.fn.fnamemodify(full_path, ":.")
end

-- Generate timestamped filename
local function get_outfile()
  local timestamp = os.date("%Y-%m-%d_%H-%M-%S")
  local name = "snapshoot_" .. timestamp .. ".png"

  -- Determine home directory cross-platform
  local home = os.getenv("HOME") or os.getenv("USERPROFILE") -- Unix or Windows

  -- Construct path to Pictures folder
  local pictures = home .. "/Pictures"

  -- Return full path
  return pictures .. "/" .. name
end

-- Main function: generate PNG via Python + Pillow
function M.snap_code()
  local lines, start_line = get_visual_selection()
  if #lines == 0 then
    vim.notify("No lines selected!", vim.log.levels.WARN)
    return
  end

  local path = get_relative_path()
  local out_file = get_outfile()

  -- prepare temp file for Python
  local tmp_file = vim.fn.tempname() .. ".txt"
  local f = io.open(tmp_file, "w")
  f:write(path .. "\n") -- header line
  for _, line in ipairs(lines) do
    f:write(line .. "\n")
  end
  f:close()

  -- call Python to render PNG
  local cmd = string.format([[
python3 - <<END
import sys
from PIL import Image, ImageDraw, ImageFont

tmp_file = r"%s"
out_file = r"%s"

lines = open(tmp_file, encoding="utf-8").read().splitlines()
font = ImageFont.load_default()
line_height = 16
padding = 8
line_number_width = 50

width = max(len(l) for l in lines) * 8 + padding * 2 + line_number_width
height = len(lines) * line_height + padding * 2

img = Image.new("RGB", (width, height), color="white")
draw = ImageDraw.Draw(img)

for i, line in enumerate(lines):
    y = padding + i * line_height
    # draw line number
    if i > 0:
        draw.text((padding, y), str(i), fill="grey", font=font)
    # draw code
    draw.text((padding + line_number_width, y), line, fill="black", font=font)

img.save(out_file)
END
]], tmp_file, out_file)

  vim.fn.system(cmd)
  vim.notify("Saved snapshot: " .. out_file, vim.log.levels.INFO)
end

-- Setup function: add visual keymap
function M.setup()
  vim.keymap.set("v", "<leader>ss", M.snap_code, { desc = "Snapshoot selected code", silent = true })
end

-- Return the module so it can be required by other files
return M
