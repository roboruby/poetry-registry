# frozen_string_literal: true

module Community
  module AssistantUiElementsQuoteReply
    # A message with one highlighted selection, the floating toolbar that
    # offers actions on it (Quote, Explain, Rewrite) and the quoted text a
    # reply carries. It draws a selection it is given; it does not read the
    # browser's. The toolbar is one form: each action is a submit button named
    # key. Without action_url: the toolbar slot stays an empty, height-keeping box.
    #
    # Adapted from @assistant-ui/elements-quote-reply (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_quote_reply(before: "Two phases. ", selection: "First, copy,", after: " then swap.", actions: [{ key: "quote", label: "Quote", icon: "quote" }], toolbar_visible: true, action_url: "/threads/t1/quote") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_quote_reply

      SURFACES = Community::AssistantUiElementsSurfacesHelper
      ICONS = { "quote" => :quote, "explain" => :sparkles, "rewrite" => :"pencil-line" }.freeze

      AGENT_RULES = [
        "actions: are hashes {key:, label:, icon:}; icon is quote, explain or rewrite.",
        "action_url: absent renders no toolbar even when toolbar_visible is true; present, the toolbar is a POST form and each button submits its key."
      ].freeze

      option :before, :string, default: "", doc: "Text before the selection."
      option :selection, :string, default: "", doc: "The highlighted text."
      option :after, :string, default: "", doc: "Text after the selection."
      option :actions, ActiveModel::Type::Value.new, default: [], doc: "Toolbar actions {key:, label:, icon:}."
      option :toolbar_visible, :boolean, default: false, doc: "Show the toolbar under the text."
      option :quoted, :string, default: nil, doc: "Quoted text shown under 'replying to'."
      option :action_url, :string, default: nil, doc: "POST target for the toolbar; absent hides the toolbar."

      part "assistant-ui-elements-quote-reply", "The quote reply root"
      part "assistant-ui-elements-quote-reply-text", "The paragraph"
      part "assistant-ui-elements-quote-reply-selection", "The highlighted span"
      part "assistant-ui-elements-quote-reply-toolbar", "The floating toolbar form"
      part "assistant-ui-elements-quote-reply-action", "A toolbar button (data-key)"
      part "assistant-ui-elements-quote-reply-quoted", "The replying-to block"

      def items
        Array(actions).map { |action| action.to_h.symbolize_keys }
      end

      def show_toolbar? = toolbar_visible && action_url.present?

      def icon_for(action) = ICONS.fetch(action[:icon].to_s, :quote)

      private

      def floating = SURFACES::FLOATING
      def mono = SURFACES::MONO
    end
  end
end
