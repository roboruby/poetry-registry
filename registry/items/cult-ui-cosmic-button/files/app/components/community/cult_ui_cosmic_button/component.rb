# frozen_string_literal: true

module Community
  module CultUiCosmicButton
    # A button (or a link) wrapped in a lime conic-gradient rim: two
    # decorative layers, much larger than the button, spin behind its face,
    # a highlight layer in the opposite direction, both clipped to the
    # rounded frame. Hovering grows the clipped layers three pixels past the
    # frame and deepens the face's shadow; pressing shrinks the face a
    # little. The motion is CSS and holds still under reduced motion.
    #
    # Adapted from cult-ui's cosmic-button (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example A call to action
    #   <%= cult_ui_cosmic_button { "Cosmic button goes brrr" } %>
    # @example A link that opens in a new tab
    #   <%= cult_ui_cosmic_button(href: "https://example.com", target: "_blank") { "Visit" } %>
    class Component < Poetry::Core::Component
      helper :cult_ui_cosmic_button

      TYPES = %i[button submit reset].freeze

      AGENT_RULES = [
        "The visible text is the content block; with none the button reads \"Placeholder text\".",
        "Navigation passes href: (a real link; target: and rel: land on it); a form submit passes type: :submit. Never inline JavaScript."
      ].freeze

      option :type, :symbol, default: :button, doc: "The native button type; ignored when the button is a link."
      option :href, :string, doc: "The link target; renders an <a> in place of the <button>."

      validates :type, inclusion: { in: TYPES }

      part "cult-ui-cosmic-button", "The button (or link) that frames the rim and the face"
      part "cult-ui-cosmic-button-rim", "A clipped layer behind the face; it grows on hover"
      part "cult-ui-cosmic-button-spin", "The oversized conic gradient turning inside a rim"
      part "cult-ui-cosmic-button-face", "The face over the rim: the label, the padding and the shadow"

      # The root: a <button> with its type, or a link when href: is given.
      def root_attributes
        link? ? super() : super("type" => type)
      end

      # The root element: a link when href: is given.
      # @api private
      def root_tag = link? ? :a : :button

      # The face text: the content block, or the original's placeholder.
      # @api private
      def face_text = content.presence || t("community.cult_ui_cosmic_button.label", default: "Placeholder text")

      # True when href: is given.
      # @api private
      def link? = href.present?

      private :root_tag, :face_text, :link?
    end
  end
end
