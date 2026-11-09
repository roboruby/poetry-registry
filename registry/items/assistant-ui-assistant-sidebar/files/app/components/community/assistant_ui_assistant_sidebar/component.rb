# frozen_string_literal: true

module Community
  module AssistantUiAssistantSidebar
    # A page with an assistant beside it: the host's content on the left, the
    # thread on the right, and a draggable handle between them. It composes
    # Poetry's resizable group (horizontal, two panels at 50/50 by default) and
    # fills its parent's height, so the host gives the root a height and the
    # thread's own scroller works.
    #
    # Adapted from assistant-ui's assistant-sidebar (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example
    #   <%= assistant_ui_assistant_sidebar(class: "h-screen") do |sidebar| %>
    #     <%= render "pages/settings" %>
    #     <% sidebar.with_thread { render "blocks/assistant_ui_thread", chat_id: "sidebar" } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_assistant_sidebar

      AGENT_RULES = [
        "The block is the host's page (left panel); the thread goes in with_thread (right panel), usually the assistant-ui-thread block.",
        "Give the root a height (h-screen, h-[560px]); both panels fill it and scroll their own content."
      ].freeze

      renders_one :thread, doc: "The assistant thread, drawn in the right panel."

      part "assistant-ui-assistant-sidebar", "The root, filling its parent's height"

      def root_attributes
        super({ class: "h-full w-full min-w-0" })
      end
    end
  end
end
