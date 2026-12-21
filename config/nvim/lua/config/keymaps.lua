local map = vim.keymap.set

map(
    "i",
    "jj",
    "<Esc>",
    { noremap = true, silent = true }
)

-- Search highlight
map(
    "n",
    "<Esc><Esc>",
    "<cmd>nohlsearch<CR><Esc>",
    { silent = true }
)

-- Move by displayed lines
map(
    "n",
    "j",
    "gj",
    { noremap = true, silent = true }
)

map(
    "n",
    "k",
    "gk",
    { noremap = true, silent = true }
)

-- Move between windows
map(
    "n",
    "<C-h>",
    "<C-w>h",
    { noremap = true, silent = true, desc = "左のウィンドウへ" }
)

map(
    "n",
    "<C-j>",
    "<C-w>j",
    { noremap = true, silent = true, desc = "下のウィンドウへ" }
)

map(
    "n",
    "<C-k>",
    "<C-w>k",
    { noremap = true, silent = true, desc = "上のウィンドウへ" }
)

map(
    "n",
    "<C-l>",
    "<C-w>l",
    { noremap = true, silent = true, desc = "右のウィンドウへ" }
)

-- Terminal mode: a single <Esc> goes to the program, a double one leaves.
map(
    "t",
    "<Esc><Esc>",
    "<C-\\><C-n>",
    { noremap = true, silent = true }
)

-- Quit commands that close every window instead of only the current one.
local quit_all_commands = {
    q = { plain = "qa", bang = "qa!" },
    wq = { plain = "w | qa", bang = "w! | qa!" },
}

--- 今のコマンドラインが置き換える終了コマンドなら、置き換え先の組を返す。
---@return { plain: string, bang: string }|nil command 置き換え先。当てはまらなければ nil
local function quit_all_command()
    if vim.fn.getcmdtype() ~= ":" then
        return nil
    end

    return quit_all_commands[vim.fn.getcmdline()]
end

-- Expand :! to the floating :Shell command.
map(
    "c",
    "!",
    function()
        if vim.fn.getcmdtype() == ":" and vim.fn.getcmdline() == "" then
            return "Shell "
        end

        -- This mapping blocks the abbreviations below, so expand :q! and :wq! here.
        local command = quit_all_command()

        if command then
            return "<C-u>" .. command.bang
        end

        return "!"
    end,
    { expr = true, noremap = true }
)

-- :q and :wq close every window and quit.
for typed in pairs(quit_all_commands) do
    vim.keymap.set(
        "ca",
        typed,
        function()
            local command = quit_all_command()

            return command and command.plain or typed
        end,
        { expr = true }
    )
end
