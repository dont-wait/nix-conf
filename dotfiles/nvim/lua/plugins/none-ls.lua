local function add_crate(crate, root)
    if vim.fn.executable("cargo") == 0 then
        vim.notify("Cargo not found. Start Neovim inside nix develop.", vim.log.levels.ERROR)
        return
    end
    vim.system({ "cargo", "add", crate }, { cwd = root, text = true }, vim.schedule_wrap(function(result)
        if result.code ~= 0 then
            vim.notify(result.stderr, vim.log.levels.ERROR)
            return
        end
        vim.cmd.checktime()
        vim.notify("Added " .. crate .. " to Cargo.toml")
    end))
end

local function rust_actions(params)
    local root = vim.fs.root(params.bufnr, "Cargo.toml")
    if not root then
        return {}
    end

    local actions, seen = {}, {}
    for _, diagnostic in ipairs(vim.diagnostic.get(params.bufnr, { lnum = params.range.row - 1 })) do
        local msg = diagnostic.message
        local crate = msg:match("`cargo add ([%w_][%w_%-]*)`")
            or msg:match("cannot find module or crate `([%w_]+)`")
            or msg:match("use of unresolved module or unlinked crate `([%w_]+)`")
        if crate and not seen[crate] then
            seen[crate] = true
            table.insert(actions, {
                title = "cargo add " .. crate,
                action = function() add_crate(crate, root) end,
            })
        end
    end
    return actions
end

return {
    "nvimtools/none-ls.nvim",
    config = function()
        local null_ls = require("null-ls")
        null_ls.setup({
            sources = {
                null_ls.builtins.formatting.stylua,
                null_ls.builtins.formatting.prettier,
                null_ls.builtins.formatting.black,
                null_ls.builtins.formatting.isort,
                null_ls.builtins.formatting.pint.with({
                    prefer_local = "vendor/bin",
                }),
                -- null_ls.builtins.diagnostics.mypy,
                -- null_ls.builtins.diagnostics.ruff,
                null_ls.builtins.formatting.gofumpt,
                null_ls.builtins.code_actions.impl,
                {
                    name = "cargo_add",
                    method = null_ls.methods.CODE_ACTION,
                    filetypes = { "rust" },
                    generator = { fn = rust_actions },
                },
                null_ls.builtins.formatting.asmfmt,
                null_ls.builtins.formatting.csharpier,
                -- null_ls.builtins.formatting.google_java_format,
                null_ls.builtins.formatting.sql_formatter,
                null_ls.builtins.formatting.xmllint.with({
                    filetypes = { "xml" },
                    extra_args = { "--format" },
                }),
            },
        })
        vim.keymap.set("n", "<leader>gf", vim.lsp.buf.format, {})
    end,
}
