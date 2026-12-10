# frozen_string_literal: true

module Community
  module CultUiBorderBeamInput
    # Poetry's input, or its input group, with a beam of coloured light
    # travelling along its border: a 1px stroke, a soft inner glow and a
    # blurred bloom, laid over the control's box inside a wrapper that is
    # the control's width. line (the default) is a glow that runs to and
    # fro along the bottom edge, sm keeps the glow tight and md fills more
    # of the border. The palette's hue sways slowly unless the colours are
    # static. All of it is the item's stylesheet; under reduced motion the
    # beam holds still where it rests. The field is Poetry's own, so its
    # corners, surface, focus ring and invalid state are the theme's.
    #
    # Adapted from cult-ui's border-beam-input (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui, and the
    # beam from border-beam 1.4.1 (MIT, Copyright (c) 2026 Jakub Antalik),
    # https://github.com/Jakubantalik/Libraries.dev.
    #
    # @example A single input
    #   <%= cult_ui_border_beam_input(placeholder: "Email", type: "email", name: "email") %>
    #
    # @example A pill search group
    #   <%= cult_ui_border_beam_input(pill: true, class: "max-w-md") do %>
    #     <%= poetry_input_group_addon { poetry_icon(name: :search) } %>
    #     <%= poetry_input_group_input(placeholder: "Search", type: "search") %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_border_beam_input

      BEAM_SIZES = %i[sm md line].freeze
      COLOR_VARIANTS = %i[colorful mono ocean sunset].freeze
      THEMES = %i[auto dark light].freeze
      # The caller's attributes the wrapper keeps; with no block every other
      # one rides on the input (an input group keeps id too).
      WRAPPER_KEYS = %w[class style].freeze

      AGENT_RULES = [
        "No block draws the beam round a Poetry input; type:, name:, value:, placeholder:, disabled:, invalid: and every " \
        "other keyword (id:, aria:, data:) go to the input, class: to the wrapper.",
        "A block draws it round a Poetry input group: put poetry_input_group_addon and poetry_input_group_input in it, " \
        "never a plain poetry_input.",
        "The control still needs its label; use poetry_label (sr-only is fine)."
      ].freeze

      option :beam_size, :symbol, default: :line,
                                  doc: "The beam: :line a glow running along the bottom edge, :sm a tight glow, :md a fuller one."
      option :color_variant, :symbol, default: :colorful, doc: "The palette: :colorful, :ocean, :sunset or :mono."
      option :theme, :symbol, default: :auto, doc: "The beam's light or dark strength; :auto follows the page's dark class."
      option :static_colors, :boolean, default: false, doc: "Stops the hue sway (mono never sways)."
      option :active, :boolean, default: true, doc: "Renders the beam on; false renders it off."
      option :pill, :boolean, default: false, doc: "A fully rounded field, h-9."
      option :strength, :float, doc: "Scales the whole beam, from 0 to 1."
      option :duration, :float, doc: "Seconds per run along the edge (per turn for sm and md)."
      option :brightness, :float, doc: "The beam's brightness filter (1.3 when unset)."
      option :saturation, :float, doc: "The beam's saturation filter (the size's own when unset)."
      option :hue_range, :float, doc: "Degrees the hue sways either way (30 when unset; line caps it at 13)."
      option :input_class, :string, doc: "Classes for the input (no block) or the input group (a block)."
      option :type, :string, default: "text", doc: "The input's native type (no block)."
      option :name, :string, doc: "The input's param name (no block)."
      option :value, :string, doc: "The input's value (no block)."
      option :placeholder, :string, doc: "The input's placeholder (no block)."
      option :disabled, :boolean, default: false, doc: "Disables the input (no block)."
      option :invalid, :boolean, default: false, doc: "Marks the input aria-invalid (no block)."

      validates :beam_size, inclusion: { in: BEAM_SIZES }
      validates :color_variant, inclusion: { in: COLOR_VARIANTS }
      validates :theme, inclusion: { in: THEMES }

      part "cult-ui-border-beam-input", "The wrapper: the beam's state, as wide as the control",
           states: {
             "data-beam-size" => { condition: "always - beam_size:", values: BEAM_SIZES.map(&:to_s) },
             "data-color" => { condition: "always - color_variant:", values: COLOR_VARIANTS.map(&:to_s) },
             "data-theme" => { condition: "always - theme:", values: THEMES.map(&:to_s) },
             "data-static" => { condition: "always - static_colors:, or mono", values: %w[true false] },
             "data-active" => { condition: "always - active:", values: %w[true false] },
             "data-pill" => { condition: "always - pill:", values: %w[true false] }
           }
      part "cult-ui-border-beam-input-beam", "The frame over the control's box: the inner glow (::before) and the stroke (::after)"
      part "cult-ui-border-beam-input-bloom", "The blurred bloom over the stroke"

      # The wrapper: the beam's state, the knobs given as options and the
      # caller's id, class and style (with no block those ride on the input).
      def root_attributes
        attrs = super(
          "data-beam-size" => beam_size.to_s,
          "data-color" => color_variant.to_s,
          "data-theme" => theme.to_s,
          "data-static" => (static_colors || color_variant == :mono).to_s,
          "data-active" => active.to_s,
          "data-pill" => pill.to_s
        )
        attrs = attrs.except(*(passed_keys - WRAPPER_KEYS - (group? ? %w[id] : [])))
        style = [ knobs, attrs["style"] ].compact_blank.join("; ")
        style.empty? ? attrs : attrs.merge("style" => style)
      end

      # True when the block holds an input group.
      def group? = content?

      private

      def passed_keys = @html_attributes.to_attributes.keys.map(&:to_s)

      # No block: the keywords the wrapper does not keep ride on the input.
      def input_options
        extras = @html_attributes.to_attributes.except(*WRAPPER_KEYS).symbolize_keys
        extras.merge(
          type: type, name: name, value: value.presence, placeholder: placeholder.presence,
          disabled: disabled, invalid: invalid,
          class: classnames(css(:input), (css(:pill) if pill), input_class)
        )
      end

      def group_options
        { class: classnames(css(:group), (css(:pill) if pill), input_class) }
      end

      # The options given, as the custom properties the stylesheet reads.
      def knobs
        {
          "strength" => strength&.clamp(0.0, 1.0),
          "duration" => duration && "#{duration}s",
          "brightness" => brightness,
          "saturation" => saturation,
          "hue-range" => hue_range && "#{hue_range}deg"
        }.compact.map { |key, val| "--cult-ui-border-beam-input-#{key}: #{val}" }.join("; ").presence
      end

      def beam
        element_tag(:span, element_tag(:span, "", **element_attributes(:bloom)),
                    **element_attributes(:beam, { "aria-hidden" => "true" }))
      end
    end
  end
end
