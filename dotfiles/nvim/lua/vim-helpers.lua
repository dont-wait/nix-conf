-- all vim helper functions here

vim.keymap.set("n", "<leader>ce", function()
	local diagnostics = vim.diagnostic.get(0, { lnum = vim.fn.line(".") - 1 })
	if #diagnostics > 0 then
		local message = diagnostics[1].message
		vim.fn.setreg("+", message)
		print("Copied diagnostic: " .. message)
	else
		print("No diagnostic at cursor")
	end
end, { noremap = true, silent = true })

-- go to errors in a file :/
local next_error, previous_error = require("repeat-motion").pair(vim.diagnostic.goto_next, vim.diagnostic.goto_prev)
vim.keymap.set("n", "<leader>ne", next_error) -- next err
vim.keymap.set("n", "<leader>pe", previous_error) -- previous err
vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float)
-- copy current file path (absolute) into clipboard
vim.keymap.set("n", "<leader>cp", function()
	local filepath = vim.fn.expand("%:p")
	vim.fn.setreg("+", filepath) -- Copy to Neovim clipboard
	vim.fn.system("echo '" .. filepath .. "' | pbcopy") -- Copy to macOS clipboard
	print("Copied: " .. filepath)
end, { desc = "Copy absolute path to clipboard" })

-- open the current file in browser
vim.keymap.set("n", "<leader>ob", function()
	local file_path = vim.fn.expand("%:p") -- get the current file path
	if file_path == "" then
		print("No file to open")
		return
	end

	local browser = vim.env.BROWSER
	if browser and browser ~= "" then
		vim.fn.jobstart({ browser, file_path }, { detach = true })
		return
	end

	if vim.fn.has("mac") == 1 then
		local firefox_installed = vim.fn.system("which /Applications/Firefox.app/Contents/MacOS/firefox")
		if firefox_installed == "" then
			vim.fn.jobstart({ "open", "-a", "Google Chrome", file_path }, { detach = true })
		else
			vim.fn.jobstart({ "open", "-a", "Firefox", file_path }, { detach = true })
		end
	elseif vim.fn.executable("brave") == 1 then
		vim.fn.jobstart({ "brave", file_path }, { detach = true })
	elseif vim.fn.executable("firefox") == 1 then
		vim.fn.jobstart({ "firefox", file_path }, { detach = true })
	else
		vim.fn.jobstart({ "xdg-open", file_path }, { detach = true })
	end
end, { desc = "Open current file in browser" })

-- set language based on vim mode
-- requires macism https://github.com/laishulu/macism
-- recommend installing it by brew
local sysname = vim.loop.os_uname().sysname
local is_mac = sysname == "Darwin"
local is_linux = sysname == "Linux"

if is_mac then
	local english_layout = "com.apple.keylayout.ABC"
	local last_insert_layout = english_layout

	local function get_current_layout()
		local f = io.popen("macism")
		local layout = nil
		if f ~= nil then
			layout = f:read("*all"):gsub("\n", "")
			f:close()
		end
		print(layout)
		return layout
	end

	vim.api.nvim_create_autocmd("InsertLeave", {
		callback = function()
			last_insert_layout = get_current_layout()
			os.execute("macism " .. english_layout)
		end,
	})

	-- vim.api.nvim_create_autocmd({ "CmdlineEnter" }, {
	-- 	callback = function()
	-- 		os.execute("macism " .. english_layout)
	-- 	end,
	-- })

	vim.api.nvim_create_autocmd("InsertEnter", {
		callback = function()
			os.execute("macism " .. last_insert_layout)
		end,
	})

	vim.api.nvim_create_autocmd("FocusGained", {
		callback = function()
			if vim.fn.mode() == "i" then
				os.execute("macism " .. last_insert_layout)
			else
				os.execute("macism " .. english_layout)
			end
		end,
	})
elseif is_linux then
	local last_layout = "keyboard-us" -- English is default

	local function get_fcitx_layout()
		local f = io.popen("fcitx5-remote -n")
		if f ~= nil then
			local result = f:read("*all")
			f:close()
			if result then
				return result:gsub("%s+", "")
			end
		end
		return "keyboard-us" -- fallback English
	end

	local function set_fcitx_layout(layout)
		os.execute("fcitx5-remote -s " .. layout)
	end

	vim.api.nvim_create_autocmd("InsertLeave", {
		callback = function()
			last_layout = get_fcitx_layout()
			set_fcitx_layout("keyboard-us") -- change to English
		end,
	})

	vim.api.nvim_create_autocmd("InsertEnter", {
		callback = function()
			set_fcitx_layout(last_layout)
		end,
	})

	vim.api.nvim_create_autocmd("FocusGained", {
		callback = function()
			if vim.fn.mode() == "i" then
				set_fcitx_layout(last_layout)
			else
				set_fcitx_layout("keyboard-us")
			end
		end,
	})
end

-- Show folder/dir structure
vim.api.nvim_create_user_command("ShowTree", function()
	local buf = vim.api.nvim_create_buf(false, true)
	local editor_width = vim.o.columns
	local editor_height = vim.o.lines
	local width = math.floor(editor_width * 0.6)
	local height = math.floor(editor_height * 0.9)

	local row = math.floor((editor_height - height) / 2)
	local col = math.floor((editor_width - width) / 2)
	local opts = {
		relative = "editor",
		width = width,
		height = height,
		row = row,
		col = col,
		border = "rounded",
		style = "minimal",
	}

	local win = vim.api.nvim_open_win(buf, true, opts)
	local job_id = vim.fn.jobstart(
		{ "bash", "-c", [[tree -L 10 -I "bin|obj|debug|target|__pycache__|node_modules|.git"]] },
		{
			stdout_buffered = true,
			stderr_buffered = true,
			on_stdout = function(_, data)
				if data then
					for _, line in ipairs(data) do
						vim.api.nvim_buf_set_lines(buf, -1, -1, true, { line })
					end
				end
			end,
			on_stderr = function(_, data)
				if data then
					for _, line in ipairs(data) do
						if line ~= "" then
							vim.api.nvim_buf_set_lines(buf, -1, -1, true, { "[ERR] " .. line })
						end
					end
				end
			end,
			on_exit = function()
				-- vim.api.nvim_win_close(win, true)
			end,
		}
	)
	print("Job ID: " .. job_id)
end, {})

vim.keymap.set("n", "<leader>vt", ":ShowTree<CR>", { desc = "Show directory tree in floating window" })
