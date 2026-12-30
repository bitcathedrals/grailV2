(require 'agent-shell)

(setq agent-shell-anthropic-authentication
      (agent-shell-anthropic-make-authentication
       :api-key (lambda ()
                  (auth-source-pick-first-password
                   :host "https://anthropic.com"
                   :user "apikey"))))

(setq agent-shell-anthropic-default-model-id "haiku") ;
