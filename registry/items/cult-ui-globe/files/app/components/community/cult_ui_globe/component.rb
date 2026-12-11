# frozen_string_literal: true

module Community
  module CultUiGlobe
    # A dotted WebGL globe that turns on its own, with labelled markers and
    # arcs between them. Each marker's name and each arc's name is a chip
    # the server renders; CSS anchor positioning holds it over its place on
    # the turning globe, and it fades out with a blur while its place is on
    # the far side. A drag turns and tilts the globe and lets it glide on
    # release; the arrow keys turn and tilt it too. The globe turns a little
    # slower under the pointer, pauses off screen and in a hidden tab, and
    # stands still under reduced motion, where dragging still works. A
    # title over the globe and a ring of text that turns behind it are
    # optional. The light globe wears the original's white and blue; under
    # a .dark ancestor its colours come from the theme's card, muted and
    # chart tokens.
    #
    # Adapted from cult-ui's globe (MIT, Copyright (c) 2023 Jordan-Gilliam),
    # https://github.com/nolly-studio/cult-ui: its DefaultShowcaseGlobe.
    #
    # @example The original's eight cities and two arcs
    #   <%= cult_ui_globe %>
    # @example With the title and the ring of text
    #   <%= cult_ui_globe(title: "CULT PRO", orbit_phrase: "Ship-ready sections · ") %>
    # @example Your own places, at 384 px
    #   <%= cult_ui_globe(class: "max-w-96",
    #                     markers: [{ id: "lisbon", location: [38.72, -9.14], label: "Lisbon" },
    #                               { id: "recife", location: [-8.05, -34.9], label: "Recife" }],
    #                     arcs: [{ id: "crossing", from: [38.72, -9.14], to: [-8.05, -34.9], label: "Lisbon → Recife" }]) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_globe

      # The original's default showcase: [latitude, longitude] and a name.
      MARKERS = [
        { id: "sf", location: [ 37.7595, -122.4367 ], label: "San Francisco" },
        { id: "nyc", location: [ 40.7128, -74.006 ], label: "New York" },
        { id: "tokyo", location: [ 35.6762, 139.6503 ], label: "Tokyo" },
        { id: "london", location: [ 51.5074, -0.1278 ], label: "London" },
        { id: "sydney", location: [ -33.8688, 151.2093 ], label: "Sydney" },
        { id: "capetown", location: [ -33.9249, 18.4241 ], label: "Cape Town" },
        { id: "dubai", location: [ 25.2048, 55.2708 ], label: "Dubai" },
        { id: "saopaulo", location: [ -23.5505, -46.6333 ], label: "São Paulo" }
      ].freeze

      ARCS = [
        { id: "sf-tokyo", from: [ 37.7595, -122.4367 ], to: [ 35.6762, 139.6503 ], label: "SF → Tokyo" },
        { id: "nyc-london", from: [ 40.7128, -74.006 ], to: [ 51.5074, -0.1278 ], label: "NYC → London" }
      ].freeze

      # How often the orbit phrase repeats round the ring, as the original.
      ORBIT_REPEAT = 12

      AGENT_RULES = [
        "A square up to 520 px that centres itself in its column; class: sets another size (max-w-96).",
        "markers: is [{ id:, location: [latitude, longitude], label: }] and arcs: is [{ id:, from:, to:, label: }]; " \
        "a label: becomes a chip held over its place, and id: keeps the chip tied to it (from the label when left out).",
        "title: and orbit_phrase: are left out by default; give both for the original's title over the globe and its turning ring."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-globe" do
            register
            value :markers, from: :markers_json
            value :arcs, from: :arcs_json
          end
        end
        on :canvas do
          controller :"community--cult-ui-globe" do
            target :canvas
            action :grab, on: :pointerdown
            action :drag, on: :pointermove
            action :release, on: :pointerup
            action :release, on: :pointercancel
            action :release, on: :lostpointercapture
            action :slow, on: :pointerenter
            action :resume, on: :pointerleave
            action :turn, on: :keydown
          end
        end
      end

      option :markers, ActiveModel::Type::Value.new, default: MARKERS,
                                                     doc: "[{ id:, location: [latitude, longitude], label: }, ...]; a label shows as a chip over its place."
      option :arcs, ActiveModel::Type::Value.new, default: ARCS,
                                                  doc: "[{ id:, from: [latitude, longitude], to: [latitude, longitude], label: }, ...]."
      option :title, :string, doc: "Words in large type over the globe, under scanlines; left out by default."
      option :orbit_phrase, :string, doc: "A phrase repeated round a ring of text that turns behind the globe; left out by default."
      option :label, :string, doc: "What the globe shows, for a screen reader; by default it names the markers and arcs."

      part "cult-ui-globe", "The square the globe fills, centred in its column, up to 520 px"
      part "cult-ui-globe-orbit", "The layer behind the globe that centres the ring of text"
      part "cult-ui-globe-ring", "The SVG ring the orbit phrase runs round; it turns once in 360 seconds"
      part "cult-ui-globe-canvas", "The canvas the globe is drawn on; it drags and takes the arrow keys"
      part "cult-ui-globe-title", "The layer over the globe that centres the title"
      part "cult-ui-globe-heading", "The title's words"
      part "cult-ui-globe-scanlines", "The scanlines laid over the title"
      part "cult-ui-globe-marker", "A marker's chip, held over its place"
      part "cult-ui-globe-arc", "An arc's outlined chip, held over the arc's top"

      # A place the globe cannot draw fails the render, not the page's script.
      def before_render
        bad = Array(markers).reject { place?(_1) { |place| coordinate?(place[:location]) } }
        raise ArgumentError, "cult_ui_globe markers: takes [{ id:, location: [lat, lng], label: }] (got #{bad.first.inspect})" if bad.any?

        bad = Array(arcs).reject { place?(_1) { |place| coordinate?(place[:from]) && coordinate?(place[:to]) } }
        raise ArgumentError, "cult_ui_globe arcs: takes [{ id:, from: [lat, lng], to: [lat, lng], label: }] (got #{bad.first.inspect})" if bad.any?
      end

      # The places the controller hands the globe: the marker's or arc's id
      # scoped to this globe, so two globes on a page never share an anchor.
      def markers_json
        marker_places.map { |place| { id: place[:key], location: place[:location], size: 0.025 } }.to_json
      end

      def arcs_json
        arc_places.map { |place| { id: place[:key], from: place[:from], to: place[:to] } }.to_json
      end

      def labelled_markers = marker_places.select { _1[:label].present? }

      def labelled_arcs = arc_places.select { _1[:label].present? }

      def orbit_text = orbit_phrase.to_s * ORBIT_REPEAT

      def orbit_path_id = "#{scope}-orbit"

      def canvas_label
        label.presence || begin
          names = labelled_markers.map { _1[:label] }
          routes = labelled_arcs.map { _1[:label] }
          words = +"A turning globe"
          words << " marking #{names.to_sentence}" if names.any?
          words << ", with arcs #{routes.to_sentence}" if routes.any?
          words
        end
      end

      # Each chip's anchor and its fade, by the anchor names and properties
      # the globe kernel writes for the place's id, in a <style> block that
      # carries the page's Content Security Policy nonce.
      def anchor_style
        rules = labelled_markers.map { |place| anchor_rule(place, "--cobe-#{place[:key]}", "--cobe-visible-#{place[:key]}") }
        rules += labelled_arcs.map { |place| anchor_rule(place, "--cobe-arc-#{place[:key]}", "--cobe-visible-arc-#{place[:key]}") }
        element_tag(:style, rules.join.html_safe, nonce: style_nonce) # rubocop:disable Rails/OutputSafety -- built from sanitised ids alone
      end

      private

      def anchor_rule(place, anchor, visible)
        "##{place[:chip]}{position-anchor:#{anchor};--cult-ui-globe-shown:var(#{visible},0)}"
      end

      # This globe's prefix for ids and anchor names: letters, digits and dashes.
      def scope = @scope ||= poetry_instance_id("cult-ui-globe").parameterize

      def marker_places = @marker_places ||= places(markers, "marker")

      def arc_places = @arc_places ||= places(arcs, "arc")

      # Each place with the id the kernel anchors it by (its own id, else
      # its label, scoped to this globe and made unique) and its chip's id.
      def places(list, kind)
        seen = Set.new
        Array(list).each_with_index.map do |place, index|
          place = place.to_h.symbolize_keys
          own = (place[:id].presence || place[:label].presence || index).to_s.parameterize.presence || index.to_s
          own = "#{own}-#{index}" unless seen.add?(own)
          place.merge(key: "#{scope}-#{own}", chip: "#{scope}-#{kind}-#{own}")
        end
      end

      def place?(place)
        yield place.to_h.symbolize_keys
      rescue NoMethodError, TypeError
        false
      end

      def coordinate?(point) = point.is_a?(Array) && point.size == 2 && point.all?(Numeric)

      # The nonce of the page's Content Security Policy for the <style>
      # block: nil where the app sets no policy, and where the render has no
      # request or session to keep one in.
      def style_nonce
        return unless helpers.respond_to?(:content_security_policy_nonce) && helpers.try(:request)

        helpers.content_security_policy_nonce
      rescue ActionDispatch::Request::Session::DisabledSessionError
        nil
      end
    end
  end
end
