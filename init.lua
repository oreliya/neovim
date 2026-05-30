-- ============================================================================
-- 1. Core Editor Options
-- ============================================================================
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Make cursor more visible
vim.opt.guicursor = "n-v-i-c:block-Cursor"

-- I don't really like this numbering thing
vim.o.number = false
vim.o.relativenumber = false

-- Allows for searching docker to find Docker and docker but Docker to only find Docker
vim.o.ignorecase = true
vim.o.smartcase = true

vim.o.updatetime = 250
vim.o.timeoutlen = 300

vim.o.splitright = true
vim.o.splitbelow = true

vim.o.termguicolors = true

vim.o.scrolloff = 15
vim.o.cursorline = false

vim.o.showmode = false
vim.o.clipboard = "unnamedplus"

-- ============================================================================
-- 2. Neovim 0.12+ Native vim.pack API
-- ============================================================================
vim.pack.add({
	"https://github.com/catppuccin/nvim",
	"https://github.com/echasnovski/mini.nvim",
	"https://github.com/tpope/vim-surround.git",
	"https://github.com/stevearc/oil.nvim",
	"https://github.com/tpope/vim-fugitive",
	"https://github.com/chrisgrieser/nvim-spider",
	"https://github.com/neovim/nvim-lspconfig",
	"https://github.com/nvim-treesitter/nvim-treesitter",
	"https://git.disroot.org/andyg/leap.nvim",
})

require('nvim-treesitter').install { 'python', 'cpp' }

-- ============================================================================
-- LSP config
-- ============================================================================

vim.lsp.enable({
	"lua_ls", "ty", "clangd"
})

-- ============================================================================
-- 3. Theme & Highlighting (The "Paper" Aesthetic)
-- ============================================================================
-- vim.o.syntax = "off"
-- vim.cmd("syntax off")
-- vim.cmd("hi clear")

-- Ensure mini.surround is loaded via the pack system
local mini_surround = require('mini.surround')

mini_surround.setup({
	-- Custom mappings to avoid conflict with Leap
	mappings = {

	},
})

