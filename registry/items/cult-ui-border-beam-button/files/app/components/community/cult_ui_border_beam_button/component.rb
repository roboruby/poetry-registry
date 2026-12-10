# frozen_string_literal: true

module Community
  module CultUiBorderBeamButton
    # Poetry's button with a beam of coloured light travelling round its
    # border: a 1px stroke, a soft inner glow and a blurred bloom, painted
    # inside the button so they take its corners in every theme. sm keeps
    # the glow tight, md fills more of the face and line is a glow that
    # runs to and fro along the bottom edge. The palette's hue sways slowly
    # unless the colours are static. All of it is the item's stylesheet; a
    # small controller fades the beam in and out when a command button
    # asks, keeps aria-pressed on those buttons in step, and holds the beam
    # still while it is off screen. Under reduced motion the beam holds
    # still where it rests.
    #
    # Adapted from cult-ui's border-beam-button (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui, and the
    # beam from border-beam 1.4.1 (MIT, Copyright (c) 2026 Jakub Antalik),
    # https://github.com/Jakubantalik/Libraries.dev.
    #
    # @example A beam on an outline button, and a play/pause button for it
    #   <%= cult_ui_border_beam_button(id: "launch", variant: :outline) { "Get started" } %>
    #   <%= poetry_button(variant: :secondary, command: "--toggle", commandfor: "launch",
    #                     "aria-pressed": "true") { "Pause beam" } %>
    class Component < Poetry::Core::Component
      helper :cult_ui_border_beam_button

      BEAM_SIZES = %i[sm md line].freeze
      COLOR_VARIANTS = %i[colorful mono ocean sunset].freeze
      THEMES = %i[auto dark light].freeze
      # The caller's attributes the wrapper keeps; every other one rides on
      # the button.
      WRAPPER_KEYS = %w[id class style].freeze

      AGENT_RULES = [
        "The block is the button's content; an icon-only size (size: :\"icon-sm\") needs label: for its accessible name.",
        "Start and stop the beam with a command button (commandfor: the wrapper's id, command: \"--toggle\"), never by re-rendering it.",
        "variant:, size:, type:, href:, disabled:, label: and every other keyword (data:, aria:, command:) go to the button; " \
        "id:, class: and style: go to the wrapper."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-border-beam-button" do
            register
            action :command, on: :command
          end
        end
      end

      option :variant, :symbol, default: :default, doc: "Poetry's button variant."
      option :size, :symbol, default: :default, doc: "Poetry's button size; the icon sizes need label:."
      option :beam_size, :symbol, default: :sm,
                                  doc: "The beam: :sm a tight glow, :md a fuller one, :line a glow running along the bottom edge."
      option :color_variant, :symbol, default: :colorful, doc: "The palette: :colorful, :ocean, :sunset or :mono."
      option :theme, :symbol, default: :auto, doc: "The beam's light or dark strength; :auto follows the page's dark class."
      option :static_colors, :boolean, default: false, doc: "Stops the hue sway (mono never sways)."
      option :active, :boolean, default: true, doc: "Renders the beam on; false renders it off until a command starts it."
      option :strength, :float, doc: "Scales the whole beam, from 0 to 1."
      option :duration, :float, doc: "Seconds per turn (sm, md) or per run along the edge (line)."
      option :brightness, :float, doc: "The beam's brightness filter (1.3 when unset)."
      option :saturation, :float, doc: "The beam's saturation filter (the size's own when unset)."
      option :hue_range, :float, doc: "Degrees the hue sways either way (30 when unset; line caps it at 13)."
      option :button_class, :string, doc: "Classes for the button."
      option :type, :symbol, default: :button, doc: "The native button type."
      option :href, :string, doc: "Renders the button as a link to this address."
      option :disabled, :boolean, default: false, doc: "Disables the button."
      option :label, :string, doc: "The accessible name, for a button whose content is not text."

      validates :beam_size, inclusion: { in: BEAM_SIZES }
      validates :color_variant, inclusion: { in: COLOR_VARIANTS }
      validates :theme, inclusion: { in: THEMES }

      part "cult-ui-border-beam-button", "The wrapper: the beam's state and the command target",
           states: {
             "data-beam-size" => { condition: "always - beam_size:", values: BEAM_SIZES.map(&:to_s) },
             "data-color" => { condition: "always - color_variant:", values: COLOR_VARIANTS.map(&:to_s) },
             "data-theme" => { condition: "always - theme:", values: THEMES.map(&:to_s) },
             "data-static" => { condition: "always - static_colors:, or mono", values: %w[true false] },
             "data-active" => { condition: "always - active:, then each command", values: %w[true false] },
             "data-fading" => { condition: "while the beam fades out" },
             "data-paused" => { condition: "while the wrapper is off screen" }
           }
      part "cult-ui-border-beam-button-beam", "The frame inside the button: the inner glow (::before) and the stroke (::after)"
      part "cult-ui-border-beam-button-bloom", "The blurred bloom over the stroke"

      # The wrapper: the beam's state, the knobs given as options, and the
      # caller's id, class and style. Every other keyword rides on the button.
      def root_attributes
        passed = @html_attributes.to_attributes.keys.map(&:to_s) - WRAPPER_KEYS
        attrs = super(
          "data-beam-size" => beam_size.to_s,
          "data-color" => color_variant.to_s,
          "data-theme" => theme.to_s,
          "data-static" => (static_colors || color_variant == :mono).to_s,
          "data-active" => active.to_s
        ).except(*passed)
        style = [ knobs, attrs["style"] ].compact_blank.join("; ")
        style.empty? ? attrs : attrs.merge("style" => style)
      end

      private

      def button_options
        extras = @html_attributes.to_attributes.except(*WRAPPER_KEYS).symbolize_keys
        extras.merge(
          variant: variant, size: size, type: type, href: href.presence, disabled: disabled, label: label.presence,
          class: classnames(css(:button), (css(:button_icon) if size.to_s.start_with?("icon")), button_class)
        )
      end

      # The options given, as the custom properties the stylesheet reads.
      def knobs
        {
          "strength" => strength&.clamp(0.0, 1.0),
          "duration" => duration && "#{duration}s",
          "brightness" => brightness,
          "saturation" => saturation,
          "hue-range" => hue_range && "#{hue_range}deg"
        }.compact.map { |name, value| "--cult-ui-border-beam-button-#{name}: #{value}" }.join("; ").presence
      end

      def beam
        element_tag(:span, element_tag(:span, "", **element_attributes(:bloom)),
                    **element_attributes(:beam, { "aria-hidden" => "true" }))
      end
    end
  end
end
