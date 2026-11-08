# frozen_string_literal: true

module Community
  module ManifestEventList
    # Events in one of four layouts. list stacks the first three as
    # horizontal event cards; grid lays the first three out as cover cards;
    # carousel slides compact cards one, two or three to a view with dots
    # and arrows; fullwidth splits the screen into a filterable list of
    # rows beside a map with a pin for each event. In fullwidth, hovering
    # or focusing a row lifts its pin, a pin scrolls its row into the middle
    # of the list, and the Filters panel (Category, Date, Neighborhood,
    # Price, Format) holds a draft until "Show N events" applies it. Cards
    # are manifest_event_card's, the map is mapcn_map's (MapLibre GL with
    # OpenFreeMap styles that follow the page's theme).
    #
    # Adapted from manifest/event-list (MIT, Copyright (c) 2026 MNFST, Inc),
    # https://github.com/mnfst/manifest.
    #
    # @example Three events as a list
    #   <%= manifest_event_list(title: "Events near you", events: events.map { { title: _1.name, date_time: _1.when_text,
    #         venue: _1.venue, city: _1.city, price_range: _1.price_text, image: _1.photo_url, url: event_path(_1) } }) %>
    # @example Split screen with a map
    #   <%= manifest_event_list(variant: :fullwidth, title: "Events in Los Angeles", events: events, class: "h-[600px]") %>
    class Component < Poetry::Core::Component
      helper :manifest_event_list

      VARIANTS = %i[list grid carousel fullwidth].freeze
      SHOW_LIMIT = 5
      CARD_KEYS = %i[title category venue neighborhood city date_time price_range image vibe_tags
                     event_signal organizer_rating review_count url].freeze
      DAYS = %w[monday tuesday wednesday thursday friday saturday sunday].freeze

      # The original's filter sections: [id, title, options, how many show before "View N more"].
      FILTERS = [
        [ "categories", "Category", [ "Music", "Comedy", "Classes", "Sports", "Food & Drink", "Arts", "Film", "Nightlife", "Wellness", "Networking" ], 5 ],
        [ "dates", "Date", [ "Today", "Tomorrow", "This weekend", "This week", "Next week", "This month", "Custom range" ], 5 ],
        [ "neighborhoods", "Neighborhood", [ "Downtown", "Hollywood", "Santa Monica", "Venice", "Echo Park", "Silver Lake", "Los Feliz", "DTLA",
                                             "Arts District", "Brentwood", "Miracle Mile", "Hollywood Hills", "Elysian Park" ], 5 ],
        [ "prices", "Price", [ "Free", "Under $25", "$25 - $50", "$50 - $100", "$100+" ], 5 ],
        [ "formats", "Format", [ "In-person", "Online", "Hybrid" ], 3 ]
      ].freeze

      AGENT_RULES = [
        "Each event is a hash of manifest_event_card's options (title, category, venue, neighborhood, city, date_time, " \
        "price_range, image, vibe_tags, event_signal, organizer_rating, review_count, url) plus coordinates: [lat, lng] for the fullwidth map.",
        "list and grid show the first three events; carousel and fullwidth show them all.",
        "fullwidth fills its parent's height (at least 600px); the map column shows from the md breakpoint up.",
        "The date filter reads date_time's words (tonight, tomorrow, saturday, in 3 days), as the original does."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--manifest-event-list" do
            register
            value :variant, from: :variant_value
            action :reapply, on: :"turbo:morph-element"
          end
        end
      end

      option :events, ActiveModel::Type::Value.new, default: [], doc: "The events: hashes of manifest_event_card options plus coordinates: [lat, lng]."
      option :title, :string, doc: "The heading over the events."
      option :variant, :symbol, default: :list, doc: "list, grid, carousel or fullwidth (list and filters beside a map)."
      option :center, ActiveModel::Type::Value.new, default: [ 34.0522, -118.2437 ], doc: "[latitude, longitude] the fullwidth map opens on."
      option :zoom, :float, default: 12.0, doc: "The fullwidth map's zoom, on Leaflet's scale as in the original."
      option :styles, ActiveModel::Type::Value.new, default: {}, doc: "{ light:, dark: } MapLibre style URLs for mapcn_map; OpenFreeMap positron and dark by default."

      validates :variant, inclusion: { in: VARIANTS }

      part "manifest-event-list", "The root, laid out by variant"
      part "manifest-event-list-track", "The carousel's sliding row of cards"
      part "manifest-event-list-dot", "A carousel dot (a button); data-active on the current slide"
      part "manifest-event-list-row", "A fullwidth row; data-selected while hovered, focused or picked"
      part "manifest-event-list-pin", "A fullwidth map pin (a button); data-selected with its row"
      part "manifest-event-list-filters", "The fullwidth filter panel that slides over the list"

      private

      CTL = "community--manifest-event-list"

      def variant_value = variant.to_s

      def variant_root_attributes
        attributes = root_attributes.transform_keys(&:to_s)
        attributes["class"] = class_names(css(variant), attributes["class"])
        attributes
      end

      # Every event with symbol keys and its index.
      def items
        @items ||= Array(events).each_with_index.map do |raw, index|
          event = raw.to_h.transform_keys(&:to_sym)
          lat, lng = coordinates_of(event[:coordinates])
          event.merge(index:, lat:, lng:)
        end
      end

      def coordinates_of(value)
        case value
        when Hash then value.transform_keys(&:to_sym).values_at(:lat, :lng).map(&:to_f)
        when Array then value.map(&:to_f)
        else [ nil, nil ]
        end
      end

      def card_options(event) = event.slice(*CARD_KEYS)

      def first_three = items.first(3)

      def pinned = items.select { _1[:lat] && _1[:lng] }

      # The options of each filter section an event matches, for the controller to test against.
      def matches_for(event)
        FILTERS.to_h { |id, _title, options, _limit| [ id, options.select { matches?(id, option: _1, event:) } ] }
      end

      def matches?(id, option:, event:)
        case id
        when "categories" then event[:category].to_s == option
        when "dates" then date_matches?(event[:date_time].to_s.downcase, option)
        when "neighborhoods" then event[:neighborhood].to_s.downcase.include?(option.downcase)
        when "prices" then price_matches?(event[:price_range].to_s, option)
        when "formats" then option == "In-person" && event[:venue].present? && event[:city].present?
        end
      end

      def date_matches?(text, option)
        in_days = text[/in (\d+) day/, 1]&.to_i
        case option
        when "Today" then text.include?("today") || text.include?("tonight")
        when "Tomorrow" then text.include?("tomorrow")
        when "This weekend" then text.include?("saturday") || text.include?("sunday")
        when "This week"
          DAYS.any? { text.include?(_1) } || %w[today tonight tomorrow].any? { text.include?(_1) } || (in_days.present? && in_days <= 7)
        when "Next week" then in_days.present? && in_days > 7 && in_days <= 14
        else true
        end
      end

      # The low end of the range: "$45 - $150" is 45, "Free" is 0.
      def price_matches?(text, option)
        return text.downcase.include?("free") if option == "Free"

        low = text[/\d+/].to_i
        case option
        when "Under $25" then low < 25
        when "$25 - $50" then low.between?(25, 50)
        when "$50 - $100" then low.between?(50, 100)
        when "$100+" then low >= 100
        else true
        end
      end

      def row_line(*parts, joiner) = parts.select(&:present?).join(joiner)

      def row_tag(event) = event[:url].present? ? :a : :button

      def row_attributes(event)
        attributes = { class: css(:row), data: { slot: "manifest-event-list-row", selected: "false", index: event[:index],
                                                 matches: matches_for(event).to_json, "#{CTL}-target": "row", "#{CTL}-index-param": event[:index],
                                                 action: "#{CTL}#pick mouseenter->#{CTL}#hover focus->#{CTL}#hover mouseleave->#{CTL}#unhover blur->#{CTL}#unhover" } }
        event[:url].present? ? attributes.merge(href: event[:url]) : attributes.merge(type: "button")
      end

      # MapLibre takes [lng, lat] and its zoom runs one level under Leaflet's for the same view.
      def map_center
        lat, lng = Array(center).map(&:to_f)
        [ lng, lat ]
      end

      def map_zoom = zoom.to_f - 1

      def label(key, default) = t("community.manifest_event_list.#{key}", default:)
    end
  end
end
