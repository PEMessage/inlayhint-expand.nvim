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
local function get_range(opts)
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
        start_pos = Position.new(unpack(cursor))
        end_pos = Position.new(unpack(cursor))
    end

    return { start_pos = start_pos, end_pos = end_pos }

end


--- @param range inlayhint-expand.Range
--- @return vim.api.keyset.get_extmark_item[] # List of `[extmark_id, row, col]` tuples in "traversal order".
local function find_extmarks(range)
    local bufnr = vim.api.nvim_get_current_buf()
    local extmarks = vim.api.nvim_buf_get_extmarks(
        bufnr,
        vim.api.nvim_get_namespaces()["nvim.lsp.inlayhint"] or {},
        range.start_pos:to_zero_based(),
        range.end_pos:to_zero_based(),
        {
            details = true
        }
    )

    -- Filter: keep only extmarks that have virt_text (non‑empty) and virt_text_pos == "inline"
    local filtered = {}
    for _, mark in ipairs(extmarks) do
        local details = mark[4] -- details table is the 4th element when details=true
        if details and details.virt_text and #details.virt_text > 0 and details.virt_text_pos == "inline" then
            filtered[#filtered + 1] = mark
        end
    end
    return filtered

end

--- @param extmarks vim.api.keyset.get_extmark_item[]
local function insert_extmarks(extmarks)
    local bufnr = vim.api.nvim_get_current_buf()

    -- Sort by row ascending, then by col descending (right to left on each line)
    -- This ensures inserting text doesn't shift positions of unprocessed marks
    table.sort(extmarks, function(a, b)
        if a[2] ~= b[2] then
            return a[2] < b[2] -- different rows: sort by row ascending
        end
        return a[3] > b[3] -- same row: sort by col descending (right to left)
    end)

    for _, mark in ipairs(extmarks) do
        local extmark_id = mark[1]
        local row = mark[2] -- 0-based row
        local col = mark[3] -- 0-based col
        local details = mark[4]

        local ns_id = details.ns_id

        if details and details.virt_text then
            -- Extract text from virt_text array (join all first elements)
            local text_parts = {}
            for _, vt in ipairs(details.virt_text) do
                if vt[1] then
                    table.insert(text_parts, vt[1])
                end
            end
            local text_to_insert = table.concat(text_parts)

            -- Insert the text at the extmark position
            -- nvim_buf_set_text uses 0-based indexing
            vim.api.nvim_buf_set_text(bufnr, row, col, row, col, { text_to_insert })

            -- Clear the extmark after inserting its text
            vim.api.nvim_buf_del_extmark(bufnr, ns_id, extmark_id)
        end
    end
end

--- Expand inlay hints in the given range
---@param range vim.api.keyset.create_user_command.command_args
function M.expand(args)
    local range = get_range(args)
    local extmarks = find_extmarks(range)
    insert_extmarks(extmarks)
end

return M
