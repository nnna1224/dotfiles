-- エージェントの CLI を右のサイドバーで使う。
-- API キーはここに置かず、各 CLI が自分でログインしたものを使う。

--- サイドバーの幅（画面の幅に対する割合）
local SIDEBAR_WIDTH_RATIO = 0.35

--- CLI を右のサイドバーで開閉する関数を返す。CLI が無ければ知らせるだけにする。
---@param command string 起動する CLI のコマンド
---@param name string ターミナルの表示名
---@return function toggle キーに割り当てる関数
local function toggle_sidebar_cli(command, name)
    local terminal

    return function()
        if vim.fn.executable(command) ~= 1 then
            vim.notify(command .. " が見つかりません", vim.log.levels.WARN)
            return
        end

        terminal = terminal or require("toggleterm.terminal").Terminal:new({
            cmd = command,
            direction = "vertical",
            close_on_exit = true,
            hidden = true,
            display_name = name,
        })

        terminal:toggle(math.floor(vim.o.columns * SIDEBAR_WIDTH_RATIO))
    end
end

return {
    -- Claude Code IDE integration (runs the claude CLI itself)
    {
        "coder/claudecode.nvim",

        opts = {
            terminal = {
                -- "auto" may open an external pane, so keep it inside Neovim.
                provider = "native",
                split_side = "right",
                split_width_percentage = SIDEBAR_WIDTH_RATIO,
            },
        },

        keys = {
            {
                "<leader>ac",
                "<cmd>ClaudeCode<CR>",
                desc = "Claude Code を開閉",
            },
            {
                "<leader>am",
                "<cmd>ClaudeCodeSelectModel<CR>",
                desc = "Claude のモデルを選んで開く",
            },
            {
                "<leader>ab",
                "<cmd>ClaudeCodeAdd %<CR>",
                desc = "今のファイルを Claude に渡す",
            },
            {
                "<leader>as",
                "<cmd>ClaudeCodeSend<CR>",
                mode = "v",
                desc = "選択範囲を Claude に送る",
            },
            {
                "<leader>aa",
                "<cmd>ClaudeCodeDiffAccept<CR>",
                desc = "Claude の変更を承認",
            },
            {
                "<leader>ad",
                "<cmd>ClaudeCodeDiffDeny<CR>",
                desc = "Claude の変更を却下",
            },
        },
    },

    -- Other agent CLIs in the same sidebar
    {
        "akinsho/toggleterm.nvim",

        keys = {
            {
                "<leader>ax",
                toggle_sidebar_cli("codex", "Codex"),
                desc = "Codex を開閉",
            },
        },
    },
}
