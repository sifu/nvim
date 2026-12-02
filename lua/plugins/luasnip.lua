-- [nfnl] fnl/plugins/luasnip.fnl
local function setup()
  local ls = require("luasnip")
  local minuet = require("minuet.virtualtext")
  local snippets = require("config.snippets")
  ls.config.set_config({updateevents = "TextChanged,TextChangedI", enable_autosnippets = false, history = false})
  snippets.setup()
  local function _1_()
    if ls.expand_or_jumpable() then
      return ls.expand_or_jump()
    else
      return nil
    end
  end
  vim.keymap.set({"i", "s"}, "<c-k>", _1_, {desc = "LuaSnip expand/jump", silent = true})
  local function _3_()
    if ls.jumpable(-1) then
      return ls.jump(-1)
    else
      if minuet.action.is_visible() then
        return minuet.action.accept_word()
      else
        return nil
      end
    end
  end
  vim.keymap.set({"i", "s"}, "<c-j>", _3_, {desc = "LuaSnip expand/jump", silent = true})
  local function _6_()
    if ls.choice_active() then
      return ls.change_choice(1)
    else
      return nil
    end
  end
  return vim.keymap.set({"i", "s"}, "<c-l>", _6_, {desc = "LuaSnip choices", silent = true})
end
return {"L3MON4D3/LuaSnip", config = setup, dependencies = {"milanglacier/minuet-ai.nvim"}, event = "VeryLazy"}
