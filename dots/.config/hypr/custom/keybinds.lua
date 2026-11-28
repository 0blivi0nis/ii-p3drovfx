-- Your own keybinds. This file loads after hyprland/keybinds.lua and survives updates.
--
-- hl.bind is additive: a bind on a key the stock file already uses fires alongside the stock
-- one. To replace a stock bind, hl.unbind its key first.
-- A "--##! Name" heading with the same name as a stock section adds these binds to it in the
-- cheatsheet; only binds with a description are listed.

--##! User
hl.bind("CTRL + SUPER + Slash", hl.dsp.exec_cmd("xdg-open ~/.config/quickshell/config.json"), { description = "Edit shell config" })
