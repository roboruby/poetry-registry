# frozen_string_literal: true

module Community
  module ToolUiStatsDisplay
    class Preview < Poetry::Core::Preview::Base
      STATS = [
        { key: "rev", label: "Revenue", value: 48250, format: { kind: "currency", currency: "USD", decimals: 0 }, diff: { value: 12.4 }, sparkline: { data: [ 3, 5, 4, 7, 6, 9 ] } },
        { key: "users", label: "Users", value: 12840, format: { kind: "number", compact: true, decimals: 1 }, diff: { value: -2.1 } }
      ].freeze

      def default
        render_component(id: "preview-stats", title: "This week", stats: STATS)
      end

      def single
        render_component(id: "preview-single", stats: STATS.first(1))
      end
    end
  end
end
