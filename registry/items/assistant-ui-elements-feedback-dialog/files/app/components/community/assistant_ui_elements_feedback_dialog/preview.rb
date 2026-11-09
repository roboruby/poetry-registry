# frozen_string_literal: true

module Community
  module AssistantUiElementsFeedbackDialog
    class Preview < Poetry::Core::Preview::Base
      REASONS = [ "Not accurate", "Too long", "Ignored my instructions", "Outdated", "Unsafe", "Wrong tone" ].freeze

      def open = render_component(reasons: REASONS, selected: [ "Too long" ], url: "/messages/42/feedback")

      def read_only = render_component(reasons: REASONS, selected: [ "Not accurate" ], note: "It cited an old page.")

      def sent = render_component(reasons: REASONS, sent: true)
    end
  end
end
