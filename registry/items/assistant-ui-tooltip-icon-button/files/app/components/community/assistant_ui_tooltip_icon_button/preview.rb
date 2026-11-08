# frozen_string_literal: true

module Community
  module AssistantUiTooltipIconButton
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(tooltip: "Copy") { embed(Poetry::Ui::Icon::Component.new(name: :copy)) }
      end

      def side_top
        render_component(tooltip: "Add attachment", side: :top) { embed(Poetry::Ui::Icon::Component.new(name: :paperclip)) }
      end

      def send_button
        render_component(tooltip: "Send message", variant: :default, class: "size-8 rounded-full") do
          embed(Poetry::Ui::Icon::Component.new(name: :"arrow-up"))
        end
      end
    end
  end
end
