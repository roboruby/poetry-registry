# frozen_string_literal: true

module Community
  module AstryxComponentNavIcon
    # A circular mark for a navigation heading: a 32px span in the accent
    # fill and its on-accent colour, centring one icon, as round in every
    # theme as the original's. icon: names a Lucide icon drawn at 16px and
    # stroke 1.5; a block gives any markup in the icon's place.
    #
    # Adapted from Astryx's NavIcon (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx, packages/core/src/NavIcon/NavIcon.tsx
    # at v0.7.22. It adds no role or name: the icon decides what a screen
    # reader announces, and the mark is not a control.
    #
    # @example A logo mark
    #   <%= astryx_component_nav_icon(icon: :box) %>
    # @example Markup in the icon's place
    #   <%= astryx_component_nav_icon { tag.strong("M") } %>
    class Component < Poetry::Core::Component
      helper :astryx_component_nav_icon

      AGENT_RULES = [
        "icon: takes a Lucide name (:search); a block takes markup instead. Give one or the other.",
        "The mark is display only: for a link or a button, wrap it in one."
      ].freeze

      option :icon, ActiveModel::Type::Value.new, default: nil,
                                                  doc: "A Lucide icon name drawn at 16px, stroke 1.5; a block replaces it."

      part "astryx-component-nav-icon", "The 32px accent circle holding the icon"

      # Enforces an icon or a block.
      # @api private
      def before_render
        raise ArgumentError, "astryx_component_nav_icon needs icon: or a block" if icon.blank? && content.blank?
      end

      # The circle with its icon or markup.
      # @api private
      def call
        inner = content.presence || render(Poetry::Ui::Icon::Component.new(name: icon.to_sym, class: css(:glyph)))
        element_tag(:span, inner, **root_attributes)
      end
    end
  end
end
