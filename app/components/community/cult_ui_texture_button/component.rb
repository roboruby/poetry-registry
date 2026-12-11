# frozen_string_literal: true

module Community
  module CultUiTextureButton
    # A button made of two layers: an outer rim, a thin border over a
    # gradient or a pale wash one pixel wide, and an inner face with its own
    # top-to-bottom gradient holding the content. Six variants: primary (a
    # black face, near-white in the dark scheme), accent (indigo),
    # destructive (red), secondary and minimal (pale faces with muted text)
    # and icon (a round pale button for a glyph). Hovering and pressing
    # shift the face's gradient over 300 ms; minimal and icon also light
    # the rim. In the dark scheme the border is two pixels and black, except
    # the icon variant's. It is Poetry's button, so href: makes it a link.
    # The colours are the item's own custom properties; the face's
    # transition stops under reduced motion.
    #
    # Adapted from cult-ui's texture-button (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example The variants, at three sizes
    #   <%= cult_ui_texture_button(size: :sm) { "Primary" } %>
    #   <%= cult_ui_texture_button(variant: :accent) { "Accent" } %>
    #   <%= cult_ui_texture_button(variant: :destructive, size: :lg) { "Destructive" } %>
    #   <%= cult_ui_texture_button(variant: :minimal) { "Minimal" } %>
    # @example A round icon button, named for its action
    #   <%= cult_ui_texture_button(variant: :icon, size: :icon, label: "Close") do %>
    #     <%= poetry_icon(name: :x, class: "h-6 w-6 p-1") %>
    #   <% end %>
    # @example Words and a glyph, submitting a form; class: lands on the outer button
    #   <%= cult_ui_texture_button(variant: :accent, type: :submit, class: "mt-4") do %>
    #     Continue <%= poetry_icon(name: :"arrow-right", class: "size-4") %>
    #   <% end %>
    # @example A link with a glyph before its words
    #   <%= cult_ui_texture_button(variant: :icon, href: "/contact") do %>
    #     <%= poetry_icon(name: :mail, class: "size-5") %><span class="pl-2">Email</span>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_texture_button

      VARIANTS = %i[primary accent destructive secondary minimal icon].freeze
      SIZES = %i[default sm lg icon].freeze
      TYPES = %i[button submit reset].freeze
      # The variants whose face puts a gap between a glyph and its text.
      GAPPED_VARIANTS = %i[primary accent destructive].freeze

      AGENT_RULES = [
        "The visible content is the block: text, or a glyph and text, laid out in a centred row on the face.",
        "size: :icon is icon-only and needs label: (the accessible name).",
        "Navigation passes href: (a real link); a form's submit passes type: :submit. Never inline JavaScript."
      ].freeze

      style :variant, default: :primary, required: true, variants: VARIANTS,
                      doc: ":primary (black, near-white in dark), :accent (indigo), :destructive (red), " \
                           ":secondary, :minimal or :icon (pale, muted text)."
      style :size, default: :default, required: true, variants: SIZES,
                   doc: ":sm (28px tall), :default (40px), :lg (44px, 16px text) or :icon (a 36px circle)."

      option :label, :string, doc: "The accessible name; required with size: :icon, where the content is a glyph."
      option :disabled, :boolean, default: false, doc: "Disables the button."
      option :type, :symbol, default: :button, doc: "The native button type; ignored when the button is a link."
      option :href, :string, doc: "The link target; renders an <a> in place of the <button>."

      validates :type, inclusion: { in: TYPES }

      part "cult-ui-texture-button", "The button (or link): Poetry's, wearing the border and the rim",
           states: {
             "data-variant" => { condition: "always - variant:", values: VARIANTS.map(&:to_s) },
             "data-size" => { condition: "always - size:", values: SIZES.map(&:to_s) }
           }
      part "cult-ui-texture-button-face", "The inner face: its gradient, the text and the content block"

      # The root: the variant the stylesheet's palette keys on. Every
      # keyword the caller passed rides along.
      def root_attributes
        super("data-variant" => variant.to_s)
      end

      private

      # Poetry's button rendered as this item's root: its slot, its classes
      # and the caller's attributes, and this item's name through the
      # identity: seam. The ghost variant brings the least of Poetry's own
      # look; the item's colours sit in utilities that outrank the ghost's
      # hover. The sizes share Poetry's names, so data-size reads the same.
      def button_options
        root_attributes.except("data-component").symbolize_keys.merge(
          identity: self.class.component_title, variant: :ghost, size: size,
          type: type, href: href.presence, disabled: disabled, label: label.presence
        )
      end

      # The face: the shared classes, the size's padding, corner and type,
      # the gap the three coloured variants put between a glyph and text, and
      # no transition on the icon variant's face.
      def face_attributes
        classes = [ css(:face), css(:"face_#{size}") ]
        classes << css(:face_gap) if GAPPED_VARIANTS.include?(variant.to_sym)
        classes << css(:face_still) if variant.to_sym == :icon
        element_attributes(:face, { "class" => classnames(*classes.compact_blank) })
      end
    end
  end
end
