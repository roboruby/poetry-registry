# frozen_string_literal: true

module Community
  module MagicuiInteractiveHoverButton
    # A pill button with a small dot beside its label. On hover or keyboard
    # focus the dot swells until it floods the pill with the primary color,
    # the label slides right and fades, and a second copy of the label with
    # an arrow slides in from the right. href: renders the same thing as a
    # link. Motion is CSS transitions and stops under reduced motion.
    #
    # Adapted from Magic UI's interactive-hover-button (MIT, Copyright (c)
    # Magic UI), https://github.com/magicuidesign/magicui.
    #
    # @example A call to action
    #   <%= magicui_interactive_hover_button { "Get started" } %>
    # @example A link
    #   <%= magicui_interactive_hover_button(href: "/pricing") { "See pricing" } %>
    class Component < Poetry::Core::Component
      helper :magicui_interactive_hover_button

      TYPES = %i[button submit reset].freeze

      AGENT_RULES = [
        "The visible text is the content block; with none the button reads \"Button\".",
        "Navigation passes href: (a real link); a form submit passes type: :submit. Never inline JavaScript."
      ].freeze

      option :type, :symbol, default: :button, doc: "The native button type; ignored when the button is a link."
      option :href, :string, doc: "The link target; renders an <a> in place of the <button>."

      validates :type, inclusion: { in: TYPES }

      part "magicui-interactive-hover-button", "The pill button (or link) that clips the effect"
      part "magicui-interactive-hover-button-dot", "The dot that swells to fill the pill on hover"
      part "magicui-interactive-hover-button-label", "The resting label beside the dot"
      part "magicui-interactive-hover-button-reveal", "The overlay label and arrow that slide in on hover"

      # The root: a <button> with its type, or a link when href: is given.
      def root_attributes
        link? ? super("href" => href) : super("type" => type)
      end

      # @api private
      def root_tag = link? ? :a : :button

      # @api private
      def link? = href.present?

      # @api private
      def face_text = content.presence || t("community.magicui_interactive_hover_button.label", default: "Button")

      private :root_tag, :link?, :face_text
    end
  end
end
