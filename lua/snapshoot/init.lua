-- Create a module table that will be returned at the end
local M = {}

-- Setup function for the plugin
-- This is typically called by the user when initializing the plugin
function M.setup()
  -- Display a notification to confirm the plugin has been loaded
  -- Uses Neovim's built-in notification system at INFO level
  vim.notify("snapshoot.nvim loaded", vim.log.levels.INFO)
end

-- Return the module so it can be required by other files
return M
