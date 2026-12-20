local function git_summary(directory)
    local result = vim.system({
        "git",
        "-C",
        directory,
        "status",
        "--short",
        "--branch",
    }, { text = true }):wait()

    if result.code ~= 0 then
        return "Git管理外"
    end

    local lines = vim.split(
        vim.trim(result.stdout or ""),
        "\n",
        { plain = true, trimempty = true }
    )
    local branch = (lines[1] or ""):gsub("^## ", "")
    local changes = math.max(#lines - 1, 0)

    return string.format("Git: %s  変更: %d", branch, changes)
end

return {
    {
        "nvimdev/dashboard-nvim",

        event = "VimEnter",

        dependencies = {
            "nvim-tree/nvim-web-devicons",
        },

        opts = function()
            local directory = vim.fn.getcwd()

            return {
                theme = "hyper",
                -- Let bufferline manage visibility across dashboard transitions.
                hide = {
                    tabline = false,
                },
                config = {
                    header = {
                        "",
                        vim.fn.fnamemodify(directory, ":t"),
                        directory,
                        "",
                    },
                    shortcut = {
                        {
                            icon = "\u{f0f6} ",
                            desc = "ファイル検索",
                            key = "f",
                            action = "Telescope find_files",
                        },
                        {
                            icon = "\u{f002} ",
                            desc = "全文検索",
                            key = "g",
                            action = "Telescope live_grep",
                        },
                    },
                    packages = {
                        enable = true,
                    },
                    project = {
                        enable = true,
                        limit = 5,
                        icon = "\u{f07b} ",
                        label = "最近のプロジェクト",
                    },
                    mru = {
                        enable = true,
                        limit = 8,
                        icon = "\u{f017} ",
                        label = "最近のファイル",
                        cwd_only = true,
                    },
                    footer = {
                        git_summary(directory),
                        "<Leader>  キーバインド一覧",
                    },
                },
            }
        end,
    },
}