vim.keymap.set({ 'n', 'x', 'o' }, 's', '<Plug>(leap)')
vim.keymap.set({ 'n' },           'S', '<Plug>(leap-from-window)')
-- require('leap').opts.highlight_unlabeled_phase_one_targets = true
-- require('leap').opts.on_beacons = function(targets)
	--   for _, t in ipairs(targets) do
	--     if not t.label and not t.beacon and t.chars and t.is_previewable ~= false then
	--       t.beacon = { 0, { virt_text = { { table.concat(t.chars), 'LeapMatch' } } }, }
	--     end
	--   end
	-- end


	-- ============================================================================ 
	-- Colorscheme configuration: quiet with bg = #000000 fg = #d7d7d7
	-- ============================================================================ 

	vim.o.background = "light"
	-- vim.cmd("colorscheme catppuccin")
	-- automatically shifts the background color for #d7d7d7.
	-- If in a dim-lit room, we can shift this to #c8c8c8 or #b7b7b7, whatever I choose
	-- I light neutral grays, meaning we should opt for #xyxyxy colors
	-- To change the color we can type the command :hi Normal guibg=#xyxyxy

	-- Define the initial gray level (e.g., 215 corresponds to #D7D7D7 and 200 for #c8c8c8)
	-- 0 is pure black (#000000), 255 is pure white (#FFFFFF)
	local current_gray = 200

	-- Function to update the background color dynamically
	local function update_gray_background()
		-- Convert the decimal number to its 2-digit hex string (e.g., 215 -> "d7")
		local hex_byte = string.format("%02x", current_gray)
		local hex_color = "#" .. hex_byte .. hex_byte .. hex_byte

		-- Apply it directly to the Normal highlight group
		vim.api.nvim_set_hl(0, "Normal", { fg = "#000000", bg = hex_color })
	end

	-- Create user commands so you can change it on the fly
	vim.api.nvim_create_user_command("GrayBrighter", function()
		current_gray = math.min(255, current_gray + 5) -- Steps up by ~2% brightness
		update_gray_background()
	end, {})

	vim.api.nvim_create_user_command("GrayDarker", function()
		current_gray = math.max(100, current_gray - 5) -- Steps down, bottoms out at a soft dark gray
		update_gray_background()
	end, {})


	-- ----------Temporary commands (conflict with neovim commands and my oil shortcut)------------ 
	-- Map F1 to decrease brightness (Normal mode)
	-- vim.keymap.set("n", "-", "<cmd>GrayDarker<CR>", { silent = true, desc = "Make background darker gray" })

	-- Map F2 to increase brightness (Normal mode)
	-- vim.keymap.set("n", "+", "<cmd>GrayBrighter<CR>", { silent = true, desc = "Make background brighter gray" })
	-- ------------------------- 

	-- Hook into quiet theme setup
	 vim.api.nvim_create_autocmd("ColorScheme", {
	 	pattern = "quiet",
	 	callback = function()
	 		update_gray_background()
	 	end,
	 })

	-- ============================================================================
	-- 4. Spider.nvim Initialization
	-- ============================================================================
	vim.keymap.set({ "n", "o", "x" }, "w", "<cmd>lua require('spider').motion('w')<CR>", { desc = "Spider-w" })
	vim.keymap.set({ "n", "o", "x" }, "e", "<cmd>lua require('spider').motion('e')<CR>", { desc = "Spider-e" })
	vim.keymap.set({ "n", "o", "x" }, "b", "<cmd>lua require('spider').motion('b')<CR>", { desc = "Spider-b" })
	vim.keymap.set({ "n", "o", "x" }, "ge", "<cmd>lua require('spider').motion('ge')<CR>", { desc = "Spider-ge" })

	-- ============================================================================
	-- 5. Mini Ecosystem Initialization
	-- ============================================================================
	require("mini.icons").setup()
	MiniIcons.mock_nvim_web_devicons()

	-- Removed mini.tabline setup to get rid of the buffer line at the top
	require("mini.statusline").setup()
	require("mini.pairs").setup()
	require("mini.comment").setup()
	require("mini.surround").setup()
	require("mini.operators").setup()
	require("mini.ai").setup({ n_lines = 500 })

	-- Initialize Mini.Pick
	local pick = require("mini.pick")
	pick.setup({
		window = { config = { border = "solid" } },
	})

	vim.keymap.set("n", "<leader>ff", pick.builtin.files, { desc = "Find Files" })
	vim.keymap.set("n", "<leader>fg", pick.builtin.grep_live, { desc = "Live Grep" })
	vim.keymap.set("n", "<leader>fb", pick.builtin.buffers, { desc = "Find Buffers" })
	vim.keymap.set("n", "<leader>fh", pick.builtin.help, { desc = "Find Help" })

	-- ============================================================================
	-- 6. Mini.Clue Initialization
	-- ============================================================================
	local miniclue = require("mini.clue")
	miniclue.setup({
		triggers = {
			{ mode = "n", keys = "<Leader>" },
			{ mode = "x", keys = "<Leader>" },
			{ mode = "n", keys = "g" },
			{ mode = "x", keys = "g" },
			{ mode = "n", keys = "z" },
			{ mode = "x", keys = "z" },
			{ mode = "n", keys = "[" },
			{ mode = "n", keys = "]" },
			{ mode = "n", keys = '"' },
			{ mode = "x", keys = '"' },
			{ mode = "n", keys = "'" },
			{ mode = "n", keys = "`" },
			{ mode = "n", keys = "<C-w>" },
		},
		clues = {
			{ mode = "n", keys = "<Leader>f", desc = "+Find" },
			{ mode = "n", keys = "<Leader>g", desc = "+Git" },
			miniclue.gen_clues.g(),
			miniclue.gen_clues.z(),
			miniclue.gen_clues.windows(),
			miniclue.gen_clues.marks(),
			miniclue.gen_clues.registers(),
		},
		window = { config = { border = "solid" } },
	})

	-- ============================================================================
	-- 7. Oil & Fugitive Initialization
	-- ============================================================================
	require("oil").setup({
		default_file_explorer = true,
		view_options = { show_hidden = true },
	})

	vim.keymap.set("n", "-", "<cmd>Oil<cr>", { desc = "Open parent directory" })
	vim.keymap.set("n", "<leader>gs", vim.cmd.Git, { desc = "Fugitive Git Status" })

	-- ============================================================================
	-- 8. Quickfix Ergonomics
	-- ============================================================================

vim.pack.add({"https://github.com/stevearc/quicker.nvim",
"https://github.com/kevinhwang91/nvim-bqf"
})


require'bqf'.setup()

vim.keymap.set("n", "<leader>q", function()
  require("quicker").toggle()
end, {
  desc = "Toggle quickfix",
})
vim.keymap.set("n", "<leader>l", function()
  require("quicker").toggle({ loclist = true })
end, {
  desc = "Toggle loclist",
})
require("quicker").setup({
  keys = {
    {
      ">",
      function()
        require("quicker").expand({ before = 2, after = 2, add_to_existing = true })
      end,
      desc = "Expand quickfix context",
    },
    {
      "<",
      function()
        require("quicker").collapse()
      end,
      desc = "Collapse quickfix context",
    },
  },
})

	vim.keymap.set("n", "[q", "<cmd>cprev<cr>", { desc = "Previous Quickfix" })
	vim.keymap.set("n", "]q", "<cmd>cnext<cr>", { desc = "Next Quickfix" })


	-- ============================================================================
	-- Folding & UFO
	-- ============================================================================

vim.pack.add({"https://github.com/kevinhwang91/promise-async","https://github.com/kevinhwang91/nvim-ufo"})
-- 1. Use Treesitter for expression-based folding
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.o.foldcolumn = '1' -- '0' is not bad
vim.o.foldlevel = 99 -- Using ufo provider need a large value, feel free to decrease the value
vim.o.foldlevelstart = 99
vim.o.foldenable = true

-- Using ufo provider need remap `zR` and `zM`. If Neovim is 0.6.1, remap yourself
vim.keymap.set('n', 'zR', require('ufo').openAllFolds)
vim.keymap.set('n', 'zM', require('ufo').closeAllFolds)

require('ufo').setup({
    provider_selector = function(bufnr, filetype, buftype)
        return {'treesitter', 'indent'}
    end
})

vim.o.fdo = "all"



-- ---------------------------------------------------------------------- --
-- Python DAP Configuration (Using debugpy)
-- ---------------------------------------------------------------------- --
vim.pack.add({
	"https://github.com/mfussenegger/nvim-dap-python",
	"https://github.com/mfussenegger/nvim-dap",
	"https://github.com/thehamsta/nvim-dap-virtual-text",
	"https://github.com/igorlfs/nvim-dap-view",
})

local dap = require("dap")
local dap_python = require'dap-python'
dap_python.setup("uv")
dap_python.test_runner = 'pytest'

dap.set_exception_breakpoints({"uncaught"})

-- dap.listeners.after.event_initialized["dap-config"] = function()
--   dap.set_exception_breakpoints({"Unhandled"}) -- can also add 'raised' but this would add many expections
-- end
--
-- Normal mode keymaps
vim.keymap.set('n', '<leader>dm', function() require('dap-python').test_method({ config = { justMyCode = false }}) end, { desc = "Debug Method" })
vim.keymap.set('n', '<leader>dl', function() require('dap-python').test_class({ config = { justMyCode = false }}) end, { desc = "Debug Class" })

-- Visual mode keymap to debug a selection
vim.keymap.set('v', '<leader>ds', function() require('dap-python').debug_selection() end, { desc = "Debug Selection" })

-- ---------------------------------------------------------------------- --
-- C++ DAP Configuration (Using lldb-dap or codelldb)
-- ---------------------------------------------------------------------- --
dap.adapters.lldb = {
  type = "executable",
  command = "lldb-dap", -- Ensure lldb-dap/llvm toolchain is in your $PATH
  name = "lldb",
}

dap.configurations.cpp = {
  {
    name = "DAP: Launch C++ Binary",
    -- TODO: Change this to gdb instead
    type = "lldb",
    request = "launch",
    program = function()
      return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
    end,
    cwd = "${workspaceFolder}",
    stopOnEntry = false,
    args = {},
  },
}

-- Mirror configuration profiles for standard C variants
dap.configurations.c = dap.configurations.cpp


-- --- Raw Debugger Controls (Pure nvim-dap Focus) ---
vim.keymap.set("n", "<leader>db", function() require("dap").toggle_breakpoint() end, { desc = "DAP: Toggle Breakpoint" })
vim.keymap.set("n", "<leader>dc", function() require("dap").continue() end, { desc = "DAP: Continue / Start" })
vim.keymap.set("n", "<leader>do", function() require("dap").step_over() end, { desc = "DAP: Step Over" })
vim.keymap.set("n", "<leader>di", function() require("dap").step_into() end, { desc = "DAP: Step Into" })
vim.keymap.set("n", "<leader>dt", "<cmd>DapViewToggle<cr>", {desc = "DAP View Toggle"})
vim.keymap.set("n", "<leader>dw", "<cmd>DapViewWatch<cr>", { desc = "Dap View Watch" })



-- ====================================================
-- Overseer.nvim
-- ====================================================
vim.pack.add({"https://github.com/stevearc/overseer.nvim"})
require("overseer").setup()
