local M = {}

--- Setup function for the plugin
---@param opts table|nil Configuration options (currently unused but kept for API compatibility)
function M.setup(_)
    -- Load core module
    local core = require('inlayhint-expand.core')

    -- Create user command
    vim.api.nvim_create_user_command('InlayHintExpand', function(range)
        core.expand(range)
    end, {
            range = true,
            desc = 'Expand LSP inlay hints into actual text',
        })
end

return M
