vim.pack.add({
    "https://github.com/zbirenbaum/copilot.lua",
    "https://github.com/NickvanDyke/opencode.nvim",
})

-- TODO: sign up hook and add instructions to copilot.lua? No login hook better
require("copilot").setup({
    panel = { enabled = false },
    suggestion = {
        auto_trigger = false,
        hide_during_completion = false,
        debounce = 0,
        keymap = { accept = "<C-d>" },
    },
    filetypes = {
        ["*"] = true,
    },
})

vim.o.autoread = true

local opencode_cmd = "opencode"
local opencode_term = { win = { position = "float", enter = true } }

vim.g.opencode_opts = {
    events = {
        permissions = { enabled = false },
    },
    server = {
        start = function()
            require("snacks.terminal").open(opencode_cmd, opencode_term)
        end,
    },
}

vim.keymap.set({ "n", "x" }, "<leader>ap", function()
    require("opencode").select()
end, { desc = "Execute opencode action…" })
vim.keymap.set({ "n", "x" }, "<leader>ad", function()
    require("opencode").ask("@diagnostics: ")
end, { desc = "Ask opencode about diagnostics" })
vim.keymap.set({ "n", "x" }, "<leader>ao", function()
    require("opencode").ask("@this: ")
end, { desc = "Ask opencode about this" })
vim.keymap.set({ "n", "t" }, "<c-a>", function()
    require("snacks.terminal").toggle(opencode_cmd, opencode_term)
end, { desc = "Toggle opencode" })
