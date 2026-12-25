# frozen_string_literal: true

module Community
  module ManifestEventShared
    # The pieces the manifest event items share. piece: :signal_badge (the
    # default) renders an event's signal (Going Fast, Popular, Just Added,
    # Sales end soon, Few Tickets Left, Canceled, Ended, Postponed) as a soft
    # rounded pill in a status token (Popular in two of them mixed);
    # piece: :map_placeholder renders the map-pin "Loading map..." panel
    # that fills its box while a map loads or where no map is drawn.
    # Component.format_number(1234567) is the original's comma grouping
    # ("1,234,567"). The original's lazy-loaded map wrapper is not here:
    # items that draw a map compose mapcn_map.
    #
    # Adapted from manifest's event-shared (MIT, Copyright (c) 2026 MNFST,
    # Inc), https://github.com/mnfst/manifest.
    #
    # @example An event's signal
    #   <%= manifest_event_shared(signal: event.signal) %>
    # @example A map's stand-in
    #   <div class="h-64"><%= manifest_event_shared(piece: :map_placeholder) %></div>
    # @example An attendee count
    #   <%= Community::ManifestEventShared::Component.format_number(event.attendees) %>
    class Component < Poetry::Core::Component
      helper :manifest_event_shared

      PIECES = %i[signal_badge map_placeholder].freeze

      # Each signal's label and tone. The original's orange, blue, red,
      # yellow and gray tints become the theme's status tokens, so its two
      # oranges and its yellow are all the warning colour; its pink, which
      # no token names, is a tone of its own mixed from two of them.
      SIGNALS = {
        "going-fast" => [ "Going Fast", :warning ],
        "popular" => [ "Popular", :popular ],
        "just-added" => [ "Just Added", :info ],
        "sales-end-soon" => [ "Sales end soon", :destructive ],
        "few-tickets-left" => [ "Few Tickets Left", :warning ],
        "canceled" => [ "Canceled", :muted ],
        "ended" => [ "Ended", :muted ],
        "postponed" => [ "Postponed", :warning ]
      }.freeze

      AGENT_RULES = [
        "signal: is one of going-fast, popular, just-added, sales-end-soon, few-tickets-left, canceled, ended, " \
        "postponed (a symbol with underscores works too).",
        "piece: :map_placeholder fills its parent, so give the parent a height.",
        "Draw maps with mapcn_map; Component.format_number(n) groups digits with commas."
      ].freeze

      option :piece, :symbol, default: :signal_badge, doc: "Which shared piece: :signal_badge or :map_placeholder."
      option :signal, :string, doc: "The event signal the badge shows: going-fast, popular, just-added, sales-end-soon, few-tickets-left, canceled, ended or postponed."

      validates :piece, inclusion: { in: PIECES }
      validates :signal, inclusion: { in: SIGNALS.keys }, if: -> { piece == :signal_badge }

      part "manifest-event-shared", "The root: the signal pill (a span) or the placeholder panel (a div)",
           states: { "data-signal" => { condition: "on the badge - the resolved signal", values: SIGNALS.keys },
                     "data-tone" => { condition: "on the badge - the signal's token, or popular for the mix", values: %w[warning popular info destructive muted] } }
      part "manifest-event-shared-label", "The placeholder's caption"

      # The original's formatNumber: digits grouped in threes with commas, the same on every render.
      def self.format_number(num)
        num.to_s.gsub(/\B(?=(\d{3})+(?!\d))/, ",")
      end

      # The badge or the placeholder.
      # @api private
      def call
        if piece == :map_placeholder
          element_tag(:div, placeholder_body, **piece_attributes(:placeholder))
        else
          element_tag(:span, signal_label, **piece_attributes(:badge, "data-signal" => signal, "data-tone" => SIGNALS.fetch(signal).last))
        end
      end

      # A signal given as :going_fast or "going-fast".
      def signal = super.to_s.tr("_", "-").presence

      private

      def signal_label
        t("community.manifest_event_shared.signals.#{signal.tr('-', '_')}", default: SIGNALS.fetch(signal).first)
      end

      def placeholder_body
        tag.div(class: css(:placeholder_inner)) do
          safe_join([
            render(Poetry::Ui::Icon::Component.new(name: :"map-pin", class: css(:placeholder_icon))),
            element_tag(:span, t("community.manifest_event_shared.loading_map", default: "Loading map..."), **element_attributes(:label, { "class" => css(:label) }))
          ])
        end
      end

      # The root's attributes with the piece's own classes under the caller's.
      def piece_attributes(element, extra = {})
        attributes = root_attributes.transform_keys(&:to_s).merge(extra)
        attributes["class"] = class_names(css(element), attributes["class"])
        attributes
      end
    end
  end
end
