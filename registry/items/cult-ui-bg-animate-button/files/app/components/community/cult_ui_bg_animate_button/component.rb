# frozen_string_literal: true

module Community
  module CultUiBgAnimateButton
    # A button on a named conic gradient that spins or pulses behind its
    # face: the gradient is a decorative layer much larger than the button,
    # centred on it and clipped to its corners, and the face above it holds
    # the label, the padding and a bevelled shadow. Without a gradient it is
    # a plain bevelled pill; without an animation the gradient stays still.
    # The motion is CSS and holds still under reduced motion. href: renders
    # the same thing as a link.
    #
    # Adapted from cult-ui's bg-animate-button (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example A call to action on a spinning gradient
    #   <%= cult_ui_bg_animate_button(gradient: :forest, animation: :spin) { "Get started" } %>
    # @example Submitting a form
    #   <%= cult_ui_bg_animate_button(type: :submit, gradient: :sunset, animation: :"spin-slow") { "Subscribe" } %>
    class Component < Poetry::Core::Component
      helper :cult_ui_bg_animate_button

      SIZES = %i[sm default lg].freeze
      SHADOWS = %i[flat soft base deep deeper].freeze
      ROUNDED = %i[full xl 2xl 3xl sm xs base].freeze
      GRADIENTS = %i[sunrise ocean candy forest sunset nebula default].freeze
      ANIMATIONS = %i[spin pulse spin-slow spin-fast].freeze
      TYPES = %i[button submit reset].freeze

      AGENT_RULES = [
        "The visible text is the content block; with none the button reads \"Button\".",
        "gradient: paints the background and animation: moves it; an animation without a gradient does nothing.",
        "Navigation passes href: (a real link); a form submit passes type: :submit. Never inline JavaScript."
      ].freeze

      style :size, default: :default, required: true, variants: SIZES,
                   doc: "The padding and text size: sm, default or lg."
      style :shadow, default: :soft, required: true, variants: SHADOWS,
                     doc: "The bevel: flat, soft, base, deep or deeper."
      style :rounded, default: :full, required: true, variants: ROUNDED,
                      doc: "The corners: full, xl, 2xl, 3xl, sm, xs or base."
      style :gradient, variants: GRADIENTS,
                       doc: "The background gradient; none leaves the button transparent. sunrise has no gradient of its own."
      style :animation, variants: ANIMATIONS,
                        doc: "How the gradient moves: spin (4s a turn), spin-slow (8s), spin-fast (2s) or pulse; none holds it still."

      option :type, :symbol, default: :button, doc: "The native button type; ignored when the button is a link."
      option :href, :string, doc: "The link target; renders an <a> in place of the <button>."
      option :disabled, :boolean, default: false,
                                  doc: "Ignores the pointer, drawn at full strength as the original's is (aria-disabled, " \
                                       "and no href, on a link)."

      validates :type, inclusion: { in: TYPES }

      part "cult-ui-bg-animate-button", "The button (or link) that clips the gradient to its corners; disabled natively, or aria-disabled on a link"
      part "cult-ui-bg-animate-button-gradient", "The decorative gradient layer behind the face, rendered when gradient: paints one"
      part "cult-ui-bg-animate-button-face", "The face over the gradient: the label, the padding and the bevel"

      # The root: a <button> with its type, or a link when href: is given;
      # disabled natively on the button, by aria-disabled on the link.
      def root_attributes
        return super("type" => type, "disabled" => (disabled || nil)) unless link?

        super("href" => (href unless disabled), "aria-disabled" => (disabled ? "true" : nil))
      end

      # The root element: a link when href: is given.
      # @api private
      def root_tag = link? ? :a : :button

      # True when the gradient paints a layer: sunrise has none.
      # @api private
      def gradient_layer? = gradient.present? && gradient != :sunrise

      # The gradient layer's classes: the layer, its gradient and its
      # animation, if any.
      # @api private
      def gradient_class
        class_names(css(:gradient), css(:"gradient_#{gradient}"), (css(:"animation_#{animation.to_s.tr("-", "_")}") if animation))
      end

      # The face's classes: its size, its bevel (flat has none) and, on a
      # gradient, the text that reads on it.
      # @api private
      def face_class
        class_names(css(:face), css(:"face_#{size}"), (css(:"shadow_#{shadow}") unless shadow == :flat), (css(:"text_#{gradient}") if gradient))
      end

      # The face text: the content block, or "Button" as in the original.
      # @api private
      def face_text = content.presence || t("community.cult_ui_bg_animate_button.label", default: "Button")

      # True when href: is given.
      # @api private
      def link? = href.present?

      private :root_tag, :gradient_layer?, :gradient_class, :face_class, :face_text, :link?
    end
  end
end
