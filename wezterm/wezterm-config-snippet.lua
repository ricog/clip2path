-- WezTerm Configuration Snippet for clip2path
-- Add this to your ~/.wezterm.lua file in the config.keys table

-- Custom paste handler for images from clipboard
{
	key = "v",
	mods = "CTRL|SHIFT",
	action = wezterm.action_callback(function(window, pane)
		-- Try to extract image from clipboard and save to file
		local success, stdout, stderr = wezterm.run_child_process({
			os.getenv("HOME") .. "/bin/clip2path",
		})

		if success then
			-- If clip2path succeeded, send the file path followed by a space
			pane:send_text(stdout .. " ")
		else
			-- If no image in clipboard, perform normal paste
			window:perform_action(act.PasteFrom("Clipboard"), pane)
		end
	end),
},

-- IMPORTANT: This assumes you already have the following at the top of your config:
-- local wezterm = require 'wezterm'
-- local act = wezterm.action
-- local config = {}
-- if wezterm.config_builder then
--   config = wezterm.config_builder()
-- end

-- And this snippet should be added inside your config.keys = { ... } table

-- Full example context:
-- config.keys = {
--     -- Your other keybindings here...
--
--     -- Add the clip2path snippet here
--     {
--         key = "v",
--         mods = "CTRL|SHIFT",
--         action = wezterm.action_callback(function(window, pane)
--             local success, stdout, stderr = wezterm.run_child_process({
--                 os.getenv("HOME") .. "/bin/clip2path",
--             })
--             if success then
--                 pane:send_text(stdout .. " ")
--             else
--                 window:perform_action(act.PasteFrom("Clipboard"), pane)
--             end
--         end),
--     },
-- }
