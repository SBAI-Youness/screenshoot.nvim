-- Create a module table that will be returned at the end
local M = {}

-- Get the text currently visually selected in the buffer
local function get_visual_selection()
  local buf = 0

  local start = vim.fn.getpos("v")
  local finish = vim.fn.getpos(".")

  local start_line = start[2]
  local start_col  = start[3]
  local end_line   = finish[2]
  local end_col    = finish[3]

  if start_line > end_line or (start_line == end_line and start_col > end_col) then
    start_line, end_line = end_line, start_line
    start_col, end_col = end_col, start_col
  end

  local lines = vim.fn.getline(start_line, end_line)
  if #lines == 0 then
    return {}, start_line
  end

  lines[1] = string.sub(lines[1], start_col)

  if #lines == 1 then
    lines[1] = string.sub(lines[1], 1, end_col - start_col + 1)
  else
    lines[#lines] = string.sub(lines[#lines], 1, end_col)
  end

  return lines, start_line
end

-- Get current file path relative to cwd
local function get_relative_path()
  local full_path = vim.fn.expand("%:p")
  return vim.fn.fnamemodify(full_path, ":.")
end

-- Generate timestamped filename
local function get_outfile()
  local timestamp = os.date("%Y-%m-%d_%H-%M-%S")
  local name = "snapshoot_" .. timestamp .. ".png"

  local home = os.getenv("HOME") or os.getenv("USERPROFILE")
  local pictures = home .. "/Pictures"

  return pictures .. "/" .. name
end

-- Main function
function M.snap_code()
  local lines, start_line = get_visual_selection()
  if #lines == 0 then
    vim.notify("No lines selected!", vim.log.levels.WARN)
    return
  end

  local path = get_relative_path()
  local out_file = get_outfile()

  local tmp_file = vim.fn.tempname() .. ".txt"
  local f = io.open(tmp_file, "w")
  f:write(path .. "\n")
  for _, line in ipairs(lines) do
    f:write(line .. "\n")
  end
  f:close()

  local cmd = string.format([[
python3 - <<END
from PIL import Image, ImageDraw, ImageFont

tmp_file = r"%s"
out_file = r"%s"

all_lines = open(tmp_file, encoding="utf-8").read().splitlines()
path = all_lines[0]
lines = all_lines[1:]

font = ImageFont.load_default()
line_height = 16
padding = 8
line_number_width = 50
header_height = line_height + padding

width = max(len(l) for l in ([path] + lines)) * 8 + padding * 2 + line_number_width
height = len(lines) * line_height + padding * 2 + header_height

img = Image.new("RGB", (width, height), color="white")
draw = ImageDraw.Draw(img)

# draw file path (top-left)
draw.text((padding, padding), path, fill="black", font=font)

# draw code
for i, line in enumerate(lines):
    y = padding + header_height + i * line_height
    draw.text((padding, y), str(i + 1), fill="grey", font=font)
    draw.text((padding + line_number_width, y), line, fill="black", font=font)

img.save(out_file)
END
]], tmp_file, out_file)

  vim.fn.system(cmd)
  vim.notify("Saved snapshot: " .. out_file, vim.log.levels.INFO)
end

-- Setup function
function M.setup()
  vim.keymap.set("v", "<leader>ss", M.snap_code, {
    desc = "Snapshoot selected code",
    silent = true,
  })
end

return M
