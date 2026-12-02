;; AI ghost-text completion with a local model served by Ollama
;; (brew services start ollama; ollama pull qwen2.5-coder:3b).

(local model "qwen2.5-coder:3b")

(set vim.g.ai_completion_enabled true)

(fn toggle []
  (set vim.g.ai_completion_enabled (not vim.g.ai_completion_enabled))
  (when (not vim.g.ai_completion_enabled)
    (let [vt (require "minuet.virtualtext")]
      (vt.action.dismiss)))
  (vim.notify (.. "Minuet " (if vim.g.ai_completion_enabled "enabled"
                                "disabled"))))

(fn warm-up []
  "Load the model into memory so the first suggestion isn't slow."
  (vim.system ["curl"
               "-s"
               "http://localhost:11434/api/generate"
               "-d"
               (vim.json.encode {: model :keep_alive "30m"})]))

(fn setup [_ opts]
  (let [minuet (require "minuet")
        vt (require "minuet.virtualtext")]
    (minuet.setup opts)
    (warm-up)
    (vim.api.nvim_set_hl 0 "MinuetVirtualText" {:fg "#DC8CE2" :ctermfg 117})
    (vim.keymap.set "i" "<Tab>"
                    (fn []
                      (if (vt.action.is_visible)
                          (vt.action.accept)
                          (vim.api.nvim_feedkeys (vim.keycode "<Tab>") "n"
                                                 false)))
                    {:desc "Accept AI suggestion"})))

{1 "milanglacier/minuet-ai.nvim"
 :dependencies ["nvim-lua/plenary.nvim"]
 :event "VeryLazy"
 :keys [{1 "<leader>aa" 2 toggle :desc "Toggle AI Completion"}]
 :config setup
 :opts {:provider "openai_fim_compatible"
        :n_completions 1
        :context_window 4096
        :debounce 150
        :throttle 500
        :provider_options {:openai_fim_compatible {:name "Ollama"
                                                   :api_key "TERM"
                                                   :end_point "http://localhost:11434/v1/completions"
                                                   : model
                                                   :stream true
                                                   :optional {:max_tokens 128
                                                              :top_p 0.9
                                                              :stop ["\n\n"]}}}
        :enable_predicates [(fn [] vim.g.ai_completion_enabled)
                            (fn [] (not= vim.bo.buftype "prompt"))]
        :virtualtext {:auto_trigger_ft ["*"]
                      :auto_trigger_ignore_ft ["markdown" "TelescopePrompt"]
                      :keymap {:dismiss "<C-]>"}}}}
