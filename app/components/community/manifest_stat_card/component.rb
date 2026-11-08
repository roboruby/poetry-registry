# frozen_string_literal: true

module Community
  module ManifestStatCard
    # A grid of small statistic cards, two columns on a phone and three from
    # the small breakpoint up. Each card holds an optional label with an icon
    # opposite it, a bold value beside a trend arrow and percentage change,
    # and an optional note below. Every part of a stat is optional and left
    # out when absent.
    #
    # Adapted from manifest/stat-card (MIT, Copyright (c) 2026 MNFST, Inc),
    # https://github.com/mnfst/manifest-ui. The change shows as an absolute
    # percentage; the trend sets the arrow and its colour, as in the original.
    #
    # @example Three metrics
    #   <%= manifest_stat_card(stats: [{ label: "Revenue", value: "$12,345", change: 12.5, trend: :up }]) %>
    class Component < Poetry::Core::Component
      helper :manifest_stat_card

      TREND_ICONS = { up: :"trending-up", down: :"trending-down" }.freeze

      AGENT_RULES = [
        "stats: is an array of hashes; label:, value:, change:, change_label:, icon: (a lucide name) and trend: (:up, :down, :neutral) are all optional.",
        "change: is shown as an absolute percentage; set trend: to say whether it is good, up (success) or down (destructive)."
      ].freeze

      option :stats, ActiveModel::Type::Value.new, default: [].freeze, doc: "The stats: an array of { label:, value:, change:, change_label:, icon:, trend: } hashes."

      part "manifest-stat-card", "The root: a full-width wrapper around the grid"
      part "manifest-stat-card-grid", "The two or three column grid of cards"
      part "manifest-stat-card-item", "One stat's card",
           states: { "data-trend" => { condition: "when the stat has a change", values: %w[up down neutral] } }
      part "manifest-stat-card-label", "The stat's label"
      part "manifest-stat-card-value", "The stat's value"
      part "manifest-stat-card-change", "The trend arrow and percentage change"
      part "manifest-stat-card-note", "The note under the value"

      private

      def items
        Array(stats).map do |stat|
          stat = stat.to_h.symbolize_keys
          trend = stat[:trend].to_s.presence_in(%w[up down])&.to_sym || :neutral
          stat.merge(trend: trend)
        end
      end

      def present?(value) = !value.nil? && value != ""

      def trend_icon(trend) = TREND_ICONS.fetch(trend, :minus)

      # JS prints 12.0 as 12; so does this.
      def percent(change)
        number = change.abs
        number = number.to_i if number.is_a?(Float) && number == number.floor
        "#{number}%"
      end
    end
  end
end
