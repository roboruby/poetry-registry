# frozen_string_literal: true

module Community
  module MagicuiRainbowButton
    # A button with a rainbow running through it: a five-colour gradient,
    # twice the button's width, slides along its bottom edge and through a
    # blurred glow beneath it, fading up into a solid face. The default
    # face is the theme's primary colour; outline is the page's background
    # with a hairline border. href: renders the same thing as a link. The
    # motion is a CSS keyframe and holds still under reduced motion.
    #
    # Adapted from Magic UI's rainbow-button (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example A call to action
    #   <%= magicui_rainbow_button { "Get Unlimited Access" } %>
    # @example An outline link
    #   <%= magicui_rainbow_button(variant: :outline, href: "/pricing") { "See pricing" } %>
    class Component < Poetry::Core::Component
      helper :magicui_rainbow_button

      VARIANTS = %i[default outline].freeze
      SIZES = %i[default sm lg icon].freeze
      TYPES = %i[button submit reset].freeze

      AGENT_RULES = [
        "The visible text is the content block; size: :icon needs label: as the accessible name.",
        "Navigation passes href: (a real link); a form submit passes type: :submit. Never inline JavaScript.",
        "The rainbow is fixed; recolour it with the --color-1 to --color-5 custom properties."
      ].freeze

      style :variant, default: :default, required: true, variants: VARIANTS,
                      doc: "default: a primary face; outline: the page's background with a border."
      style :size, default: :default, required: true, variants: SIZES,
                   doc: "default, sm, lg, or icon (a square for one icon; pass label:)."

      option :type, :symbol, default: :button, doc: "The native button type; ignored when the button is a link."
      option :href, :string, doc: "The link target; renders an <a> in place of the <button>."
      option :disabled, :boolean, default: false, doc: "Dims the button and ignores the pointer (aria-disabled, and no href, on a link)."
      option :label, :string, doc: "The accessible name, for an icon-only button."

      validates :type, inclusion: { in: TYPES }

      part "magicui-rainbow-button", "The button (or link): its face, its rainbow edge and, in ::before, the glow beneath it"

      # The root: a <button> with its type, or a link when href: is given;
      # disabled natively on the button, by aria-disabled on the link.
      def root_attributes
        extra = { "aria-label" => label.presence }
        return super(extra.merge("type" => type, "disabled" => (disabled || nil))) unless link?

        super(extra.merge("href" => (href unless disabled), "aria-disabled" => (disabled ? "true" : nil)))
      end

      # @api private
      def root_tag = link? ? :a : :button

      # @api private
      def link? = href.present?

      private :root_tag, :link?
    end
  end
end
