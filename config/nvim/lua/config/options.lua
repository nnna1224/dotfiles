vim.cmd("syntax enable")

if vim.fn.has("win32") == 1 then
    vim.opt.shell = vim.fn.executable("pwsh") == 1
        and "pwsh"
        or "powershell"
    vim.opt.shellcmdflag = table.concat({
        "-NoLogo",
        "-NonInteractive",
        "-ExecutionPolicy RemoteSigned",
        "-Command",
        "[Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.UTF8Encoding]::new();",
        "$PSDefaultParameterValues['Out-File:Encoding']='utf8';",
        "if (Test-Path variable:PSStyle) { $PSStyle.OutputRendering='plaintext' };",
    }, " ")
    vim.opt.shellredir = '2>&1 | %{ "$_" } | Out-File %s; exit $LastExitCode'
    vim.opt.shellpipe = '2>&1 | %{ "$_" } | Tee-Object %s; exit $LastExitCode'
    vim.opt.shellquote = ""
    vim.opt.shellxquote = ""
elseif vim.fn.executable("zsh") == 1 then
    vim.opt.shell = vim.fn.exepath("zsh")
end

vim.opt.clipboard = "unnamedplus"

vim.opt.visualbell = false
vim.opt.errorbells = false

vim.opt.backup = false
vim.opt.swapfile = false

vim.opt.autoread = true
vim.opt.hidden = true

vim.opt.number = true
vim.opt.relativenumber = true

vim.opt.showcmd = false
vim.opt.showmatch = true
vim.opt.laststatus = 2

vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.smartindent = true
vim.opt.autoindent = true

vim.opt.wildmode = { "list", "longest" }

vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.incsearch = true
vim.opt.wrapscan = true
vim.opt.hlsearch = true

vim.opt.mouse = "a"
vim.opt.confirm = true

vim.opt.splitright = true

vim.opt.signcolumn = "yes"

vim.opt.termguicolors = true

vim.diagnostic.config({
    virtual_text = false,
})
