-- Language servers, using Neovim's built-in client. The servers themselves are
-- installed by install.sh; one that is missing is skipped without an error.
local servers = {
    lua_ls = {
        cmd = { "lua-language-server" },
        filetypes = { "lua" },
        root_markers = { ".luarc.json", ".git" },
        settings = { Lua = { diagnostics = { globals = { "vim", "hl" } } } },
    },
    rust_analyzer = {
        cmd = { "rust-analyzer" },
        filetypes = { "rust" },
        root_markers = { "Cargo.toml" },
    },
    pyright = {
        cmd = { "pyright-langserver", "--stdio" },
        filetypes = { "python" },
        root_markers = { "pyproject.toml", "setup.py", "requirements.txt", ".git" },
    },
    ts_ls = {
        cmd = { "typescript-language-server", "--stdio" },
        filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
        root_markers = { "tsconfig.json", "package.json" },
    },
    gopls = {
        cmd = { "gopls" },
        filetypes = { "go", "gomod" },
        root_markers = { "go.mod" },
    },
    zls = {
        cmd = { "zls" },
        filetypes = { "zig" },
        root_markers = { "build.zig" },
    },
    bashls = {
        cmd = { "bash-language-server", "start" },
        filetypes = { "sh", "bash" },
    },
}

for name, config in pairs(servers) do
    if vim.fn.executable(config.cmd[1]) == 1 then
        vim.lsp.config(name, config)
        vim.lsp.enable(name)
    end
end

vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("archas_lsp", {}),
    callback = function(event)
        local client = vim.lsp.get_client_by_id(event.data.client_id)
        if client and client:supports_method("textDocument/completion") then
            vim.lsp.completion.enable(true, client.id, event.buf, { autotrigger = true })
        end

        -- Built in already: K hover, grn rename, gra code action, grr references, gri implementation.
        local function map(keys, action, description)
            vim.keymap.set("n", keys, action, { buffer = event.buf, desc = description })
        end
        map("gd", vim.lsp.buf.definition, "Go to definition")
        map("<leader>f", vim.lsp.buf.format, "Format file")
        map("<leader>vd", vim.diagnostic.open_float, "Show problem under cursor")
        map("<leader>vws", vim.lsp.buf.workspace_symbol, "Search symbols in project")
    end,
})

vim.opt.completeopt = { "menuone", "noselect", "popup" }
vim.diagnostic.config({ virtual_text = true })
