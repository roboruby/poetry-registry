# frozen_string_literal: true

module Community
  module ToolUiOptionList
    class Preview < Poetry::Core::Preview::Base
      ITEMS = [
        { id: "email", label: "Email", description: "A summary every morning", icon: "mail" },
        { id: "slack", label: "Slack", description: "A message in #deploys", icon: "message-square" },
        { id: "sms", label: "SMS", description: "Only for failures", icon: "smartphone", disabled: true }
      ].freeze

      def default
        render_component(items: ITEMS, default_value: [ "email" ])
      end

      def single
        render_component(items: ITEMS, selection_mode: :single, default_value: "slack")
      end

      def receipt
        render_component(items: ITEMS, choice: %w[email slack])
      end
    end
  end
end
