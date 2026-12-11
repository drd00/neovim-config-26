-- CSpell spelling diagnostics for Markdown and YAML, only in projects with a
-- CSpell config. Vale style checks come from vale_ls (lua/config/languages.lua).
return {
  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      local lint = require("lint")
      local prose = require("config.prose")

      local cspell = vim.deepcopy(lint.linters.cspell)
      cspell.cmd = function()
        return prose.cspell_cmd(prose.cspell_root(0))
      end
      -- Spelling mistakes fail CI, so show them as warnings rather than info.
      lint.linters.cspell = require("lint.util").wrap(cspell, function(diagnostic)
        diagnostic.severity = vim.diagnostic.severity.WARN
        return diagnostic
      end)

      local function is_cspell_buffer(buf)
        return vim.tbl_contains(prose.cspell_filetypes, vim.bo[buf].filetype)
          and prose.cspell_root(buf) ~= nil
      end

      local function add_word_to_project()
        local word = vim.fn.expand("<cword>")
        local path = vim.fs.joinpath(prose.cspell_root(0), prose.words_file)
        local file = io.open(path, "a")
        if not file then
          vim.notify("Can't open " .. path, vim.log.levels.ERROR)
          return
        end
        file:write(word, "\n")
        file:close()
        vim.notify(("Added '%s' to %s"):format(word, prose.words_file))
        lint.try_lint("cspell")
      end

      local function setup_buffer(buf)
        if not is_cspell_buffer(buf) then
          return
        end
        vim.keymap.set("n", "zg", add_word_to_project, {
          buf = buf,
          desc = "Add word to CSpell project words",
        })
        vim.api.nvim_buf_call(buf, function()
          lint.try_lint("cspell")
        end)
      end

      local group = vim.api.nvim_create_augroup("prose_lint", { clear = true })
      vim.api.nvim_create_autocmd("FileType", {
        group = group,
        pattern = prose.cspell_filetypes,
        callback = function(args)
          setup_buffer(args.buf)
        end,
      })
      vim.api.nvim_create_autocmd({ "BufWritePost", "InsertLeave" }, {
        group = group,
        callback = function(args)
          if is_cspell_buffer(args.buf) then
            lint.try_lint("cspell")
          end
        end,
      })

      -- The buffer that triggered loading this plugin has already had its
      -- FileType event.
      setup_buffer(vim.api.nvim_get_current_buf())
    end,
  },
}
