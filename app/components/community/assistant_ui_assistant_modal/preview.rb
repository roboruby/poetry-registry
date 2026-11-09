# frozen_string_literal: true

module Community
  module AssistantUiAssistantModal
    class Preview < Poetry::Core::Preview::Base
      THREADS = [
        { id: "t1", title: "Streaming replies with Turbo", status: "regular", updated_at: 1.hour.ago },
        { id: "t2", title: "Pricing page copy", status: "regular", updated_at: 3.hours.ago },
        { id: "t3", title: "Deploying Rails to Cloudflare", status: "regular", updated_at: 1.day.ago }
      ].freeze

      def default
        render_component(title: "Pricing page copy", threads: THREADS, current_id: "t2", new_url: "/threads/new",
                         thread_url: "/threads/:id", open: true) do
          embed(Poetry::Ui::Bubble::Component.new) { "How do I stream replies into the page?" }
        end
      end

      def closed
        render_component(new_url: "/threads/new", thread_url: "/threads/:id") do
          embed(Poetry::Ui::Bubble::Component.new) { "Ask me anything about your app." }
        end
      end
    end
  end
end
