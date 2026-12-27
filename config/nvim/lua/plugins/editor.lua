--- 起動の引数がディレクトリ1つなら、その絶対パスを返す。
---@return string|nil directory ディレクトリの絶対パス。当てはまらなければ nil
local function get_startup_directory()
    if vim.fn.argc() ~= 1 then
        return nil
    end

    local path = vim.fn.fnamemodify(vim.fn.argv(0), ":p")

    if vim.fn.isdirectory(path) ~= 1 then
        return nil
    end

    return path
end

--- 今のウィンドウのバッファを空のバッファに替え、元のバッファを消す。
--- 空のバッファは、ほかのファイルに替わってウィンドウから外れたときに消える。
local function replace_current_buffer_with_empty()
    local previous = vim.api.nvim_get_current_buf()

    vim.cmd.enew()
    vim.bo.bufhidden = "wipe"
    vim.api.nvim_buf_delete(previous, { force = true })
end

--- diffview の画面が開いていれば閉じ、なければ command で開く関数を返す。
---@param command string 開くときに実行する Ex コマンド
---@return function toggle キーに割り当てる関数
local function toggle_diffview(command)
    return function()
        if require("diffview.lib").get_current_view() then
            vim.cmd("DiffviewClose")
        else
            vim.cmd(command)
        end
    end
end

