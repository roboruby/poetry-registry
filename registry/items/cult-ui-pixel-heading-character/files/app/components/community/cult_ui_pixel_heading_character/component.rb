# frozen_string_literal: true

module Community
  module CultUiPixelHeadingCharacter
    # A heading whose every character wears one of five pixel faces
    # (square, grid, circle, triangle, line) and moves through them on
    # hover, on focus or on its own. The mode decides how: uniform gives
    # the whole heading one face that cycles; multi spreads the faces by
    # the golden ratio and cycles each character on a delay after the one
    # before; wave runs the faces from left to right; random scrambles each
    # character on every step. The server renders the faces at rest, each
    # character an aria-hidden span (spaces are plain spans and take no
    # place in the count), and the heading is named by its whole text.
    # A prefix stays still in a face of its own, and isolated characters
    # keep a sans or mono face. A label under the heading names the mode,
    # or uniform's current face, while the heading runs.
    #
    # The faces are the host's fonts: each reads a custom property
    # (--font-pixel-square, --font-pixel-grid, --font-pixel-circle,
    # --font-pixel-triangle, --font-pixel-line); where one is not defined
    # the heading's own font shows.
    #
    # A Stimulus controller runs the faces on a 50 ms step, as the original
    # does: hovering or focusing the heading starts a run from the
    # beginning, leaving or blurring it stops the run where it is, and
    # Enter or Space moves it on by one interval. auto_play: runs it from
    # the start. The run pauses off screen and in a hidden tab, and reduced
    # motion holds it still (Enter and Space still step).
    #
    # Adapted from cult-ui's pixel-heading-character (MIT, Copyright (c)
    # 2023 Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The
    # React version's as: is heading_level:, its children are text: or the
    # block's text, and onFontIndexChange is the change event.
    #
    # @example A heading that cycles on hover
    #   <%= cult_ui_pixel_heading_character(text: "Pixel Fonts", class: "text-5xl tracking-tight md:text-7xl") %>
    # @example A wave that runs on its own, with a still prefix and a sans x
    #   <%= cult_ui_pixel_heading_character(text: "expanded", prefix: "Shadcn,", prefix_font: :grid,
    #                                        isolate: { "x" => "sans" }, mode: :wave, auto_play: true,
    #                                        show_label: true, class: "text-6xl") %>
    class Component < Poetry::Core::Component
      helper :cult_ui_pixel_heading_character

      CONTROLLER = :"community--cult-ui-pixel-heading-character"
      # The pixel faces, in the order the modes count through them.
      FACES = %w[square grid circle triangle line].freeze
      # How the faces spread over the characters and move.
      MODES = %i[uniform multi wave random].freeze
      # The elements the heading may render as.
      LEVELS = %i[h1 h2 h3 h4 h5 h6].freeze
      # The faces an isolated character may keep.
      ISOLATE_FACES = %w[sans mono].freeze
      # The golden ratio: it keeps neighbouring characters in different faces.
      PHI = (1 + Math.sqrt(5)) / 2

      AGENT_RULES = [
        "The faces are the host's fonts, never bundled: define --font-pixel-square, --font-pixel-grid, " \
        "--font-pixel-circle, --font-pixel-triangle and --font-pixel-line (Geist Pixel's five faces in the " \
        "original); where one is missing the heading's own font shows.",
        "Size the heading with class: on the root (text-5xl tracking-tight md:text-7xl); the heading inherits it.",
        "With an id:, controls on the page tune it at once: data-cult-ui-pixel-heading-character-for: the id and " \
        "data-cult-ui-pixel-heading-character-option: an option's name (text, cycle_interval, stagger_delay, " \
        "default_font_index, auto_play, show_label, prefix, prefix_font, heading_level; isolate, " \
        "isolate_characters and isolate_font build isolate: from a switch, a field and a select). A button with " \
        "commandfor: the id and command: \"--mode\" (value: the mode) or \"--restart\" starts it again."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :text, from: :heading_text
            value :mode
            value :cycle_interval
            value :stagger_delay
            value :default_font_index
            value :auto_play
            value :show_label
            value :prefix, from: :prefix_text
            value :prefix_font
            value :isolate, from: :isolate_json
            value :heading_level
            value :labels, from: :labels_json
            action :command, on: :command
          end
        end
        on :heading do
          controller CONTROLLER do
            target :heading
            action :start, on: :mouseenter
            action :stop, on: :mouseleave
            action :start, on: :focus
            action :stop, on: :blur
            action :step, on: :keydown
          end
        end
        on :label do
          controller(CONTROLLER) { target :label }
        end
      end

      option :text, :string, doc: "The heading's words; the block's text when not given."
      option :mode, :symbol, default: :multi,
                             doc: "How the faces spread and move: :uniform (one face for all, cycling), :multi " \
                                  "(golden-ratio spread, each character cycling after the one before), :wave " \
                                  "(the faces flow left to right) or :random (each character scrambles)."
      option :cycle_interval, :integer, default: 150, doc: "Milliseconds between one face and the next, per character."
      option :stagger_delay, :integer, default: 50,
                                       doc: "Milliseconds each character starts after the one before (multi, wave " \
                                            "and random)."
      option :default_font_index, :integer, default: 0,
                                            doc: "The face uniform starts on, 0 to 4: square, grid, circle, " \
                                                 "triangle, line."
      option :auto_play, :boolean, default: false, doc: "Runs the faces from the start, with no hover or focus."
      option :show_label, :boolean, default: false, doc: "Shows the mode's name under the heading while it runs."
      option :prefix, :string, doc: "Still text before the moving characters, followed by a space."
      option :prefix_font, :symbol, default: :none, doc: "The prefix's face: :none (the heading's own) or a pixel face."
      option :isolate, ActiveModel::Type::Value.new,
             doc: "Characters that never move, each to \"sans\" or \"mono\": { \"x\" => \"sans\" }."
      option :heading_level, :symbol, default: :h1, doc: "The element the heading renders as, :h1 to :h6."

      validates :mode, inclusion: { in: MODES }
      validates :heading_level, inclusion: { in: LEVELS }
      validate :known_values

      part "cult-ui-pixel-heading-character", "The column holding the heading and its label; class: sizes the type " \
                                              "the heading inherits"
      part "cult-ui-pixel-heading-character-heading",
           "The heading, named by its whole text; it wears the face itself in uniform mode",
           states: { "data-state" => { condition: "always - active while it runs", values: %w[active idle] },
                     "data-mode" => { condition: "always - the mode", values: MODES.map(&:to_s) } }
      part "cult-ui-pixel-heading-character-prefix", "The still prefix (one span per character when isolate: is set)"
      part "cult-ui-pixel-heading-character-character", "One aria-hidden character, in the face its data-face names"
      part "cult-ui-pixel-heading-character-label",
           "The polite live output naming the mode, or uniform's face; seen while the heading runs"

      def call
        element_tag(:div, **root_attributes) do
          safe_join([ heading, label ])
        end
      end

      # The heading's words: text:, else the block's text.
      #
      # @return [String]
      def heading_text
        @heading_text ||= text.nil? ? helpers.strip_tags(content.to_s).then { CGI.unescapeHTML(_1) } : text.to_s
      end

      private

      def heading
        attributes = { "aria-label" => accessible_name, "tabindex" => "0", "data-state" => auto_play ? "active" : "idle",
                       "data-mode" => mode.to_s, "data-face" => (FACES[uniform_index] if uniform?) }
        element_tag(heading_level, **element_attributes(:heading, attributes)) do
          safe_join(prefix_parts + characters)
        end
      end

      # The prefix, still, and the space after it.
      def prefix_parts
        return [] if prefix_text.empty?

        still = prefix_font.to_s == "none" ? nil : prefix_font.to_s
        parts = if isolated.empty?
          [ prefix_span(prefix_text, still) ]
        else
          prefix_text.each_char.map { |char| prefix_span(char, isolated[char] || still) }
        end
        parts + [ tag.span(" ") ]
      end

      def prefix_span(words, face)
        tag.span(words, "data-slot" => "cult-ui-pixel-heading-character-prefix", "data-face" => face, "aria-hidden" => "true")
      end

      # The characters at rest: one aria-hidden span each, numbered by
      # their place among the characters that are not spaces. Uniform
      # renders the words as they are, in the heading's face.
      def characters
        return [ heading_text ] if uniform?

        place = -1
        heading_text.each_char.map do |char|
          next tag.span(" ") if char == " "

          place += 1
          tag.span(char, "data-slot" => "cult-ui-pixel-heading-character-character",
                         "data-face" => isolated[char] || FACES[resting_index(place)], "aria-hidden" => "true")
        end
      end

      def label
        element_tag(:output, label_text, **element_attributes(:label, { "aria-live" => "polite", "hidden" => (true unless show_label) }))
      end

      def label_text = uniform? ? labels[FACES[uniform_index]] : labels[mode.to_s]

      # The face each mode shows before it runs: wave counts along the
      # characters, multi and random spread them by the golden ratio.
      def resting_index(place) = mode.to_s == "wave" ? place % FACES.size : golden(place)

      def golden(place) = ((place * PHI * FACES.size) % FACES.size).floor

      def uniform? = mode.to_s == "uniform"

      def uniform_index = default_font_index.to_i.clamp(0, FACES.size - 1)

      def accessible_name = prefix_text.empty? ? heading_text : "#{prefix_text} #{heading_text}"

      def prefix_text = prefix.to_s

      # isolate: as single characters to faces; anything else is left out
      # (known_values says why).
      def isolated
        @isolated ||= (isolate.respond_to?(:to_h) ? isolate.to_h : {}).each_with_object({}) do |(char, face), map|
          map[char.to_s] = face.to_s if char.to_s.size == 1
        end
      end

      def isolate_json = isolated.to_json

      # The words the label shows, from the host's translations.
      def labels
        @labels ||= {
          "multi" => t("community.cult_ui_pixel_heading_character.modes.multi", default: "Multi"),
          "wave" => t("community.cult_ui_pixel_heading_character.modes.wave", default: "Wave"),
          "random" => t("community.cult_ui_pixel_heading_character.modes.random", default: "Random"),
          "square" => t("community.cult_ui_pixel_heading_character.faces.square", default: "Square"),
          "grid" => t("community.cult_ui_pixel_heading_character.faces.grid", default: "Grid"),
          "circle" => t("community.cult_ui_pixel_heading_character.faces.circle", default: "Circle"),
          "triangle" => t("community.cult_ui_pixel_heading_character.faces.triangle", default: "Triangle"),
          "line" => t("community.cult_ui_pixel_heading_character.faces.line", default: "Line")
        }
      end

      def labels_json = labels.to_json

      def known_values
        errors.add(:cycle_interval, "must be above 0") unless cycle_interval.to_i.positive?
        errors.add(:stagger_delay, "must not be below 0") if stagger_delay.to_i.negative?
        errors.add(:default_font_index, "runs from 0 to 4") unless (0...FACES.size).cover?(default_font_index.to_i)
        errors.add(:prefix_font, "#{prefix_font.inspect} is not none or one of #{FACES.join(", ")}") unless
          ([ "none" ] + FACES).include?(prefix_font.to_s)
        errors.add(:isolate, "takes a Hash of characters to sans or mono") unless isolate.nil? || isolate.is_a?(Hash)
        isolated.each_value do |face|
          errors.add(:isolate, "#{face.inspect} is not one of #{ISOLATE_FACES.join(", ")}") unless ISOLATE_FACES.include?(face)
        end
      end
    end
  end
end
