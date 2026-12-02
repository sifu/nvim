-- [nfnl] fnl/plugins/minuet.fnl
local model = "qwen2.5-coder:3b"
vim.g.ai_completion_enabled = true
local function toggle()
  vim.g.ai_completion_enabled = not vim.g.ai_completion_enabled
  if not vim.g.ai_completion_enabled then
    local vt = require("minuet.virtualtext")
    vt.action.dismiss()
  else
  end
  local _2_
  if vim.g.ai_completion_enabled then
    _2_ = "enabled"
  else
    _2_ = "disabled"
  end
  return vim.notify(("Minuet " .. _2_))
end
local function warm_up()
  return vim.system({"curl", "-s", "http://localhost:11434/api/generate", "-d", vim.json.encode({model = model, keep_alive = "30m"})})
end
local function setup(_, opts)
  local minuet = require("minuet")
  local vt = require("minuet.virtualtext")
  minuet.setup(opts)
  warm_up()
  vim.api.nvim_set_hl(0, "MinuetVirtualText", {fg = "#DC8CE2", ctermfg = 117})
  local function _4_()
    if vt.action.is_visible() then
      return vt.action.accept()
    else
      return vim.api.nvim_feedkeys(vim.keycode("<Tab>"), "n", false)
    end
  end
  return vim.keymap.set("i", "<Tab>", _4_, {desc = "Accept AI suggestion"})
end
local function _6_()
  return vim.g.ai_completion_enabled
end
local function _7_()
  return (vim.bo.buftype ~= "prompt")
end
return {"milanglacier/minuet-ai.nvim", dependencies = {"nvim-lua/plenary.nvim"}, event = "VeryLazy", keys = {{"<leader>aa", toggle, desc = "Toggle AI Completion"}}, config = setup, opts = {provider = "openai_fim_compatible", n_completions = 1, context_window = 4096, debounce = 150, throttle = 500, provider_options = {openai_fim_compatible = {name = "Ollama", api_key = "TERM", end_point = "http://localhost:11434/v1/completions", model = model, stream = true, optional = {max_tokens = 128, top_p = 0.9, stop = {"\n\n"}}}}, enable_predicates = {_6_, _7_}, virtualtext = {auto_trigger_ft = {"*"}, auto_trigger_ignore_ft = {"markdown", "TelescopePrompt"}, keymap = {dismiss = "<C-]>"}}}}
