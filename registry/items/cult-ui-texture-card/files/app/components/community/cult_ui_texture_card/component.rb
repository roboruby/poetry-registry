# frozen_string_literal: true

module Community
  module CultUiTextureCard
    # A card drawn as a material: five nested one pixel borders, each a
    # pixel tighter in its corner and alternating light and dark, round a
    # soft top-to-bottom gradient, with neutral grey text. styled: true is
    # the 24 px card with its own pale gradient behind the borders (dark
    # grey in the dark scheme); without it the corners follow the theme's
    # --radius and the gradient runs from the card colour to the secondary
    # colour inside the borders.
    #
    # The block yields the card and its parts, each rendered where it is
    # written: header (a block 24 px clear of the card's top edge when it
    # comes first, or its bottom edge when it comes last), title (an h3),
    # description, body (the padded content), footer (a padded row with its
    # items spread apart) and separator (a two pixel embossed line, light
    # over dark).
    #
    # Adapted from cult-ui's texture-card (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The
    # original's TextureCardStyled is styled: true, and its
    # TextureCardContent is body here, as content is the block.
    #
    # @example A titled card on the theme's corners
    #   <%= cult_ui_texture_card(class: "max-w-sm") do |card| %>
    #     <%= card.header(class: "px-6") do %>
    #       <%= card.title { "Storage" } %>
    #       <%= card.description { "Your plan includes 50 GB." } %>
    #     <% end %>
    #     <%= card.separator %>
    #     <%= card.body { "12 GB used" } %>
    #   <% end %>
    # @example The styled card with a footer
    #   <%= cult_ui_texture_card(styled: true) do |card| %>
    #     <%= card.header(class: "flex flex-col items-center gap-1 p-4") do %>
    #       <%= card.title(tag: :h2) { "Create your account" } %>
    #       <p class="text-center">Welcome! Please fill in the details to get started.</p>
    #     <% end %>
    #     <%= card.separator %>
    #     <%= card.footer do %>
    #       <%= poetry_button(class: "w-full") { "Continue" } %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_texture_card

      # The heading elements title can render.
      TITLE_TAGS = %i[h1 h2 h3 h4 h5 h6].freeze

      AGENT_RULES = [
        "The block yields the card: write its parts in order with card.header, card.title, card.description, " \
        "card.body, card.footer and card.separator; each renders where it is written.",
        "styled: true is the 24px card with its own gradient behind the borders; without it the corners follow " \
        "the theme's --radius.",
        "Every part takes class: (merged after its own) and any other attribute; card.title takes tag: (h3 by " \
        "default) to fit the page outline."
      ].freeze

      option :styled, :boolean, default: false,
                                doc: "The 24px card with its own pale gradient behind the borders (dark grey in " \
                                     "the dark scheme); false follows the theme's --radius and puts a card to " \
                                     "secondary gradient inside the borders."

      part "cult-ui-texture-card", "The outer border, and the gradient behind it when styled",
           states: { "data-styled" => { condition: "styled: true", values: [ "" ] } }
      part "cult-ui-texture-card-edge-1", "The second border, a pixel tighter in its corner"
      part "cult-ui-texture-card-edge-2", "The third border"
      part "cult-ui-texture-card-edge-3", "The fourth border"
      part "cult-ui-texture-card-inner", "The innermost border holding the block, in the card's grey text"
      part "cult-ui-texture-card-header", "card.header: a block 24px clear of the card's top or bottom edge"
      part "cult-ui-texture-card-title", "card.title: the heading (h3 unless tag: says otherwise)"
      part "cult-ui-texture-card-description", "card.description: a small line under the title"
      part "cult-ui-texture-card-body", "card.body: the padded content"
      part "cult-ui-texture-card-footer", "card.footer: a padded row with its items spread apart"
      part "cult-ui-texture-card-separator", "card.separator: a two pixel line, light over dark"

      # The root: data-styled for the styled card, which the stylesheet's
      # corner and gradient key on.
      def root_attributes
        styled ? super("data-styled" => "") : super()
      end

      # A block 24 px clear of the card's top edge when it comes first, or
      # its bottom edge when it comes last.
      #
      # @param text [String, nil] the words, or a block
      # @param attributes [Hash] the div's own attributes; class: merges after its own
      # @return [ActiveSupport::SafeBuffer] the header
      def header(text = nil, **attributes, &block) = part_tag(:div, :header, text, attributes, &block)

      # The card's heading.
      #
      # @param text [String, nil] the words, or a block
      # @param tag [Symbol] the heading element, :h1 to :h6
      # @param attributes [Hash] the heading's own attributes
      # @return [ActiveSupport::SafeBuffer] the title
      def title(text = nil, tag: :h3, **attributes, &block)
        raise ArgumentError, "tag: takes :h1 to :h6, not #{tag.inspect}" unless TITLE_TAGS.include?(tag.to_sym)

        part_tag(tag.to_sym, :title, text, attributes, &block)
      end

      # A small line under the title.
      #
      # @return [ActiveSupport::SafeBuffer] the description
      def description(text = nil, **attributes, &block) = part_tag(:p, :description, text, attributes, &block)

      # The padded content.
      #
      # @return [ActiveSupport::SafeBuffer] the body
      def body(text = nil, **attributes, &block) = part_tag(:div, :body, text, attributes, &block)

      # A padded row with its items spread apart.
      #
      # @return [ActiveSupport::SafeBuffer] the footer
      def footer(text = nil, **attributes, &block) = part_tag(:div, :footer, text, attributes, &block)

      # A two pixel line across the card, light over dark.
      #
      # @param attributes [Hash] the line's own attributes
      # @return [ActiveSupport::SafeBuffer] the separator
      def separator(**attributes) = element_tag(:div, "", **part_attributes(:separator, attributes))

      private

      # The block's markup, or the words, in the part's element.
      def part_tag(name, part, text, attributes, &block)
        inner = block ? helpers.capture(&block) : text.to_s
        element_tag(name, inner, **part_attributes(part, attributes))
      end

      # A part's attributes: its slot and classes, the caller's classes
      # merged after its own, then the caller's other attributes.
      def part_attributes(part, attributes)
        attributes = attributes.transform_keys(&:to_s)
        given = attributes.delete("class")
        element_attributes(part, { "class" => classnames(css(part), given) }.merge(attributes))
      end
    end
  end
end
