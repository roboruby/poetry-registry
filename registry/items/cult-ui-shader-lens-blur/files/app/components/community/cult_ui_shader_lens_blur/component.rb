# frozen_string_literal: true

module Community
  module CultUiShaderLensBlur
    # A black, rounded frame in which a WebGL2 shader draws one shape (a
    # square outline, a solid circle, a hollow circle or a triangle) that
    # breathes and fills with a drifting gradient of four colours. A lens
    # follows the pointer over the frame: inside it (or, inverted, outside
    # it) the colours turn towards their opposites and the shape's edge
    # softens. With hover off, the lens moves only while the pointer is
    # pressed. A line of text at the bottom left says how to interact. The
    # frame fades in. A Stimulus controller runs the shader: it pauses off
    # screen and in a hidden tab, draws one still frame under reduced
    # motion (the lens still follows the pointer), lightens the shape in
    # the dark scheme, and takes every option again at runtime from its
    # values or from controls on the page. Without WebGL2 the frame and its
    # line still show.
    #
    # Adapted from cult-ui's shader-lens-blur (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The
    # fragment shader is the original's own, run on raw WebGL2 rather than
    # a scene library; the original's shared configuration is this
    # component's options.
    #
    # @example The original's triangle, 400 px tall
    #   <%= cult_ui_shader_lens_blur %>
    # @example A solid circle in theme colours, the lens moving only while pressed
    #   <%= cult_ui_shader_lens_blur(variation: :solid_circle, enable_hover: false, height: 320,
    #                                colors: ["var(--chart-1)", "var(--chart-2)", "var(--chart-3)", "var(--chart-4)"]) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_shader_lens_blur

      # The shapes the shader draws, by name and by the original's number.
      VARIATIONS = { square: 0, solid_circle: 1, hollow_circle: 2, triangle: 3 }.freeze
      # The original's four colours: lime, periwinkle, pink and cyan.
      DEFAULT_COLORS = %w[#D5F981 #A1BBE7 #F2BAE2 #68E8FA].freeze
      WIDTH = "100%"
      HEIGHT = "400px"
      # A colour is a CSS colour or a var() of one: words, digits, #, and
      # the punctuation of a colour function.
      COLOR = %r{\A[#\w\s().,%+\-/]+\z}
      # A length is a number (pixels) or a CSS length, a calc() included.
      LENGTH = %r{\A[\w\s().,%+\-*/]+\z}
      NUMBER = /\A\d+(?:\.\d+)?\z/

      AGENT_RULES = [
        "A decorative shader in a black frame, 100% wide and 400px tall by default: width: and height: take a CSS " \
        "length or a number of pixels.",
        "variation: is :square, :solid_circle, :hollow_circle or :triangle (or the original's 0 to 3); colors: " \
        "takes exactly four CSS colours, theme tokens such as var(--chart-1) included.",
        "With an id:, a control on the page tunes it at once: data-cult-ui-shader-lens-blur-for: the id and " \
        "data-cult-ui-shader-lens-blur-option: variation, color1 to color4, enable_hover, invert_mouse, width or " \
        "height, on a poetry_select, a cult_ui_color_picker, a poetry_switch, a poetry_slider or an input."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-shader-lens-blur" do
            register
            value :variation, from: :variation_number
            value :colors, from: :colors_json
            value :enable_hover
            value :invert_mouse
            value :width, from: :width_css
            value :height, from: :height_css
            value :words, from: :words_json
          end
        end
        on :canvas do
          controller(:"community--cult-ui-shader-lens-blur") { target :canvas }
        end
        on :label do
          controller(:"community--cult-ui-shader-lens-blur") { target :label }
        end
      end

      option :variation, ActiveModel::Type::Value.new, default: :triangle,
                                                       doc: "The shape: :square (an outline), :solid_circle, " \
                                                            ":hollow_circle or :triangle, or the original's 0 to 3."
      option :colors, ActiveModel::Type::Value.new, default: DEFAULT_COLORS,
                                                    doc: "The gradient's four CSS colours, theme tokens included."
      option :enable_hover, :boolean, default: true,
                                      doc: "The lens follows the pointer over the frame; off, it moves only while " \
                                           "the pointer is pressed."
      option :invert_mouse, :boolean, default: true,
                                      doc: "The colours turn outside the lens rather than inside it."
      option :width, ActiveModel::Type::Value.new, default: WIDTH,
                                                   doc: "The frame's width: a CSS length, or a number of pixels."
      option :height, ActiveModel::Type::Value.new, default: HEIGHT,
                                                    doc: "The frame's height: a CSS length, or a number of pixels."

      validate :known_values

      part "cult-ui-shader-lens-blur", "The black, rounded frame, sized by width: and height:"
      part "cult-ui-shader-lens-blur-canvas", "The canvas the shader draws on, over the whole frame"
      part "cult-ui-shader-lens-blur-label", "The line at the bottom left that says how to interact"

      # The root carries the size as custom properties when it is not the
      # original's (the item's stylesheet reads them).
      def root_attributes
        super("style" => custom_properties)
      end

      # The line the frame shows for its hover and inversion settings.
      # @api private
      def label_text
        return words[:idle] unless enable_hover

        invert_mouse ? words[:inverted] : words[:normal]
      end

      private

      def variation_number
        given = variation.is_a?(String) && variation.match?(/\A\d\z/) ? variation.to_i : variation
        given.is_a?(Integer) ? given : VARIATIONS[given.to_s.to_sym]
      end

      def palette = Array(colors).map { _1.to_s.strip }

      def colors_json = palette.to_json

      def width_css = length(width)

      def height_css = length(height)

      # A number is pixels, as the original's style takes it.
      def length(value)
        text = value.to_s.strip
        text.match?(NUMBER) ? "#{text}px" : text
      end

      # The three lines, in the host's words, for the controller to swap.
      def words
        @words ||= {
          inverted: t("community.cult_ui_shader_lens_blur.inverted",
                      default: "Inverted mouse interaction using mouse or touch"),
          normal: t("community.cult_ui_shader_lens_blur.normal", default: "Normal mouse interaction using mouse or touch"),
          idle: t("community.cult_ui_shader_lens_blur.idle", default: "Interact with the animation using mouse or touch")
        }
      end

      def words_json = words.to_json

      def custom_properties
        properties = []
        properties << "--community-cult-ui-shader-lens-blur-width: #{width_css}" unless width_css == WIDTH
        properties << "--community-cult-ui-shader-lens-blur-height: #{height_css}" unless height_css == HEIGHT
        properties.join("; ").presence
      end

      def known_values
        unless VARIATIONS.value?(variation_number)
          errors.add(:variation, "#{variation.inspect} is not one of #{VARIATIONS.keys.join(", ")} or 0 to 3")
        end
        errors.add(:colors, "takes four colours") unless palette.size == 4
        bad = palette.reject { _1.match?(COLOR) }
        errors.add(:colors, "#{bad.first.inspect} is not a CSS colour") if bad.any?
        { width: width_css, height: height_css }.each do |name, css|
          errors.add(name, "#{css.inspect} is not a CSS length") unless css.match?(LENGTH)
        end
      end
    end
  end
end
