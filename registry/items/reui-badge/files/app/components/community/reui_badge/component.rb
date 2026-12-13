# frozen_string_literal: true

module Community
  module ReuiBadge
    # A small label for a count, a status or a tag: Poetry's Badge with
    # three axes of its own. variant: is the fill (solid, a light tint or an
    # outline, each in the status colours and an inverted pair), size: runs
    # from 16 to 24 pixels tall, and radius: is a small corner or a full
    # pill. href: renders it as a real link.
    #
    # Adapted from ReUI's badge (MIT, Copyright (c) 2025 Keenthemes Inc),
    # https://github.com/keenthemes/reui. The original's focus, focus-light
    # and focus-outline variants are left out: the colour they name is
    # defined nowhere.
    #
    # @example A status in a light tint
    #   <%= reui_badge(variant: :success_light, size: :sm) { "Success" } %>
    # @example A pill linking to a filter
    #   <%= reui_badge(variant: :outline, radius: :full, href: "/issues?label=bug") { "bug" } %>
    # @example An icon before the text, sized by the badge
    #   <%= reui_badge(variant: :outline) do %>
    #     <%= poetry_icon(name: :check) %>
    #     Verified
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :reui_badge

      # A badge with no text is an invisible sliver.
      requires_content "the visible badge text"

      # The fills: solid, then the light tints, then the outlines.
      VARIANTS = %i[
        default secondary outline info success warning destructive invert
        primary_light warning_light success_light info_light destructive_light invert_light
        primary_outline warning_outline success_outline info_outline destructive_outline invert_outline
      ].freeze

      # The heights: 16, 18, 20, 22 and 24 pixels.
      SIZES = %i[xs sm default lg xl].freeze

      # The corners: the theme's small radius, or a full pill.
      RADII = %i[default full].freeze

      AGENT_RULES = [
        "The text is the content block: reui_badge(variant: :success_light) { \"Paid\" }. An icon before or " \
        "after it is a poetry_icon in the same block, sized 12px by the badge unless it carries a size- class.",
        "Pick the variant by intent: destructive, success, warning and info name a state; the _light tints suit " \
        "a table column of statuses, the _outline set a quiet label on a busy surface.",
        "href: renders the badge as a real link; without it the badge is a label and takes no focus. A button " \
        "inside it (a remove control) is a poetry_button with label:."
      ].freeze

      style :variant, default: :default, required: true, variants: VARIANTS,
                      doc: "The fill. default, secondary, outline, info, success, warning, destructive and invert " \
                           "are solid; the _light set is a tint with a faint border and deep text; the _outline " \
                           "set is the page's background with a border and coloured text."
      style :size, default: :default, required: true, variants: SIZES,
                   doc: "The height: xs 16px, sm 18px, default 20px, lg 22px, xl 24px, with padding and type to match."
      style :radius, default: :default, required: true, variants: RADII,
                     doc: "default is the theme's small corner; full is a pill, round at one character."

      option :href, :string, doc: "Renders the badge as a real link that takes focus and shows the ring."

      part "reui-badge", "The badge itself: a span, or a link with href:",
           states: {
             "data-variant" => { condition: "always - variant:", values: VARIANTS.map(&:to_s) },
             "data-size" => { condition: "always - size:", values: SIZES.map(&:to_s) },
             "data-radius" => { condition: "always - radius:", values: RADII.map(&:to_s) }
           }

      # Enforces the visible-text content block.
      # @api private
      def before_render
        ensure_content!
      end

      # Renders the composed Badge around the content.
      # @api private
      def call
        render(badge) { content }
      end

      # The root's attributes: the three axes over the core default.
      def root_attributes
        super("data-variant" => variant.to_s, "data-size" => size.to_s, "data-radius" => radius.to_s)
      end

      private

      # Poetry's Badge wearing this component's root markup. Its default
      # variant sets only a border colour, a fill and a text colour, each of
      # which every variant here sets again; Badge keeps its own
      # data-component.
      def badge
        Poetry::Ui::Badge::Component.new({ variant: :default, href: }.merge(root_attributes.except("data-component")))
      end
    end
  end
end
