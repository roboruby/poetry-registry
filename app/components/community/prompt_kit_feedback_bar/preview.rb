# frozen_string_literal: true

module Community
  module PromptKitFeedbackBar
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(title: "Was this response helpful?")
      end

      def with_icon_and_urls
        render_component(title: "Rate this answer", helpful_url: "/feedback/up", not_helpful_url: "/feedback/down", dismiss_url: "/feedback/dismiss") do |bar|
          bar.with_icon { embed(Poetry::Ui::Icon::Component.new(name: :sparkles)) }
        end
      end
    end
  end
end