return {
    -- File explorer
    {
        "mikavilpas/yazi.nvim",

        version = "*",
        event = "VeryLazy",

        init = function()
            vim.g.loaded_netrwPlugin = 1

            local directory = get_startup_directory()

            if not directory then
                return
            end

            vim.api.nvim_set_current_dir(directory)
            vim.api.nvim_create_autocmd(
                "VimEnter",
                {
                    once = true,
                    callback = replace_current_buffer_with_empty,
                }
            )
        end,

        dependencies = {
            "nvim-lua/plenary.nvim",
        },

        opts = {
            open_for_directories = false,
        },

        keys = {
            {
                "<leader>e",
                "<cmd>Yazi<CR>",
                desc = "ファイルを開く",
            },
            {
                "<leader>E",
                "<cmd>Yazi cwd<CR>",
                desc = "作業ディレクトリを開く",
            },
        },
    },

    -- File tree sidebar
    {
        "nvim-neo-tree/neo-tree.nvim",

        branch = "v3.x",
        lazy = false,

        dependencies = {
            "nvim-lua/plenary.nvim",
            "nvim-tree/nvim-web-devicons",
            "MunifTanjim/nui.nvim",
        },

        init = function()
            if not get_startup_directory() then
                return
            end

            vim.api.nvim_create_autocmd(
                "VimEnter",
                {
                    once = true,
                    callback = function()
                        vim.schedule(function()
                            vim.cmd("Neotree show")
                        end)
                    end,
                }
            )
        end,

        opts = {
            filesystem = {
                follow_current_file = { enabled = true },
                use_libuv_file_watcher = true,
                hijack_netrw_behavior = "disabled",
                filtered_items = {
                    hide_dotfiles = false,
                },
            },
            window = {
                width = 30,
                mappings = {
                    ["<leader>gs"] = {
                        "git_toggle_file_stage",
                        desc = "ファイルを stage / unstage",
                    },
                },
            },
        },

        config = function(_, opts)
            require("neo-tree").setup(opts)

            -- Git の外部操作（gitsigns・lazygit・別のターミナル）でも git 状態を即座に反映する
            local group = vim.api.nvim_create_augroup("NeoTreeGitRefresh", {})
            local refresh = function()
                require("neo-tree.events").fire_event("git_event")
            end

            vim.api.nvim_create_autocmd(
                { "FocusGained", "TermLeave", "TermClose" },
                { group = group, callback = refresh }
            )
            vim.api.nvim_create_autocmd(
                "User",
                { group = group, pattern = "GitSignsUpdate", callback = refresh }
            )
        end,

        keys = {
            {
                "<leader>p",
                "<cmd>Neotree toggle<CR>",
                desc = "ファイルツリーを切り替え",
            },
        },
    },

    -- Floating terminals
    {
        "akinsho/toggleterm.nvim",

        version = "*",
        lazy = false,

        opts = {
            direction = "float",
            close_on_exit = false,
            float_opts = {
                border = "rounded",
                width = function()
                    return math.floor(vim.o.columns * 0.8)
                end,
                height = function()
                    return math.floor(vim.o.lines * 0.8)
                end,
                title_pos = "center",
            },
        },

        config = function(_, opts)
            require("toggleterm").setup(opts)

            local Terminal = require("toggleterm.terminal").Terminal
            local lazygit = Terminal:new({
                cmd = "lazygit",
                direction = "float",
                close_on_exit = true,
                hidden = true,
                display_name = "Lazygit",
                -- Send <Esc> to lazygit at once instead of waiting for <Esc><Esc>.
                on_open = function(term)
                    vim.keymap.set(
                        "t",
                        "<Esc>",
                        "<Esc>",
                        { buffer = term.bufnr, nowait = true }
                    )
                end,
            })

            vim.api.nvim_create_user_command("LazyGit", function()
                lazygit:toggle()
            end, {})

            vim.api.nvim_create_user_command(
                "Shell",
                function(command_opts)
                    local terminal = Terminal:new({
                        cmd = command_opts.args ~= ""
                            and command_opts.args
                            or nil,
                        direction = "float",
                        close_on_exit = false,
                        hidden = true,
                        display_name = "Shell",
                    })

                    terminal:toggle()
                end,
                { nargs = "*", complete = "shellcmd" }
            )
        end,

        keys = {
            {
                "<leader>t",
                "<cmd>ToggleTerm<CR>",
                desc = "ターミナルを開閉",
            },
            {
                "<leader>gg",
                "<cmd>LazyGit<CR>",
                desc = "Lazygitを開く",
            },
        },
    },

    -- Telescope
    {
        "nvim-telescope/telescope.nvim",

        cmd = "Telescope",

        dependencies = {
            "nvim-lua/plenary.nvim",
        },

        keys = {
            {
                "<leader>ff",
                function()
                    require("telescope.builtin")
                        .find_files()
                end,
                desc = "ファイル検索",
            },

            {
                "<leader>fg",
                function()
                    require("telescope.builtin")
                        .live_grep()
                end,
                desc = "全文検索",
            },

            {
                "<leader>fb",
                function()
                    require("telescope.builtin")
                        .buffers()
                end,
                desc = "バッファ一覧",
            },

            {
                "<leader>fh",
                function()
                    require("telescope.builtin")
                        .help_tags()
                end,
                desc = "ヘルプ検索",
            },
        },

        opts = {},
    },

    -- Task runner
    {
        "stevearc/overseer.nvim",

        cmd = {
            "OverseerRun",
            "OverseerShell",
            "OverseerToggle",
            "OverseerTaskAction",
        },

        keys = {
            {
                "<leader>or",
                "<cmd>OverseerRun<CR>",
                desc = "タスクを実行",
            },
            {
                "<leader>os",
                "<cmd>OverseerShell<CR>",
                desc = "シェルコマンドを実行",
            },
            {
                "<leader>ot",
                "<cmd>OverseerToggle<CR>",
                desc = "タスク一覧を切り替え",
            },
        },

        opts = {},
    },

    -- Tree-sitter parsers
    {
        "nvim-treesitter/nvim-treesitter",

        -- The master branch supports only Neovim 0.10/0.11.
        branch = "main",
        build = ":TSUpdate",

        lazy = false,

        config = function()
            require("nvim-treesitter").install({
                "bash",
                "html",
                "json",
                "markdown",
                "markdown_inline",
                "powershell",
                "regex",
                "yaml",
            })

            -- Highlight every filetype that has a parser.
            vim.api.nvim_create_autocmd("FileType", {
                callback = function(args)
                    pcall(vim.treesitter.start, args.buf)
                end,
            })
        end,
    },

    -- Split and join syntax nodes
    {
        "Wansmer/treesj",

        keys = {
            {
                "<leader>j",
                function()
                    require("treesj").toggle()
                end,
                desc = "構文要素を分割・結合",
            },
        },

        dependencies = {
            "nvim-treesitter/nvim-treesitter",
        },

        opts = {
            use_default_keymaps = false,
            max_join_length = 120,
        },
    },

    -- Markdown notebook navigation and WikiLinks
    {
        "jakewvincent/mkdnflow.nvim",

        ft = "markdown",

        opts = {
            links = {
                style = "wiki",
                compact = true,
                create_on_follow_failure = true,
            },
        },
    },

    -- Render Markdown while keeping raw source at conceallevel 0
    {
        "MeanderingProgrammer/render-markdown.nvim",

        ft = "markdown",

        dependencies = {
            "nvim-treesitter/nvim-treesitter",
            "nvim-tree/nvim-web-devicons",
        },

        keys = {
            {
                "<leader>mr",
                "<cmd>RenderMarkdown toggle<CR>",
                ft = "markdown",
                desc = "Markdown表示を切り替え",
            },
        },

        opts = {
            enabled = false,
            win_options = {
                conceallevel = {
                    default = 0,
                    rendered = 3,
                },
            },
        },
    },

    -- Git signs
    {
        "lewis6991/gitsigns.nvim",

        lazy = false,

        keys = {
            {
                "<leader>gs",
                function()
                    require("gitsigns").stage_hunk()
                end,
                desc = "hunk を stage / unstage",
            },
        },

        opts = {
            attach_to_untracked = true,
            watch_gitdir = {
                follow_files = true,
            },
        },
    },

    -- Git diff and file history views
    {
        "sindrets/diffview.nvim",

        cmd = {
            "DiffviewOpen",
            "DiffviewClose",
            "DiffviewFileHistory",
        },

        keys = {
            {
                "<leader>gd",
                toggle_diffview("DiffviewOpen"),
                desc = "差分ビューを開閉",
            },
            {
                "<leader>gh",
                toggle_diffview("DiffviewFileHistory %"),
                desc = "ファイルの履歴を開閉",
            },
            {
                "<leader>gH",
                toggle_diffview("DiffviewFileHistory"),
                desc = "ブランチの履歴を開閉",
            },
        },

        opts = function()
            local actions = require("diffview.actions")

            return {
                hooks = {
                    -- 差分のない行を折りたたまず、ファイル全体を表示する
                    diff_buf_win_enter = function(_, winid)
                        vim.wo[winid].foldenable = false
                    end,
                },
                keymaps = {
                    file_panel = {
                        {
                            "n",
                            "<leader>gs",
                            actions.toggle_stage_entry,
                            { desc = "ファイルを stage / unstage" },
                        },
                    },
                },
            }
        end,
    },
}
