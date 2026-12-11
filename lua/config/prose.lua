-- Helpers for spell-checking prose with CSpell in projects that configure it.
local M = {}

-- Config files that mark a project as using CSpell.
M.cspell_configs = {
  ".cspell.yaml",
  ".cspell.yml",
  ".cspell.json",
  ".cspell.jsonc",
  ".cspell.config.yaml",
  ".cspell.config.yml",
  "cspell.json",
  "cspell.jsonc",
  "cspell.yaml",
  "cspell.yml",
  "cspell.config.json",
  "cspell.config.yaml",
  "cspell.config.yml",
}

-- Filetypes CSpell checks in those projects.
M.cspell_filetypes = { "markdown", "yaml" }

-- Word list, relative to the project root, that `zg` adds words to.
M.words_file = ".cspell/project-words.txt"

-- Returns the root of the CSpell project containing `buf`, or nil.
function M.cspell_root(buf)
  return vim.fs.root(buf or 0, M.cspell_configs)
end

-- Prefers the project's own cspell (from `npm install`), so the editor uses
-- the same version and dictionaries as the terminal and CI.
function M.cspell_cmd(root)
  if root then
    local project_bin = vim.fs.joinpath(root, "node_modules", ".bin", "cspell")
    if vim.fn.executable(project_bin) == 1 then
      return project_bin
    end
  end
  return "cspell"
end

return M
