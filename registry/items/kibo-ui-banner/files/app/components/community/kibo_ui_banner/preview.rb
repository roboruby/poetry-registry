# frozen_string_literal: true

module Community
  module KiboUiBanner
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(icon: :"circle-alert") do |banner|
          banner.with_title { "Important message" }
          banner.with_action { "Learn more" }
        end
      end

      def inset
        render_component(icon: :"circle-alert", inset: true) do |banner|
          banner.with_title { "Important message" }
          banner.with_action { "Learn more" }
        end
      end

      def message_only
        render_component(closable: false) do |banner|
          banner.with_title { "Scheduled maintenance tonight" }
        end
      end
    end
  end
end
