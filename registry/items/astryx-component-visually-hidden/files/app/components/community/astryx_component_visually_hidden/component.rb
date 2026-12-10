# frozen_string_literal: true

module Community
  module AstryxComponentVisuallyHidden
    # Content that stays in the accessibility tree and is not seen: an
    # accessible name for an icon-only control, a hidden heading to navigate
    # by, supplementary context after a figure. It renders one element (a
    # span unless as: names another) holding its content, clipped to a 1px
    # box. It has no styling options, and it drops a caller's class: and
    # style: so that nothing can make it visible. id:, role:, aria-* and
    # data-* pass through, so the hidden text can carry an id that a
    # control's aria-describedby points to. It is not a live region.
    #
    # Adapted from Astryx's VisuallyHidden (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/VisuallyHidden/VisuallyHidden.tsx at v0.7.22.
    #
    # @example An icon-only button's name
    #   <%= poetry_button(variant: :ghost, class: "size-9 px-0") do %>
    #     <%= poetry_icon(name: :trash) %>
    #     <%= astryx_component_visually_hidden { "Delete incident" } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_visually_hidden

      requires_content "the text to expose to assistive technology"

      # A tag name: letters, digits and dashes, starting with a letter.
      TAG_NAME = /\A[a-z][a-z0-9-]*\z/i

      AGENT_RULES = [
        "Use it for text a screen reader needs and a sighted person does not: an icon-only control's name, a heading to navigate by, context for a figure.",
        "It takes no class: or style: (they are dropped, so nothing can show it). Pass as: :div for block content, and id: so an aria-describedby can name it.",
        "It is not a live region: to announce a change, put role=\"status\" on a visible region."
      ].freeze

      option :as, :symbol, default: :span, doc: "The element it renders as: span (inline) by default; div, h2, ... for block content."

      part "astryx-component-visually-hidden", "The one element, clipped to a 1px box at the top inline-start corner"

      # Enforces the content and refuses a tag name that is not one.
      # @api private
      def before_render
        ensure_content!
        return if as.to_s.match?(TAG_NAME)

        raise ArgumentError, "astryx_component_visually_hidden as: #{as.inspect} is not a tag name"
      end

      # The element, holding the content.
      # @api private
      def call
        element_tag(as, content, **root_attributes)
      end

      # The root's attributes, with the clip block's classes alone: a
      # caller's class and style are dropped, as the original drops them.
      def root_attributes
        super.reject { |name, _| %w[class style].include?(name.to_s) }.merge("class" => Style::CLASSES)
      end
    end
  end
end
