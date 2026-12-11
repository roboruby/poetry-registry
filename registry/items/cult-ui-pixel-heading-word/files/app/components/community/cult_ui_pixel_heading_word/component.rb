# frozen_string_literal: true

module Community
  module CultUiPixelHeadingWord
    # A heading whose whole word wears one of five pixel faces (square,
    # grid, circle, triangle, line) and changes it on hover or focus. Two
    # modes: with hover_font: set it swaps to that face while hovered or
    # focused and back to its resting face when left; without it, hovering
    # steps through every face on a timer (cycle_interval:) from the
    # current one, leaving stops it where it is, and Enter or Space steps
    # once. A label under the heading names the face while the heading is
    # active. The resting face is initial_font:, or default_font_index:
    # (0 to 4) when that is not given.
    #
    # The faces are the host's fonts: each reads a custom property
    # (--font-pixel-square, --font-pixel-grid, --font-pixel-circle,
    # --font-pixel-triangle, --font-pixel-line); where one is not defined
    # the heading's own font shows. Reduced motion holds the timer still; a
    # swap is not motion and still happens.
    #
    # Adapted from cult-ui's pixel-heading-word (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The React
    # version's as: is heading_level:, its children are text: or the
    # block's text, and onFontIndexChange is the change event.
    #
    # @example A heading that cycles on hover
    #   <%= cult_ui_pixel_heading_word(text: "Pixel Fonts", show_label: true, class: "text-5xl tracking-tight md:text-7xl") %>
    # @example A heading that swaps square for circle
    #   <%= cult_ui_pixel_heading_word(text: "Swap on hover", initial_font: :square, hover_font: :circle, class: "text-6xl") %>
    class Component < Poetry::Core::Component
      helper :cult_ui_pixel_heading_word

      CONTROLLER = :"community--cult-ui-pixel-heading-word"
      # The pixel faces, in the order the cycle counts through them.
      FACES = %w[square grid circle triangle line].freeze
      # The elements the heading may render as.
      LEVELS = %i[h1 h2 h3 h4 h5 h6].freeze

      AGENT_RULES = [
        "The faces are the host's fonts, never bundled: define --font-pixel-square, --font-pixel-grid, " \
        "--font-pixel-circle, --font-pixel-triangle and --font-pixel-line (Geist Pixel's five faces in the " \
        "original); where one is missing the heading's own font shows.",
        "Size the heading with class: on the root (text-5xl tracking-tight md:text-7xl); the heading inherits it.",
        "With an id:, controls on the page tune it at once: data-cult-ui-pixel-heading-word-for: the id and " \
        "data-cult-ui-pixel-heading-word-option: an option's name (text, initial_font, default_font_index, " \
        "hover_font, cycle_interval, show_label, disable_hover, disable_cycling, heading_level). A button with " \
        "commandfor: the id and command: \"--initial\" or \"--hover\" (value: a face, or cycle for --hover) sets " \
        "the resting face or the hover behavior, and wears aria-pressed."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :text, from: :heading_text
            value :initial_font, from: :initial_name
            value :default_font_index
            value :hover_font, from: :hover_name
            value :cycle_interval
            value :show_label
            value :disable_hover
            value :disable_cycling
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
            action :activate, on: :focus
            action :deactivate, on: :blur
            action :step, on: :keydown
          end
        end
        on :label do
          controller(CONTROLLER) { target :label }
        end
      end

      option :text, :string, doc: "The heading's words; the block's text when not given."
      option :initial_font, :symbol, doc: "The resting face: :square, :grid, :circle, :triangle or :line."
      option :default_font_index, :integer, default: 0,
                                            doc: "The resting face by number, 0 to 4, when initial_font: is not given."
      option :hover_font, :symbol, doc: "The face shown while hovered or focused; swaps to it. Not given: hovering cycles."
      option :cycle_interval, :integer, default: 300, doc: "Milliseconds between faces while hovering in cycle mode."
      option :show_label, :boolean, default: false, doc: "Shows the face's name under the heading while it is active."
      option :disable_hover, :boolean, default: false, doc: "Ignores hover, focus and the keys: the heading keeps its resting face."
      option :disable_cycling, :boolean, default: false,
                                         doc: "Stops the timer and the key step in cycle mode; swapping still works."
      option :heading_level, :symbol, default: :h1, doc: "The element the heading renders as, :h1 to :h6."

      validates :heading_level, inclusion: { in: LEVELS }
      validate :known_values

      part "cult-ui-pixel-heading-word", "The column holding the heading and its label; class: sizes the type the " \
                                         "heading inherits"
      part "cult-ui-pixel-heading-word-heading",
           "The heading, in the face its data-face names",
           states: { "data-state" => { condition: "always - active while hovered or focused", values: %w[active idle] } }
      part "cult-ui-pixel-heading-word-label", "The polite live output naming the face; seen while the heading is active"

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
        attributes = { "tabindex" => "0", "data-state" => "idle", "data-face" => FACES[rest_index] }
        element_tag(heading_level, heading_text, **element_attributes(:heading, attributes))
      end

      def label
        element_tag(:output, labels[FACES[rest_index]],
                    **element_attributes(:label, { "aria-live" => "polite", "hidden" => (true unless show_label) }))
      end

      # The resting face: initial_font:, else default_font_index:.
      def rest_index = initial_font.blank? ? default_font_index.to_i.clamp(0, FACES.size - 1) : FACES.index(initial_font.to_s).to_i

      def initial_name = initial_font.to_s

      def hover_name = hover_font.to_s

      # The words the label shows, from the host's translations.
      def labels
        @labels ||= FACES.to_h do |face|
          [ face, t("community.cult_ui_pixel_heading_word.faces.#{face}", default: face.capitalize) ]
        end
      end

      def labels_json = labels.to_json

      def known_values
        errors.add(:cycle_interval, "must be above 0") unless cycle_interval.to_i.positive?
        errors.add(:default_font_index, "runs from 0 to 4") unless (0...FACES.size).cover?(default_font_index.to_i)
        errors.add(:initial_font, "#{initial_font.inspect} is not one of #{FACES.join(", ")}") unless
          initial_font.blank? || FACES.include?(initial_font.to_s)
        errors.add(:hover_font, "#{hover_font.inspect} is not one of #{FACES.join(", ")}") unless
          hover_font.blank? || FACES.include?(hover_font.to_s)
      end
    end
  end
end
