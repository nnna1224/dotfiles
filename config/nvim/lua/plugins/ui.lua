return {
    -- Colorscheme
    {
        "catppuccin/nvim",
        name = "catppuccin",

        lazy = false,
        priority = 1000,

        opts = {
            flavour = "mocha",
            transparent_background = true,
            integrations = {
                indent_blankline = {
                    enabled = true,
                },
                which_key = true,
            },
        },

        config = function(_, opts)
            require("catppuccin").setup(opts)

            vim.cmd.colorscheme("catppuccin")

            vim.cmd('highlight LineNr guifg=#707070')
            vim.cmd('highlight Pmenu guibg=#303030')
        end,
    },

    -- Statusline
    {
        "nvim-lualine/lualine.nvim",

        event = "VeryLazy",

        dependencies = {
            "nvim-tree/nvim-web-devicons",
        },

        opts = {
            options = {
                theme = "auto",
                -- ウィンドウごとに分けず、画面下部に 1 本だけ表示する
                globalstatus = true,
            },
        },
    },

    -- Buffer tabs
    {
        "akinsho/bufferline.nvim",

        event = "VeryLazy",

        dependencies = {
            "nvim-tree/nvim-web-devicons",
        },

        keys = {
            {
                "<M-h>",
                "<cmd>BufferLineCyclePrev<CR>",
                desc = "前のバッファ",
            },
            {
                "<M-l>",
                "<cmd>BufferLineCycleNext<CR>",
                desc = "次のバッファ",
            },
        },

        opts = {
            options = {
                diagnostics = "nvim_lsp",
                -- ファイルツリーの上にはバッファを表示しない
                offsets = {
                    {
                        filetype = "neo-tree",
                        text = "",
                        separator = true,
                    },
                },
            },
        },
    },

    -- Discoverable key bindings
    {
        "folke/which-key.nvim",

        event = "VeryLazy",

        opts = {
            preset = "modern",
            delay = 150,
            expand = 1,
            triggers = {
                { "<leader>", mode = { "n", "v" } },
            },
            layout = {
                width = {
                    min = 28,
                    max = 48,
                },
                spacing = 4,
            },
            win = {
                border = "rounded",
                padding = { 1, 2 },
                title = " キーマップ ",
                title_pos = "center",
            },
            icons = {
                separator = "→",
                group = "＋",
            },
            spec = {
                { "<leader>f", group = "検索" },
                { "<leader>g", group = "Git" },
                { "<leader>m", group = "Markdown" },
                { "<leader>n", group = "通知" },
                { "<leader>o", group = "タスク" },
            },
        },
    },

    -- Indent guides and current scope
    {
        "lukas-reineke/indent-blankline.nvim",

        main = "ibl",
        event = {
            "BufReadPost",
            "BufNewFile",
        },

        opts = {
            indent = {
                char = "│",
            },
            scope = {
                enabled = true,
                char = "│",
                show_start = false,
                show_end = false,
            },
        },
    },

    -- Command line and message UI
    {
        "folke/noice.nvim",

        event = "VeryLazy",

        dependencies = {
            "MunifTanjim/nui.nvim",
            {
                "rcarriga/nvim-notify",
                opts = {
                    background_colour = "#1e1e2e",
                },
            },
        },

        keys = {
            {
                "<leader>nh",
                "<cmd>Noice history<CR>",
                desc = "通知履歴",
            },
            {
                "<leader>nd",
                "<cmd>Noice dismiss<CR>",
                desc = "通知を閉じる",
            },
        },

        opts = {
            cmdline = {
                format = {
                    shell = {
                        pattern = "^:%s*Shell%s+",
                        icon = "$",
                        lang = "powershell",
                        title = "Shell",
                    },
                },
            },

            presets = {
                bottom_search = true,
                command_palette = true,
                long_message_to_split = true,
                lsp_doc_border = true,
            },
        },
    },

    -- Minimap（ファイル全体のどこに Git の差分・診断があるかを示す）
    {
        "Isrothy/neominimap.nvim",

        lazy = false,

        keys = {
            {
                "<leader>M",
                "<cmd>Neominimap Toggle<CR>",
                desc = "ミニマップの表示切替",
            },
        },

        init = function()
            vim.g.neominimap = {
                -- 本文に重ならないよう、浮動窓ではなく分割した窓に表示する
                layout = "split",
                split = {
                    minimap_width = 10,
                    fix_width = true,
                    close_if_last_window = true,
                },
                -- ミニマップ上の位置を、ファイル全体に対する割合で決める
                current_line_position = "percent",
            }
        end,
    },
}
