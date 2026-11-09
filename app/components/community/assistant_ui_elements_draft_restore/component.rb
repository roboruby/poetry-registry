# frozen_string_literal: true

module Community
  module AssistantUiElementsDraftRestore
    # A small card that offers to bring back an unsent message draft: a
    # truncated preview, when it was saved, a Restore button and an x that
    # discards it. Restore is a form posting to restore_url and discard a
    # form sending DELETE to discard_url; the host answers with a Turbo
    # Stream. A control without its url renders disabled (the original is
    # always live and calls nothing when no callback is given).
    #
    # Adapted from @assistant-ui/elements-draft-restore (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_draft_restore(draft: "Compare the two vendors", saved_at: "2 min ago", restore_url: "/drafts/1/restore", discard_url: "/drafts/1") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_draft_restore

      AGENT_RULES = [
        "Restore is a form_with POST to restore_url:; discard is a form_with DELETE to discard_url:. With no url the control renders disabled.",
        "draft: is the unsent text, truncated to one line; saved_at: is a human string such as '2 min ago'."
      ].freeze

      option :draft, :string, required: true, doc: "The unsent draft text."
      option :saved_at, :string, required: true, doc: "When it was saved, as shown (e.g. '2 min ago')."
      option :restore_url, :string, doc: "The URL the Restore form posts to; without it the button is disabled."
      option :discard_url, :string, doc: "The URL the discard form sends DELETE to; without it the button is disabled."

      part "assistant-ui-elements-draft-restore", "The card root"
      part "assistant-ui-elements-draft-restore-icon", "The pencil icon"
      part "assistant-ui-elements-draft-restore-text", "The truncated draft"
      part "assistant-ui-elements-draft-restore-meta", "The unsent draft caption"
      part "assistant-ui-elements-draft-restore-restore", "The Restore button"
      part "assistant-ui-elements-draft-restore-discard", "The discard button"

      private

      def mono_class = Community::AssistantUiElementsSurfacesHelper::MONO
    end
  end
end
