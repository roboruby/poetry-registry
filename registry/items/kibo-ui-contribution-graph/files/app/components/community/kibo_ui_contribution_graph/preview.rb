# frozen_string_literal: true

module Community
  module KiboUiContributionGraph
    class Preview < Poetry::Core::Preview::Base
      def default
        start = Date.new(2026, 1, 1)
        days = (0...365).map do |offset|
          count = ((offset * 7919) % 13).clamp(0, 12)
          { date: start + offset, count:, level: [ count / 3, 4 ].min }
        end
        render_component(data: days)
      end
    end
  end
end
