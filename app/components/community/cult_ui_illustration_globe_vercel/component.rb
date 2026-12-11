# frozen_string_literal: true

module Community
  module CultUiIllustrationGlobeVercel
    # A deployment drawn on a wireframe globe: the upper half of a sphere of
    # meridians and latitude lines, with an arc of light running from the
    # north pole along each node's trajectory to the node, a pulse ring
    # when it arrives, and a badge under the globe with the status word and
    # a replay button. The arcs and pulses are SVG animation elements, so
    # the globe animates with no script; the badge's button starts the
    # timeline again. A failed deploy drops the arcs and pulses in the
    # theme's destructive colour. Every point and every animation value is
    # worked out on the server from the nodes, as the original works them
    # out, and the globe overflows its box downwards, as the original's does
    # (the lower half is drawn below the SVG). Wire, node faces and icons
    # follow the theme; the accent is the illustration's own teal by
    # default and takes any CSS colour. A Stimulus controller replays it,
    # holds it still under reduced motion and, given an id:, lets controls
    # on the page change its status, accent and icons at once.
    #
    # Adapted from cult-ui's illustration-globe-vercel (MIT, Copyright (c)
    # 2023 Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example The globe, deployed
    #   <%= cult_ui_illustration_globe_vercel %>
    #
    # @example A deploy under way, with icons and a blue accent
    #   <%= cult_ui_illustration_globe_vercel(
    #         status: :deploying,
    #         accent_color: "#3B82F6",
    #         nodes: [
    #           { id: "iad", trajectory: [[3, 0], [3, 1], [3, 2]], icon: :server },
    #           { id: "fra", trajectory: [[-2, 0], [-2, 1], [-2, 2], [-1, 2]], icon: :database },
    #           { id: "sfo", trajectory: [[0, 0], [0, 1]], icon: { d: "M12 2L2 22h20L12 2z", view_box: "0 0 24 24" } }
    #         ]
    #       ) %>
    #
    # @example A failed deploy, with the words in another language
    #   <%= cult_ui_illustration_globe_vercel(status: :error, status_labels: { error: "échec" },
    #                                         replay_label: "Rejouer l'animation") %>
    class Component < Poetry::Core::Component
      helper :cult_ui_illustration_globe_vercel

      # The drawing: an 800 by 400 box holding the upper half of a globe
      # centred on its bottom edge.
      WIDTH = 800
      HEIGHT = 400
      CX = WIDTH / 2
      CY = HEIGHT
      RADIUS = HEIGHT

      # The meridians, by index from the centre (-4 to 4), and the latitude
      # rows, by tenth of the globe's height from its top (1 to 9).
      MERIDIANS = [ -4, -3, -2, -1, 0, 1, 2, 3, 4 ].freeze
      ROWS = [ 1, 2, 3, 4, 5, 6, 7, 8, 9 ].freeze

      STATUSES = %i[deploying deployed error].freeze

      # The built-in node icons, each drawn in a 16 by 16 box.
      ICON_PATHS = {
        triangle: "M8 1L15 14H1L8 1Z",
        server: "M2 3a1 1 0 011-1h10a1 1 0 011 1v2a1 1 0 01-1 1H3a1 1 0 01-1-1V3zm0 6a1 1 0 011-1h10a1 1 0 011 1v2a1 1 0 " \
                "01-1 1H3a1 1 0 01-1-1V9zm9-5.5a.75.75 0 100-1.5.75.75 0 000 1.5zM11 10.5a.75.75 0 100-1.5.75.75 0 000 1.5z",
        database: "M8 1C4.13 1 1 2.34 1 4v8c0 1.66 3.13 3 7 3s7-1.34 7-3V4c0-1.66-3.13-3-7-3zm0 2c3.31 0 5 .9 5 1s-1.69 " \
                  "1-5 1-5-.9-5-1 1.69-1 5-1zm5 9c0 .1-1.69 1-5 1s-5-.9-5-1V9.47C4.55 10.06 6.15 10.5 8 10.5s3.45-.44 " \
                  "5-1.03V12zm0-4c0 .1-1.69 1-5 1s-5-.9-5-1V5.47C4.55 6.06 6.15 6.5 8 6.5s3.45-.44 5-1.03V8z",
        globe: "M8 1a7 7 0 100 14A7 7 0 008 1zM6.53 2.66A5.5 5.5 0 002.6 7H5.1c.1-1.62.4-3.07.86-4.13a5.52 5.52 0 " \
               "01.57-.21zm2.94 0c.2.06.39.13.57.21.46 1.06.76 2.51.87 4.13h2.49a5.5 5.5 0 00-3.93-4.34zM6.6 " \
               "7c.1-1.46.38-2.73.77-3.6.26-.58.52-.9.63-.9.11 0 .37.32.63.9.39.87.67 2.14.77 3.6H6.6zm-4 2a5.5 5.5 0 " \
               "003.93 4.34 5.43 5.43 0 01-.57-.21C5.5 12.07 5.2 10.62 5.1 9H2.6zm6.87 4.34A5.5 5.5 0 0013.4 " \
               "9h-2.49c-.1 1.62-.41 3.07-.87 4.13.18-.06.37-.13.57-.21h-.24zM6.6 9c.1 1.46.38 2.73.77 3.6.26.58.52.9.63.9.11 " \
               "0 .37-.32.63-.9.39-.87.67-2.14.77-3.6H6.6z",
        shield: "M8 1L2 4v4c0 3.33 2.56 6.44 6 7.15C11.44 14.44 14 11.33 14 8V4L8 1zm0 2.18L12 5.4v2.6c0 2.52-1.77 " \
                "4.86-4 5.55-2.23-.69-4-3.03-4-5.55V5.4L8 3.18z",
        zap: "M8.94 1.5L3 9h4.5l-.44 5.5L13 7H8.5l.44-5.5z",
        cloud: "M12.5 6.5A4.5 4.5 0 004 7.08 3.5 3.5 0 003.5 14h9a3 3 0 000-6 4.47 4.47 0 000-1.5zM8 4a3 3 0 00-2.83 " \
               "2.02l-.23.67-.7.1A2 2 0 005.5 12.5h7a1.5 1.5 0 000-3h-.73l-.12-.72A3 3 0 008 4z",
        hexagon: "M8 1.5L14 5v6l-6 3.5L2 11V5l6-3.5zm0 1.73L3.5 6.04v4.92L8 13.77l4.5-2.81V6.04L8 3.23z"
      }.freeze

      # The box a built-in icon is drawn in, and the size every icon takes on its node.
      ICON_VIEW_BOX = "0 0 16 16"
      ICON_SIZE = 16

      # The original's six nodes, each a dot.
      DEFAULT_NODES = [
        { id: "n1", trajectory: [ [ 3, 0 ], [ 3, 1 ], [ 3, 2 ], [ 3, 3 ] ] },
        { id: "n2", trajectory: [ [ -3, 0 ], [ -3, 1 ], [ -3, 2 ], [ -3, 3 ], [ -3, 4 ] ] },
        { id: "n3", trajectory: [ [ 1, 0 ], [ 1, 1 ], [ 1, 2 ] ] },
        { id: "n4", trajectory: [ [ -1, 0 ], [ -1, 1 ], [ -2, 1 ] ] },
        { id: "n5", trajectory: [ [ 0, 0 ], [ 0, 1 ], [ 0, 2 ], [ 0, 3 ], [ -1, 3 ] ] },
        { id: "n6", trajectory: [ [ 2, 0 ], [ 2, 1 ] ] }
      ].map(&:freeze).freeze

      # The pulse ring's radius and opacity at each of its key times.
      PULSE_RADII = "0;0;14;22;28;0"
      PULSE_OPACITIES = "0;0;0.9;0.5;0;0"

      # The words the badge shows for each status, and the replay button's name.
      STATUS_WORDS = { deploying: "deploying…", deployed: "deployed", error: "failed" }.freeze
      REPLAY_WORDS = "Replay globe animation"
      LABEL_WORDS = "Deployment globe"

      AGENT_RULES = [
        "status: is :deploying, :deployed or :error; :error drops the arcs and draws the pulses in the destructive colour.",
        "nodes: is a list of { id:, trajectory:, icon: }. A trajectory is [[meridian, row], ...]: meridians run " \
        "from -4 (left edge) to 4 (right edge) with 0 in the middle, rows from 0 (the north pole) to 5 (the " \
        "equator, the base of the box). The arc runs from the pole along those steps; the node sits at the last.",
        "icon: is a built-in name (triangle, server, database, globe, shield, zap, cloud, hexagon) or " \
        "{ d:, view_box: } for any SVG path; a node without one is a dot.",
        "The globe draws its lower half below its box, as the original does: put it above a fade or in a box " \
        "that clips it.",
        "With an id:, a button with data-cult-ui-illustration-globe-vercel-for: the id, " \
        "data-cult-ui-illustration-globe-vercel-option: status, accent_color or icons, and the setting as its " \
        "value changes the globe at once; icons takes a JSON list, one entry per node."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-illustration-globe-vercel" do
            register
            value :status, from: :status_name, if: :tunable?
            value :accent_color, if: :tunable?
            value :labels, from: :labels_json, if: :tunable?
            value :icons, from: :icons_json, if: :tunable?
            value :icon_paths, from: :icon_paths_json, if: :tunable?
          end
        end
        on :svg do
          controller(:"community--cult-ui-illustration-globe-vercel") { target :svg }
        end
        on :accent do
          controller(:"community--cult-ui-illustration-globe-vercel") { target :accent }
        end
        on :node_marker do
          controller(:"community--cult-ui-illustration-globe-vercel") { target :marker }
        end
        on :word do
          controller(:"community--cult-ui-illustration-globe-vercel") { target :word }
        end
        on :replay do
          controller(:"community--cult-ui-illustration-globe-vercel") { action :replay, on: :click }
        end
      end

      option :status, :symbol, default: :deployed, doc: "The deploy's state: :deploying, :deployed or :error."
      option :nodes, ActiveModel::Type::Value.new, default: DEFAULT_NODES,
                                                   doc: "The nodes: { id:, trajectory: [[meridian, row], ...], icon: }."
      option :accent_color, :string, default: "#45DEC4",
                                     doc: "The arcs' and pulses' colour: any CSS colour, a theme token included."
      option :duration, :float, default: 4.5, doc: "Seconds one run of the arcs and pulses takes; it repeats."
      option :label, :string, doc: "The figure's accessible name (default: Deployment globe)."
      option :status_labels, ActiveModel::Type::Value.new,
             doc: "The badge's words by status, { deploying:, deployed:, error: } (default: deploying…, deployed, failed)."
      option :replay_label, :string, doc: "The replay button's name (default: Replay globe animation)."

      validate :known_values

      part "cult-ui-illustration-globe-vercel", "The figure: the globe and the badge under it",
           states: { "data-status" => { condition: "the deploy's state", values: %w[deploying deployed error] } }
      part "cult-ui-illustration-globe-vercel-svg", "The globe's SVG, 800 by 400, drawing its lower half below its box"
      part "cult-ui-illustration-globe-vercel-wireframe", "The circle, meridians and latitude lines, at 0.75 opacity"
      part "cult-ui-illustration-globe-vercel-accent", "What takes the accent colour (as color): the arcs and the nodes"
      part "cult-ui-illustration-globe-vercel-paths", "Every node's arc, hidden while the deploy has failed"
      part "cult-ui-illustration-globe-vercel-path", "One node's arc and the moving gradient that lights it"
      part "cult-ui-illustration-globe-vercel-node-marker", "One node: its pulse ring, its face and its icon"
      part "cult-ui-illustration-globe-vercel-pulse", "The ring that grows from a node as its arc arrives"
      part "cult-ui-illustration-globe-vercel-face", "A node's disc, in the background colour with a border ring"
      part "cult-ui-illustration-globe-vercel-icon", "A node's icon, or the dot it shows without one"
      part "cult-ui-illustration-globe-vercel-status", "The badge under the globe"
      part "cult-ui-illustration-globe-vercel-word", "The status word"
      part "cult-ui-illustration-globe-vercel-replay", "The button that runs the animation again"

      # The figure's root, carrying the deploy's state for the stylesheet.
      #
      # @param extra [Hash] more root attributes
      # @return [Hash]
      def root_attributes(extra = {})
        super({ "data-status" => status_name }.merge(extra))
      end

      private

      # Each node with its arc's path, its waypoints from the north pole and
      # the icon it shows, worked out once.
      def node_data
        @node_data ||= Array(nodes).map do |node|
          trajectory = Array(read(node, :trajectory)).map { |step| Array(step).first(2) }
          d, waypoints = build_path_data(trajectory)
          { trajectory: trajectory, icon: read(node, :icon), path_d: d, waypoints: waypoints }
        end
      end

      # Asked for once: poetry_instance_id answers a new id on every call.
      def base_id = @base_id ||= poetry_instance_id("cult-ui-illustration-globe-vercel")

      def gradient_id(index) = "#{base_id}-dg-#{index}"

      def status_name = status.to_s

      def figure_label = label.presence || t("community.cult_ui_illustration_globe_vercel.label", default: LABEL_WORDS)

      def replay_name = replay_label.presence || t("community.cult_ui_illustration_globe_vercel.replay", default: REPLAY_WORDS)

      # The badge's words for each status: the given ones over the locale's.
      def words
        @words ||= begin
          given = (status_labels || {}).to_h.transform_keys(&:to_sym)
          STATUSES.to_h do |name|
            fallback = t("community.cult_ui_illustration_globe_vercel.status.#{name}", default: STATUS_WORDS.fetch(name))
            [ name, given[name].presence || fallback ]
          end
        end
      end

      def status_word = words.fetch(status.to_sym, status_name)

      # Controls on the page reach the globe by its id, so only a globe
      # with one carries what they change.
      def tunable? = html_attributes["id"].present?

      def labels_json = words.transform_keys(&:to_s).to_json

      def icons_json = node_data.map { |node| icon_setting(node[:icon]) }.to_json

      def icon_paths_json = ICON_PATHS.transform_keys(&:to_s).to_json

      def icon_setting(icon)
        case icon
        when nil then nil
        when Hash then { "d" => read(icon, :d), "view_box" => read(icon, :view_box) || read(icon, :viewBox) }.compact
        else icon.to_s
        end
      end

      def read(hash, key) = hash.is_a?(Hash) ? (hash[key] || hash[key.to_s]) : nil

      # -- The globe's geometry, as the original works it out --------------

      def meridian_a(index)
        RADIUS * Math.sin((index.abs / 4.0) * (Math::PI / 2)) * (index <=> 0)
      end

      def row_y(row) = CY - RADIUS + (row * ((2 * RADIUS) / 10.0))

      def point_on_meridian(meridian, row)
        a = meridian_a(meridian)
        y = row_y(row)
        t = (y - CY) / RADIUS.to_f
        x_off = a.abs * Math.sqrt([ 0, 1 - (t * t) ].max)
        { x: CX + (a >= 0 ? x_off : -x_off), y: y }
      end

      def horizontal_span(row)
        y = row_y(row)
        t = (y - CY) / RADIUS.to_f
        half = RADIUS * Math.sqrt([ 0, 1 - (t * t) ].max)
        { x1: CX - half, x2: CX + half, y: y }
      end

      # The arc's path from the north pole through each step: an elliptic
      # arc along a meridian, a straight line across to another.
      def build_path_data(trajectory)
        north_pole = { x: CX.to_f, y: (CY - RADIUS).to_f }
        points = trajectory.map { |meridian, row| point_on_meridian(meridian, row) }
        all_points = [ north_pole, *points ]
        parts = [ "M #{fixed(north_pole[:x], 2)} #{fixed(north_pole[:y], 2)}" ]

        (1...all_points.size).each do |index|
          point = all_points[index]
          meridian, sweep = if index == 1
            [ trajectory[0][0], trajectory[0][0] >= 0 ? 1 : 0 ]
          else
            arc_step(trajectory[index - 2], trajectory[index - 1])
          end
          parts << step_to(point, meridian, sweep)
        end

        [ parts.join(" "), all_points ]
      end

      # A step from one point to the next: along the meridian (and which way
      # round) when both are on it, else nil for a straight line.
      def arc_step(previous, current)
        previous_meridian, previous_row = previous
        current_meridian, current_row = current
        return [ nil, nil ] unless current_meridian == previous_meridian

        down = current_row > previous_row
        [ current_meridian, current_meridian >= 0 ? (down ? 1 : 0) : (down ? 0 : 1) ]
      end

      def step_to(point, meridian, sweep)
        a = meridian.nil? ? 0 : meridian_a(meridian).abs
        return "L #{fixed(point[:x], 2)} #{fixed(point[:y], 2)}" if a < 0.5

        "A #{fixed(a, 2)} #{RADIUS} 0 0 #{sweep} #{fixed(point[:x], 2)} #{fixed(point[:y], 2)}"
      end

      def meridian_d(meridian)
        a = meridian_a(meridian).abs
        "M #{CX} #{CY + RADIUS} A #{fixed(a, 3)} #{RADIUS} 0 0 #{meridian >= 0 ? 1 : 0} #{CX} #{CY - RADIUS}"
      end

      # -- The animation values ---------------------------------------------

      def dur = "#{number(duration)}s"

      # The arc's gradient and opacity: zero at the pole, then out to each
      # waypoint at full size, a beat at the node, gone, and back to the pole.
      def path_animation(waypoints)
        count = waypoints.size
        phases = count + 3
        first = waypoints.first
        last = waypoints.last
        frames = (0..phases).map do |index|
          if index.zero? then [ first, "0", "0" ]
          elsif index <= count then [ waypoints[index - 1], "140", "1" ]
          elsif index == count + 1 then [ last, "140", "1" ]
          elsif index == count + 2 then [ last, "0", "0" ]
          else [ first, "0", "0" ]
          end
        end
        {
          key_times: (0..phases).map { |index| fixed(index / phases.to_f, 4) }.join(";"),
          cx: frames.map { |point, _, _| fixed(point[:x], 1) }.join(";"),
          cy: frames.map { |point, _, _| fixed(point[:y], 1) }.join(";"),
          r: frames.map { |_, radius, _| radius }.join(";"),
          opacity: frames.map { |_, _, opacity| opacity }.join(";"),
          origin: first
        }
      end

      # The pulse's key times: still until the arc arrives, then it grows
      # and fades over a fifth of the run.
      def pulse_key_times(waypoint_count)
        arrival = waypoint_count / (waypoint_count + 3).to_f
        steps = [ arrival, [ arrival + 0.06, 0.97 ].min, [ arrival + 0.12, 0.98 ].min, [ arrival + 0.2, 0.99 ].min ]
        "0;#{steps.map { |step| fixed(step, 4) }.join(";")};1"
      end

      # The icon a node shows, as a path and the transform that fits it in
      # a 16 px box on the node; nil for a dot.
      def icon_mark(icon, x, y)
        d, view_box = case icon
        when nil then return nil
        when Hash then [ read(icon, :d), read(icon, :view_box) || read(icon, :viewBox) || ICON_VIEW_BOX ]
        else [ ICON_PATHS[icon.to_s.to_sym], ICON_VIEW_BOX ]
        end
        return nil if d.blank?

        { d: d, transform: icon_transform(view_box.to_s, x, y) }
      end

      def icon_transform(view_box, x, y)
        box_x, box_y, box_width, box_height = view_box.split(" ", -1).map { |part| js_number_from(part) }
        width = box_width.nil? || box_width.nan? || box_width.zero? ? 16 : box_width
        height = box_height.nil? || box_height.nan? || box_height.zero? ? 16 : box_height
        scale = ICON_SIZE / [ width, height ].max.to_f
        offset_x = x - ((width * scale) / 2) - ((box_x || Float::NAN) * scale)
        offset_y = y - ((height * scale) / 2) - ((box_y || Float::NAN) * scale)
        "translate(#{fixed(offset_x, 2)}, #{fixed(offset_y, 2)}) scale(#{fixed(scale, 4)})"
      end

      # -- Numbers written as the browser writes them -------------------------

      # Number#toFixed: the nearest figure with that many decimals, a tie
      # going up, and a minus kept on a negative that rounds to nothing.
      def fixed(number, digits)
        number = number.to_f
        return "NaN" if number.nan?

        scaled = number.abs.to_r * (10**digits)
        whole = scaled.floor
        whole += 1 if scaled - whole >= Rational(1, 2)
        text = whole.to_s.rjust(digits + 1, "0")
        text = "#{text[0...-digits]}.#{text[-digits..]}" if digits.positive?
        number.negative? ? "-#{text}" : text
      end

      # A number as the browser prints it: no ".0" on a whole one.
      def number(value)
        value = value.to_f
        value.finite? && value == value.round ? value.round.to_s : value.to_s
      end

      # Number(text): blank is 0, anything not a number is NaN.
      def js_number_from(text)
        return 0.0 if text.strip.empty?

        Float(text.strip, exception: false) || Float::NAN
      end

      def known_values
        errors.add(:status, "#{status.inspect} is not one of #{STATUSES.join(", ")}") unless STATUSES.include?(status.to_s.to_sym)
        errors.add(:duration, "must be above 0") unless duration.to_f.positive?
        errors.add(:accent_color, "is blank") if accent_color.to_s.strip.empty?
        errors.add(:nodes, "must be a list of { trajectory: } hashes") unless
          Array(nodes).all? { |node| node.is_a?(Hash) && read(node, :trajectory).is_a?(Array) }
      end
    end
  end
end
