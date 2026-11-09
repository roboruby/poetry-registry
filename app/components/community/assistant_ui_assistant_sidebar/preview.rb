# frozen_string_literal: true

module Community
  module AssistantUiAssistantSidebar
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(class: "h-96 rounded-xl border") do |sidebar|
          sidebar.with_thread { "The assistant thread goes here." }
          "The host's page goes here."
        end
      end
    end
  end
end
