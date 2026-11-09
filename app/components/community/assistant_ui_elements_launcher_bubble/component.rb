# frozen_string_literal: true

module Community
  module AssistantUiElementsLauncherBubble
    # A chat launcher: a round bubble that opens a panel with a greeting,
    # suggested prompts and a start button. With toggle: true (the original's
    # onToggle) a small controller opens and closes the panel in the browser
    # at once; with toggle: false the panel shows only while open: is true
    # and a closed launcher is a static bubble. A prompt posts to pick_url
    # (name "prompt"), Start posts to start_url; without a url the prompts
    # are plain text and Start is absent, as the original without its
    # callbacks.
    #
    # Adapted from @assistant-ui/elements-launcher-bubble (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example A closed launcher with two unread
    #   <%= assistant_ui_elements_launcher_bubble(greeting: "Hi! How can we help?", prompts: ["Track my order"], unread: 2, pick_url: prompts_path, start_url: conversations_path) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_launcher_bubble

      CONTROLLER = :"community--assistant-ui-elements-launcher-bubble"

      AGENT_RULES = [
        "toggle: true (default) lets the browser open and close the panel; toggle: false renders the panel only when open: is true.",
        "pick_url: is where a prompt posts (param prompt); start_url: is where Start posts; either absent leaves that control out.",
        "The controller dispatches community--assistant-ui-elements-launcher-bubble:toggle with { open }."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register if: :toggle
            action :escape, on: "keydown.esc", if: :toggle
            action :morphed, on: "turbo:morph-element", if: :toggle
          end
        end
        on :panel do
          controller(CONTROLLER) { target :panel }
        end
        on :toggle_button do
          controller CONTROLLER do
            target :toggle
            action :toggle, on: :click
          end
        end
        on :unread_badge do
          controller(CONTROLLER) { target :badge }
        end
      end

      option :greeting, :string, required: true, doc: "The panel's greeting line."
      option :prompts, ActiveModel::Type::Value.new, default: [], doc: "Suggested prompts, an array of strings."
      option :open, :boolean, default: false, doc: "Whether the panel starts open."
      option :unread, :integer, default: 0, doc: "The unread count on the bubble, shown while closed."
      option :toggle, :boolean, default: true, doc: "The bubble opens and closes the panel in the browser."
      option :pick_url, :string, doc: "Where a prompt posts, as the param prompt; absent leaves prompts as text."
      option :start_url, :string, doc: "Where Start a conversation posts; absent leaves the button out."

      part "assistant-ui-elements-launcher-bubble", "The launcher",
           states: { "data-open" => { condition: "whether the panel is open", values: %w[true false] } }
      part "assistant-ui-elements-launcher-bubble-panel", "The greeting panel"
      part "assistant-ui-elements-launcher-bubble-greeting", "The greeting line"
      part "assistant-ui-elements-launcher-bubble-prompts", "The prompt list"
      part "assistant-ui-elements-launcher-bubble-prompt", "One prompt"
      part "assistant-ui-elements-launcher-bubble-start", "The start button"
      part "assistant-ui-elements-launcher-bubble-toggle", "The toggle button"
      part "assistant-ui-elements-launcher-bubble-bubble", "The static bubble (toggle: false, closed)"
      part "assistant-ui-elements-launcher-bubble-unread", "The unread badge"

      def root_attributes = super("data-open" => open.to_s)

      private

      def show_panel? = toggle || open

      def prompt_list = Array(prompts).map(&:to_s)

      def unread? = unread.to_i.positive?

      def label = open ? "Close the assistant" : "Open the assistant"
    end
  end
end
