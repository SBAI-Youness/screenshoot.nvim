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

-- Plugin setup: define keymap for visual mode
function M.setup()
  vim.keymap.set("v", "<leader>ss", function()
    local lines, start_line = get_visual_selection()
    local path = get_relative_path()

    -- show notification with file path and selected line range
    vim.notify(
      string.format(
        "snapshoot:\n%s\nLines %d-%d",
        path,
        start_line,
        start_line + #lines - 1
      )
    )
  end, { desc = "Snap selected code to image", silent = true })
end

-- Return the module so it can be required by other files
return M
