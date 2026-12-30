local cheatsheet = require("config.cheatsheet")

-- { keys, description, category, search keywords }
local entries = {
	-- Navigation
	{ "Space", "Disabled in filesystem source", "Custom", "disabled none" },
	{ "Backspace", "Go to parent directory", "Navigation", "navigate up parent" },
	{ ".", "Set current directory as root", "Navigation", "set root directory" },
	{ "<", "Switch to previous source", "Navigation", "previous source" },
	{ ">", "Switch to next source", "Navigation", "next source" },
	{ "[g", "Jump to previous Git-modified file", "Navigation", "previous git modified" },
	{ "]g", "Jump to next Git-modified file", "Navigation", "next git modified" },
	{ "<C-s>", "Quick jump using node labels", "Navigation", "quick jump label" },
	{ "<Tab>", "Select / deselect current node", "Navigation", "select node selection" },
	{ "<C-S-i>", "Invert node selection", "Navigation", "invert selection" },
	{ "<C-;>", "Clear node selection", "Navigation", "clear selection" },

	-- Open and layout
	{ "Enter", "Open file / expand directory", "Open", "open file directory" },
	{ "<2-LeftMouse>", "Open with double-click", "Open", "mouse double click" },
	{ "s", "Open in vertical split", "Open", "open vsplit vertical" },
	{ "S", "Open in horizontal split", "Open", "open split horizontal" },
	{ "t", "Open in a new tab", "Open", "open tab tabnew" },
	{ "w", "Pick a window and open", "Open", "window picker" },

	-- File operations
	{ "a", "Create file (append / to create a directory)", "Files", "add create file directory" },
	{ "A", "Create directory", "Files", "add directory folder" },
	{ "d", "Delete file / directory", "Files", "delete remove" },
	{ "T", "Move to trash", "Files", "trash recycle" },
	{ "u", "Undo trash operation", "Files", "undo trash" },
	{ "U", "Restore from trash", "Files", "restore trash" },
	{ "r", "Rename", "Files", "rename" },
	{ "b", "Rename basename only", "Files", "rename basename" },
	{ "i", "Show file details", "Files", "show file details info" },
	{ "c", "Copy to specified path", "Files", "copy destination" },
	{ "m", "Move to specified path", "Files", "move destination" },

	-- Clipboard
	{ "y", "Copy to Neo-tree clipboard", "Clipboard", "copy clipboard yank" },
	{ "x", "Cut to Neo-tree clipboard", "Clipboard", "cut clipboard" },
	{ "p", "Paste from clipboard", "Clipboard", "paste clipboard" },
	{ "<C-r>", "Clear Neo-tree clipboard", "Clipboard", "clear clipboard" },

	-- Tree state
	{ "h", "Expand / collapse current directory", "Navigation", "toggle node expand collapse" },
	{ "C", "Collapse current node", "Navigation", "close node collapse" },
	{ "z", "Collapse all directories", "Navigation", "close all nodes" },
	{ "Z", "Expand all directories (custom mapping)", "Custom", "expand all nodes" },
	{ "R", "Refresh file tree", "Navigation", "refresh rescan" },
	{ "H", "Toggle hidden files", "Navigation", "toggle hidden dotfiles" },
	{ "e", "Toggle automatic window width", "Other", "toggle auto expand width" },

	-- Search and filter
	{ "/", "Fuzzy-search files and directories recursively", "Filter", "fuzzy finder search" },
	{ "D", "Search directories recursively", "Filter", "fuzzy finder directory" },
	{ "#", "Sort by fuzzy match score", "Filter", "fuzzy sorter" },
	{ "f", "Enter a filter and press Enter to apply", "Filter", "filter on submit" },
	{ "<C-x>", "Clear current filter", "Filter", "clear filter" },

	-- Order by
	{ "o", "Show sorting options (Order by)", "Order", "order sort help prefix" },
	{ "oc", "Sort by creation time", "Order", "order created" },
	{ "od", "Sort by diagnostic severity", "Order", "order diagnostics" },
	{ "og", "Sort by Git status", "Order", "order git status" },
	{ "om", "Sort by modification time", "Order", "order modified" },
	{ "on", "Sort by name (default)", "Order", "order name" },
	{ "os", "Sort by file size", "Order", "order size" },
	{ "ot", "Sort by file type", "Order", "order type" },

	-- Preview
	{ "P", "Toggle file preview", "Preview", "preview toggle show hide" },

	-- Custom mappings
	{ "<Esc>", "Cancel current Neo-tree action", "Custom", "cancel action escape" },
	{ "l", "Open non-text file with system default application (filesystem only)", "Custom", "open non-text MIME external system application xdg-open" },


	-- Other
	{ "q", "Close Neo-tree window", "Other", "close window quit" },
	{ "?", "Show built-in Neo-tree keymap help", "Other", "show help mappings" },

	-- Fuzzy finder popup
	{ "Fuzzy: Down / <C-n>", "Move down through fuzzy search results", "Filter", "fuzzy popup move down" },
	{ "Fuzzy: Up / <C-p>", "Move up through fuzzy search results", "Filter", "fuzzy popup move up" },
	{ "Fuzzy: <S-Enter>", "Close fuzzy finder and keep filter", "Filter", "fuzzy popup close keep filter" },
	{ "Fuzzy: <C-Enter>", "Close fuzzy finder and clear filter", "Filter", "fuzzy popup close clear filter" },
	{ "Fuzzy: Esc", "Close fuzzy finder (not the f filter input)", "Filter", "fuzzy popup escape close" },
	{ "Fuzzy: j / k", "Move through results in normal mode", "Filter", "fuzzy popup normal move" },
}

local category_labels = {
    Navigation = "N",
    Open = "O",
    Files = "F",
    Clipboard = "C",
    Filter = "S",
    Order = "R",
    Preview = "P",
    Custom = "U",
    Other = "M",
}

return function()
	cheatsheet.open({
		prompt_title = "Neo-tree Cheatsheet",
		items = entries,
		key = function(item)
			return item[1]
		end,
		fields = function(item)
			return { item[1], item[2], item[3], item[4] }
		end,
		ordinal = function(item)
			return table.concat(item, " ")
		end,
		display = function(item)
			return {
				category_labels[item[3]],
				item[1],
				"*",
				item[2],
			}
		end,
	})
end
