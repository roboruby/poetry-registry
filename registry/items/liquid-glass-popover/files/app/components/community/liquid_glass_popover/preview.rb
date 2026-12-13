# frozen_string_literal: true

module Community
  module LiquidGlassPopover
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component do |popover|
          popover.with_trigger { "Remind me" }
          popover.with_title { "Remind me" }
          popover.with_description { "We will send one notification, then leave you alone." }
          popover.close(value: "hour") { "In an hour" } + popover.close(value: "tomorrow") { "Tomorrow morning" }
        end
      end

      def over_edge_from_top
        render_component(over: :edge, from: :top, tempo: :quick) do |popover|
          popover.with_trigger { "Share" }
          popover.with_title { "Share this board" }
          popover.close(variant: :solid) { "Copy link" }
        end
      end

      def side_offset
        render_component(side_offset: 8, align: :start) do |popover|
          popover.with_trigger { "Details" }
          popover.with_title { "Details" }
          popover.close { "Done" }
        end
      end
    end
  end
end
