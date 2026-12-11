# frozen_string_literal: true

module Community
  module CultUiLightboard
    # A board of round lights on a canvas that scrolls a text across it,
    # one column at a time. Each letter is drawn from a five-row font,
    # scaled by whole steps to fit the rows: the letter's lit cells glow
    # dim, the rest of its band bright, and the rows above and below take
    # the background colour, so the words read dark on a bright band. The
    # board fills its box's width with as many columns as fit. Hovering a
    # board stops it unless paused: holds or releases it from the page;
    # with drawing: a press and a drag paint a line of lights in the draw
    # state's colour into the pattern, so the marks scroll with the words.
    #
    # The server renders the box at the board's height and the canvas with
    # its name; a Stimulus controller builds the pattern, draws it at the
    # screen's pixel density, scrolls it (paused off screen, in a hidden
    # tab, and held on its first frame under reduced motion, where drawing
    # still works) and paints the strokes. Buttons on the page cycle the
    # draw state and toggle the hold for the boards they name.
    #
    # Adapted from cult-ui's lightboard (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example A ticker in the original's colours
    #   <%= cult_ui_lightboard(text: "Hello World", rows: 7, update_interval: 150) %>
    # @example A sketchpad that holds still, with buttons that drive it
    #   <%= cult_ui_lightboard(text: "", label: "Sketchpad", rows: 22, light_size: 6, gap: 2,
    #                          drawing: true, paused: true, id: "sketchpad",
    #                          colors: { draw_line: "#6CF2E8" }) %>
    #   <%= poetry_button("data-cult-ui-lightboard-for": "sketchpad",
    #                     "data-cult-ui-lightboard-command": "draw-state",
    #                     "data-cult-ui-lightboard-label": "Draw Color: %{state}") { "Draw Color: 2" } %>
    class Component < Poetry::Core::Component
      helper :cult_ui_lightboard

      # The original's colours for each state of a light.
      COLORS = {
        draw_line: "rgba(160, 160, 200, 0.7)",
        background: "rgba(30, 30, 40, 0.3)",
        text_dim: "rgba(100, 100, 140, 0.5)",
        text_bright: "rgba(220, 220, 255, 0.9)"
      }.freeze
      # The fonts the board draws in.
      FONTS = %i[default seven_segment].freeze
      # The rows of every glyph in both fonts.
      GLYPH_ROWS = 5

      AGENT_RULES = [
        "text: scrolls across the board in capitals; the default font has A to Z and the space, " \
        "font: :seven_segment the digits 0 and 1. Any other character draws as a space.",
        "rows: is at least 5; the font grows by whole steps (rows / 5) and the board is " \
        "rows * (light_size + gap) pixels tall. Its columns fill the box's width.",
        "colors: takes draw_line, background, text_dim and text_bright, any CSS colour; the rest keep the " \
        "original's. Put the board on a dark surface (class=\"dark bg-background\" round it), as the original does.",
        "Buttons drive boards by id: data-cult-ui-lightboard-for: the ids, and data-cult-ui-lightboard-command: " \
        "draw-state (cycles 0, 1, 2, 3, with data-cult-ui-lightboard-label: \"... %{state}\") or scroll (toggles " \
        "the hold, with data-cult-ui-lightboard-label-held: and data-cult-ui-lightboard-label-running:)."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-lightboard" do
            register
            value :text
            value :rows
            value :light_size
            value :gap
            value :update_interval
            value :font, from: :font_name
            value :draw_line_color
            value :background_color
            value :text_dim_color
            value :text_bright_color
            value :drawing
            value :draw_state
            value :paused, if: -> { !paused.nil? }
          end
        end
        on :canvas do
          controller :"community--cult-ui-lightboard" do
            target :canvas
            action :enter, on: :mouseenter
            action :leave, on: :mouseleave
            action :press, on: :pointerdown
            action :trace, on: :pointermove
            action :lift, on: %i[pointerup pointercancel pointerleave]
          end
        end
      end

      option :text, :string, default: "", doc: "The words that scroll across the board, drawn in capitals."
      option :rows, :integer, default: 5, doc: "Rows of lights, at least 5; the letters grow by whole steps of 5 rows."
      option :light_size, :float, default: 4.0, doc: "Each light's diameter in pixels."
      option :gap, :float, default: 1.0, doc: "Pixels between lights."
      option :update_interval, :float, default: 10.0,
                                       doc: "Milliseconds between the extra steps the board takes on top of one " \
                                            "column a frame: it scrolls 60 + 1000 / update_interval columns a " \
                                            "second, the extra steps at most one a frame."
      option :font, :symbol, default: :default, doc: "The font: :default (A to Z) or :seven_segment (0 and 1)."
      option :colors, ActiveModel::Type::Value.new,
             doc: "Colours by light state, any CSS colour: draw_line (painted lights), background (the rows " \
                  "round the letters), text_dim (the letters), text_bright (the band behind them). Each one " \
                  "not given keeps the original's."
      option :drawing, :boolean, default: false,
                                 doc: "Lets a press and a drag paint lights in the draw state's colour."
      option :draw_state, :integer, default: 2,
                                    doc: "The state a stroke paints: 0 background, 1 text_dim, 2 draw_line, 3 text_bright."
      option :paused, :boolean,
             doc: "Holds the board still when true and runs it when false, whatever the pointer does; " \
                  "when not given, hovering the board stops it."
      option :label, :string, doc: "The board's name for screen readers; its text when blank."

      validate :known_values

      part "cult-ui-lightboard", "The box the board fills, as tall as its rows"
      part "cult-ui-lightboard-canvas", "The canvas the lights are drawn on, named for screen readers",
           states: { "data-drawing" => "drawing: is on (a pointer cursor)" }
      part "cult-ui-lightboard-hint", "How to draw, for screen readers, when drawing: is on"

      def call
        element_tag(:div, **root_attributes) do
          safe_join([ element_tag(:canvas, "", **element_attributes(:canvas, canvas_attributes)),
                      (element_tag(:span, hint, **element_attributes(:hint, { "id" => hint_id })) if drawing) ].compact)
        end
      end

      private

      def canvas_attributes
        { "width" => "0", "height" => board_height.to_s, "role" => "img", "aria-label" => board_name,
          "aria-describedby" => (hint_id if drawing), "data-drawing" => (true if drawing) }
      end

      # The board's height in pixels, which the canvas holds before it is drawn.
      def board_height = (rows * (light_size + gap)).ceil

      def board_name
        label.presence || text.to_s.strip.presence || t("community.cult_ui_lightboard.name", default: "Light board")
      end

      def hint
        t("community.cult_ui_lightboard.hint", default: "Press and drag on the board to light it up.")
      end

      def hint_id = @hint_id ||= "#{poetry_instance_id("cult-ui-lightboard")}-hint"

      def palette = COLORS.merge((colors || {}).to_h.transform_keys(&:to_sym))
      def font_name = font.to_s
      def draw_line_color = palette[:draw_line].to_s
      def background_color = palette[:background].to_s
      def text_dim_color = palette[:text_dim].to_s
      def text_bright_color = palette[:text_bright].to_s

      def known_values
        errors.add(:rows, "must be at least #{GLYPH_ROWS}, the font's height") if rows.to_i < GLYPH_ROWS
        errors.add(:light_size, "must be above 0") unless light_size.to_f.positive?
        errors.add(:gap, "must not be below 0") if gap.to_f.negative?
        errors.add(:update_interval, "must be above 0") unless update_interval.to_f.positive?
        errors.add(:draw_state, "runs from 0 to 3") unless (0..3).cover?(draw_state.to_i)
        errors.add(:font, "#{font.inspect} is not one of #{FONTS.join(", ")}") unless FONTS.include?(font.to_s.to_sym)
        known_colors
      end

      def known_colors
        return if colors.nil?
        return errors.add(:colors, "takes a Hash of draw_line, background, text_dim and text_bright") unless colors.respond_to?(:to_h)

        unknown = colors.to_h.keys.map(&:to_sym) - COLORS.keys
        errors.add(:colors, "has no #{unknown.join(", ")}: it takes #{COLORS.keys.join(", ")}") if unknown.any?
        palette.each { |key, color| errors.add(:colors, "#{key} is blank") if color.to_s.strip.empty? }
      end
    end
  end
end
