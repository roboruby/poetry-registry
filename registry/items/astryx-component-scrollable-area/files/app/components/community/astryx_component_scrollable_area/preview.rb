# frozen_string_literal: true

module Community
  module AstryxComponentScrollableArea
    class Preview < Poetry::Core::Preview::Base
      LINES = Array.new(14) { |index| "Line #{index + 1} of the activity history" }.freeze

      def default
        render_component(label: "Activity history", height: 160, width: 320, padding: 3) do |area|
          area.helpers.safe_join(LINES.map { |line| area.helpers.tag.p(line, class: "text-sm") })
        end
      end

      def inline
        render_component(label: "Recent files", axis: :inline, width: 320, padding_inline: 4, padding_block: 2) do |area|
          area.helpers.tag.div(class: "flex gap-2") do
            area.helpers.safe_join(Array.new(8) { |index| area.helpers.tag.div("File #{index + 1}", class: "w-32 shrink-0 rounded-md bg-muted p-3 text-sm") })
          end
        end
      end

      def fitting
        render_component(label: "Short list", height: 160, width: 320, padding: 3) do |area|
          area.helpers.tag.p("Everything fits, so this area is not a tab stop.", class: "text-sm")
        end
      end
    end
  end
end
