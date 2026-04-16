
local M = {}

--- @class inlayhint-expand.Position
--- @field [1] integer row is 1 base
--- @field [2] integer col is 0 base
local Position = {}
Position.__index = Position

function Position.new(row, col)
    local pos = { row, col }
    setmetatable(pos, Position)
    return pos
end

function Position:to_zero_based()
    return { self[1] - 1, self[2] }
end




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

        assert(start_mark[1] ~= 0 and end_mark[1] ~= 0, "In visual mode, these two should always be set")
        start_pos = Position.new(unpack(start_mark))
        end_pos = Position.new(unpack(end_mark))

    else -- Normal mode
        local cursor = vim.api.nvim_win_get_cursor(0)
        start_pos =  Position.new(unpack(cursor))
        end_pos =  Position.new(unpack(cursor))
    end

    return { start_pos = start_pos, end_pos = end_pos }

end


--- @param range inlayhint-expand.Range
--- @return vim.api.keyset.get_extmark_item[] # List of `[extmark_id, row, col]` tuples in "traversal order".
function M._find_extmarks(range)
    local bufnr = vim.api.nvim_get_current_buf()
    local extmarks = vim.api.nvim_buf_get_extmarks(
        bufnr,
        vim.api.nvim_get_namespaces()["nvim.lsp.inlayhint"],
        -- This is wrong _find_extmarks, use position that line number is 0 base, we currently using 1 base
        range.start_pos:to_zero_based(),
        range.end_pos:to_zero_based(),
        {
            details = true
        }
    )

    return extmarks
end


--- @param extmarks vim.api.keyset.get_extmark_item[]
function M._insert_extmarks(extmarks)
    for _, mark in ipairs(extmarks) do
    -- # TODO HERE
    --  EXAMPLE input, you should iter vi
    --  { { 2302, 50, 8, {
    --   ns_id = 3,
    --   priority = 4096,
    --   right_gravity = true,
    --   virt_text = { { "end_:", "LspInlayHint" }, { " " } },
    --   virt_text_hide = false,
    --   virt_text_pos = "inline",
    --   virt_text_repeat_linebreak = false
    -- } }, { 2303, 51, 8, {
    --   ns_id = 3,
    --   priority = 4096,
    --   right_gravity = true,
    --   virt_text = { { "opts:", "LspInlayHint" }, { " " } },
    --   virt_text_hide = false,
    --   virt_text_pos = "inline",
    --   virt_text_repeat_linebreak = false
    -- } } }

    end

end

vim.api.nvim_create_user_command('Test', function (opts)
    range = M._get_range(opts)

    vim.print(range, M._find_extmarks(range))
end, { range = true })

vim.cmd [[ nmap <leader><space> :so %<CR>:Test ]]

