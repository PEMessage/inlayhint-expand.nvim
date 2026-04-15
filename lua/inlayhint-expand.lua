
local M = {}

--- @class inlayhint-expand.Position
--- @field [1] integer row
--- @field [2] integer col

--- @class inlayhint-expand.Range
--- @field start_pos inlayhint-expand.Position|nil
--- @field end_pos inlayhint-expand.Position|nil

--- @param opts vim.api.keyset.create_user_command.command_args
--- @return inlayhint-expand.Range range
function M._get_range(opts)
    local start_pos, end_pos

    if opts.range ~= 0 then -- Visual Mode
        -- method1: try to get exact position
        local start_mark = vim.api.nvim_buf_get_mark(0, '<')
        local end_mark = vim.api.nvim_buf_get_mark(0, '>')

        if start_mark[1] ~= 0 and end_mark[1] ~= 0 then
            -- if them do valid
            start_pos = start_mark
            end_pos = end_mark
        else
            -- fallback to only lineinfo
            start_pos = {opts.line1, 1}
            end_pos = {opts.line2, vim.fn.col("$") - 1}
        end

    else -- Normal mode
        local cursor = vim.api.nvim_win_get_cursor(0)
        start_pos = cursor
        end_pos = cursor
    end

    return { start_pos = start_pos, end_pos = end_pos }

end


--- @param range inlayhint-expand.Range
function M._find_extmark(range)
    local bufnr = vim.api.nvim_get_current_buf()
    local extmarks = vim.api.nvim_buf_get_extmarks(
        bufnr,
        vim.api.nvim_get_namespaces()["nvim.lsp.inlayhint"],
        range.start_pos,
        range.end_pos,
        {
            details = true
        }
    )

    return extmarks
end

vim.api.nvim_create_user_command('Test', function (opts)
    range = M._get_range(opts)

    vim.print(M._find_extmark(range))
end, { range = true })

vim.cmd [[ nmap <leader><space> :so %<CR>:Test ]]

