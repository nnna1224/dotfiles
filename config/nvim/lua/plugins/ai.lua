-- エージェントの CLI を Neovim の中で使う。Claude Code は専用のタブページ、ほかは右のサイドバーで開く。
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

--- Claude Code を専用のタブページで開く、claudecode.nvim のターミナル provider を作る。
---@return table provider claudecode.nvim の terminal.provider に渡す表
local function tabpage_provider()
    local bufnr, jobid, return_tab

    local function is_running()
        return bufnr ~= nil
            and vim.api.nvim_buf_is_valid(bufnr)
            and vim.fn.jobwait({ jobid }, 0)[1] == -1
    end

    --- Claude のバッファを表示しているウィンドウを、すべてのタブから探す。
    local function find_window()
        if not is_running() then
            return nil
        end
        for _, win in ipairs(vim.api.nvim_list_wins()) do
            if vim.api.nvim_win_get_buf(win) == bufnr then
                return win
            end
        end
    end

    --- 新しいタブを開いて Claude を表示する。開く前のタブを覚えておく。
    local function show_in_new_tab(buf)
        return_tab = vim.api.nvim_get_current_tabpage()
        vim.cmd("tab sbuffer " .. buf)
    end

    --- 新しいタブで Claude を起動する。起動できなければ false を返す。
    local function start(cmd_string, env_table, config)
        local buf = vim.api.nvim_create_buf(false, false)
        -- タブを閉じても Claude が終わらないようにする。
        vim.bo[buf].bufhidden = "hide"
        show_in_new_tab(buf)

        -- シェルを通さず起動して、`opus[1m]` のような引数を展開させない。
        -- 実行できないコマンドでは jobstart がエラーを投げるので、0 以下の戻り値と同じ失敗として扱う。
        local ok, job = pcall(vim.fn.jobstart, require("claudecode.utils").parse_command(cmd_string), {
            term = true,
            env = env_table,
            cwd = config.cwd,
            on_exit = function()
                vim.schedule(function()
                    if config.auto_close and vim.api.nvim_buf_is_valid(buf) then
                        vim.api.nvim_buf_delete(buf, { force = true })
                    end
                end)
            end,
        })
        if not ok or job <= 0 then
            vim.notify("Claude Code を起動できません: " .. cmd_string, vim.log.levels.ERROR)
            vim.api.nvim_buf_delete(buf, { force = true })
            return false
        end

        bufnr, jobid = buf, job
        vim.bo[buf].filetype = "claudecode"
        return true
    end

    --- Claude のタブを表示する。focus が false なら元のウィンドウに戻る。
    local function open(cmd_string, env_table, config, focus)
        local origin = vim.api.nvim_get_current_win()
        local win = find_window()

        if not win then
            if is_running() then
                show_in_new_tab(bufnr)
            elseif not start(cmd_string, env_table, config) then
                return
            end
            win = vim.api.nvim_get_current_win()
        end

        if focus == false then
            vim.api.nvim_set_current_win(origin)
            return
        end
        vim.api.nvim_set_current_win(win)
        if config.auto_insert ~= false then
            vim.cmd("startinsert")
        end
    end

    --- Claude のタブを閉じて、開く前のタブに戻る。Claude は動いたままにする。
    local function hide(win)
        if #vim.api.nvim_list_tabpages() == 1 then
            vim.api.nvim_win_call(win, function()
                vim.cmd("enew")
            end)
            return
        end
        vim.cmd("tabclose " .. vim.api.nvim_tabpage_get_number(vim.api.nvim_win_get_tabpage(win)))
        if return_tab and vim.api.nvim_tabpage_is_valid(return_tab) then
            vim.api.nvim_set_current_tabpage(return_tab)
        end
    end

    local function toggle(cmd_string, env_table, config)
        local win = find_window()
        if win then
            hide(win)
        else
            open(cmd_string, env_table, config, true)
        end
    end

    return {
        setup = function() end,
        is_available = function()
            return true
        end,
        open = open,
        simple_toggle = toggle,
        -- 別のタブにいるときは Claude のタブへ移り、Claude のタブにいるときは閉じる。
        focus_toggle = function(cmd_string, env_table, config)
            local win = find_window()
            if win and win ~= vim.api.nvim_get_current_win() then
                vim.api.nvim_set_current_win(win)
            else
                toggle(cmd_string, env_table, config)
            end
        end,
        ensure_visible = function()
            if is_running() and not find_window() then
                local origin = vim.api.nvim_get_current_win()
                show_in_new_tab(bufnr)
                vim.api.nvim_set_current_win(origin)
            end
        end,
        close = function()
            if bufnr and vim.api.nvim_buf_is_valid(bufnr) then
                vim.fn.jobstop(jobid)
                vim.api.nvim_buf_delete(bufnr, { force = true })
            end
        end,
        get_active_bufnr = function()
            return is_running() and bufnr or nil
        end,
    }
end

return {
    -- Claude Code IDE integration (runs the claude CLI itself)
    {
        "coder/claudecode.nvim",

        opts = {
            terminal = {
                provider = tabpage_provider(),
            },
            -- 差分は Claude のタブと分けて、ターミナルの無い新しいタブで開く。
            diff_opts = {
                open_in_new_tab = true,
                hide_terminal_in_new_tab = true,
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
