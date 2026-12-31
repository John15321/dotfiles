-- Customize Neo-Tree to always show hidden files and folders

---@type LazySpec
return {
  "nvim-neo-tree/neo-tree.nvim",
  opts = {
    filesystem = {
      -- Prevents browsing the tree (e.g. navigating up a directory)
      -- from silently changing Neovim's global cwd -- which any new
      -- :terminal/toggleterm split then inherits, landing you in the
      -- wrong directory unexpectedly.
      bind_to_cwd = false,
      filtered_items = {
        visible = true, -- show filtered items (dotfiles, gitignored, etc.) by default
        hide_dotfiles = false,
        hide_gitignored = false,
        hide_hidden = false, -- only applies on Windows
      },
    },
  },
}
