# frozen_string_literal: true

module Community
  module ManifestEventDetail
    # An event's full page: an image carousel with share and save, the
    # signal badge, category, title, organizer rating, venue, price and who
    # is going, vibe tags, the ticket buttons, an AI match note, about,
    # lineup, good to know, the location with a map and travel modes, the
    # organizer card, policies, FAQs, related tags and a closing ticket bar.
    # The server renders all of it; the Stimulus controller
    # community--manifest-event-detail steps the carousel, toggles saved,
    # pins the venue on the map and turns the original's callbacks into
    # events on the root (share, save, get-tickets, follow, contact).
    #
    # Adapted from manifest/event-detail (MIT, Copyright (c) 2026 MNFST,
    # Inc), https://github.com/mnfst/manifest.
    #
    # @example
    #   <%= manifest_event_detail(event: { title: "Underground Techno", images: [url],
    #         start_date_time: 2.days.from_now, venue_details: { name: "The White Rabbit",
    #         coordinates: { lat: 29.76, lng: -95.37 } } }, tickets_url: tickets_path) %>
    class Component < Poetry::Core::Component
      helper :manifest_event_detail

      CTL = "community--manifest-event-detail"

      TRAVEL_MODES = [ [ :car, "Driving" ], [ :"tram-front", "Public transport" ], [ :bike, "Biking" ], [ :footprints, "Walking" ] ].freeze

      AGENT_RULES = [
        "event: is a hash in the original's EventDetails shape; snake_case or the original's camelCase keys both work " \
        "(venue_details: { name:, address:, city:, coordinates: { lat:, lng: } }, organizer: { name:, image:, rating:, ... }).",
        "start_date_time:/end_date_time: are Times or ISO strings, shown as Today, Tomorrow or 'Nov 10' with the times, in Time.zone.",
        "tickets_url: makes Get tickets links; without it they dispatch community--manifest-event-detail:get-tickets. " \
        "back_url: adds the back button. share, save ({ saved }), follow and contact are events on the root."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--manifest-event-detail" do
            register
            action :reapply, on: :"turbo:morph-element"
          end
        end
      end

      option :event, ActiveModel::Type::Value.new, default: {}, doc: "The event, a hash in the original's EventDetails shape."
      option :show_ai_match, :boolean, default: true, doc: "Whether to show the 'Why this matches your vibe' note."
      option :show_map, :boolean, default: true, doc: "Whether to draw the venue on a map."
      option :tickets_url, :string, doc: "Where Get tickets goes; without it the buttons dispatch get-tickets."
      option :back_url, :string, doc: "Where the back button goes; no back button without it."
      option :styles, ActiveModel::Type::Value.new, default: {}, doc: "{ light:, dark: } MapLibre style URLs for the map; OpenFreeMap by default."

      part "manifest-event-detail", "The root: a column up to 32rem wide"
      part "manifest-event-detail-image", "A carousel image; all but the current one are hidden"
      part "manifest-event-detail-save", "The save button; data-saved and aria-pressed when saved"
      part "manifest-event-detail-marker", "The venue's label pinned on the map"

      # Nothing renders without an event, as in the original.
      def render? = ev.present?

      private

      # The event with snake_case symbol keys at every depth.
      def ev
        @ev ||= deep_underscore(event.respond_to?(:to_h) ? event.to_h : {})
      end

      def deep_underscore(value)
        case value
        when Hash then value.to_h { |key, item| [ key.to_s.underscore.to_sym, deep_underscore(item) ] }
        when Array then value.map { deep_underscore(_1) }
        else value
        end
      end

      def organizer = ev[:organizer].presence
      def venue_details = ev[:venue_details].presence
      def policies = ev[:policies].presence
      def good_to_know = ev[:good_to_know].presence
      def friends = Array(ev[:friends_going]).select { _1.is_a?(Hash) }

      def images
        list = Array(ev[:images]).compact_blank
        list.presence || Array(ev[:image]).compact_blank
      end

      def format_number(num) = Community::ManifestEventShared::Component.format_number(num)

      def rating_text = organizer[:rating].to_s.sub(/\.0\z/, "")

      def venue_line
        line = [ venue_details&.dig(:name).presence || ev[:venue].presence, ev[:city].presence ].compact.join(" · ")
        ev[:neighborhood].present? ? "#{line} (#{ev[:neighborhood]})" : line
      end

      def going_text
        prefix = friends.any? ? "+ #{friends.size} friends · " : ""
        "#{prefix}#{ev[:attendees_count]} going"
      end

      def coordinates = venue_details&.dig(:coordinates).presence

      def map? = show_map && coordinates && coordinates[:lat] && coordinates[:lng]

      # The original's Leaflet zoom 15, one MapLibre level lower for the same view.
      def map_center = [ coordinates[:lng].to_f, coordinates[:lat].to_f ]

      # "Today · 10:00 PM - 4:00 AM", "Tomorrow · ...", or "Nov 10 · ...", in the app's time zone.
      def date_time_text
        start = to_time(ev[:start_date_time])
        return unless start

        today = Time.zone.today
        prefix = case start.to_date
        when today then "Today"
        when today + 1 then "Tomorrow"
        else start.strftime("%b %-d")
        end
        finish = to_time(ev[:end_date_time])
        [ "#{prefix} · #{clock(start)}", (clock(finish) if finish) ].compact.join(" - ")
      end

      def to_time(value)
        return if value.blank?
        value.respond_to?(:in_time_zone) && !value.is_a?(String) ? value.in_time_zone : Time.zone.parse(value.to_s)
      rescue ArgumentError
        nil
      end

      def clock(time) = time.strftime("%-l:%M %p")

      def faq_question(item) = item[:question].to_s.sub("?", "")

      def tickets_button(**extra)
        attributes = tickets_url.present? ? { href: tickets_url } : { "data-action": "#{CTL}#getTickets" }
        render(Poetry::Ui::Button::Component.new(**attributes, **extra)) { "Get tickets" }
      end

      def overlay_button(icon, label, action, **extra)
        render(Poetry::Ui::Button::Component.new(variant: :ghost, size: :icon, label: label, "data-action": "#{CTL}##{action}", **extra)) do
          render(Poetry::Ui::Icon::Component.new(name: icon, class: "size-5"))
        end
      end
    end
  end
end
