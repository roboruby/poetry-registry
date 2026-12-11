# frozen_string_literal: true

module Community
  module AstryxComponentOverlay
    # Layers short content over media or another bounded surface, on a scrim
    # that is always shown or revealed by hover or focus. The block is the
    # base content (an image, a card, a video); overlay.with_overlay { ... }
    # is what sits on top, in a flex column with an 8px gap and 12px padding.
    # show_on: :always (the default), :hover and :hover_or_focus reveal the
    # scrim while the pointer is over the container (only where the device
    # hovers) or focus is inside it, and :focus only on focus inside. A hidden
    # reveal is clipped, not removed, so Tab still reaches its controls and
    # focus shows it. position: :top and :bottom make the scrim a strip that
    # slides in from its edge; :fill covers the container. align: places the
    # content at :start, :center or :end. scrim: :dark (the default) and
    # :light draw the tint and give the content the dark or light scheme of
    # astryx_component_theme(mode:), so text and controls read on it;
    # scrim: false draws neither. open: true or false forces the scrim shown
    # or hidden (hidden, it is inert). Where the device cannot hover, a tap
    # on the container outside its controls toggles a hover scrim. The
    # container takes the radius of its first child, and clips the scrim to it.
    #
    # Adapted from Astryx's Overlay (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx, packages/core/src/Overlay/ at
    # v0.7.22 (Overlay.tsx, OverlayScrim.tsx, useOverlay.tsx,
    # overlay.markers.stylex.ts). The original's content prop is the
    # overlay slot; its useOverlay hook is not part of this item.
    #
    # @example An image with a button revealed on hover or focus
    #   <%= astryx_component_overlay(show_on: :hover, align: :center, class: "w-96") do |overlay| %>
    #     <% overlay.with_overlay { poetry_button(variant: :secondary, size: :sm) { "Quick view" } } %>
    #     <%= tag.img(src: "photo.jpg", alt: "A photo", class: "aspect-video w-full rounded-xl object-cover") %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_overlay

      SHOW_ON = %i[always hover hover_or_focus focus].freeze
      SCRIMS = [ :dark, :light, false ].freeze
      POSITIONS = %i[fill top bottom].freeze
      ALIGNS = %i[start center end].freeze

      AGENT_RULES = [
        "Fill overlay.with_overlay with short actions or labels that belong to the media; never put the only copy of " \
        "information a person needs (a title, a price) in a hover or focus scrim, since a touch device shows it only after a tap.",
        "Give the container its width with a class (w-96, max-w-full); the scrim fills it and the container takes the " \
        "radius of its first child.",
        "Name an action in the scrim for what it does (\"Quick view\"): Tab reaches it while the scrim is hidden."
      ].freeze

      renders_one :overlay, doc: "What sits on the scrim, in a column with an 8px gap."

      use_stimulus do
        on :root do
          controller :"community--astryx-component-overlay" do
            register
            action :toggle, on: :click
            action :morphed, on: :"turbo:morph-element"
          end
        end
      end

      option :show_on, :symbol, default: :always,
                                doc: "always, hover, hover_or_focus (an alias of hover) or focus: what reveals the scrim."
      option :open, ActiveModel::Type::Value.new, default: nil,
                                                  doc: "true shows the scrim and false hides it (inert), over show_on; nil leaves it to show_on."
      option :scrim, ActiveModel::Type::Value.new, default: :dark,
                                                   doc: "dark or light draws the tint and gives its content the matching scheme; false draws neither."
      option :position, :symbol, default: :fill, doc: "fill covers the container; top and bottom are strips that slide in."
      option :align, :symbol, default: :end, doc: "Where the scrim's content sits: start, center or end."

      validates :show_on, inclusion: { in: SHOW_ON }
      validates :position, inclusion: { in: POSITIONS }
      validates :align, inclusion: { in: ALIGNS }
      validate :scrim_known

      part "astryx-component-overlay", "The container: position: relative, clips the scrim and takes its first child's radius",
           states: {
             "data-reveal" => { condition: "always - how the scrim shows",
                                values: %w[always open closed hover focus] },
             "data-position" => { condition: "always", values: POSITIONS.map(&:to_s) },
             "data-align" => { condition: "always", values: ALIGNS.map(&:to_s) },
             "data-scrim" => { condition: "always", values: %w[dark light none] },
             "data-touch-toggle" => "set when a tap on the container toggles a hover scrim on a device that cannot hover"
           }
      part "astryx-component-overlay-scrim", "The scrim: absolute over the container, a flex column, inert while forced closed"

      # Reads the slot, which the block fills, and refuses a scrim with no content.
      # @api private
      def before_render
        content
        raise ArgumentError, "astryx_component_overlay needs overlay.with_overlay { ... }" unless overlay?
      end

      # The container, its base content and the scrim.
      # @api private
      def call
        element_tag(:div, safe_join([ content, scrim_element ]), **root_attributes)
      end

      # The root's attributes: the reveal state and the options the stylesheet reads.
      def root_attributes
        attrs = { "data-reveal" => reveal, "data-position" => position.to_s, "data-align" => align.to_s,
                  "data-scrim" => scrim ? scrim.to_s : "none" }
        attrs["data-touch-toggle"] = "true" if touch_toggle?
        super(attrs)
      end

      private

      def hover_mode? = %i[hover hover_or_focus].include?(show_on.to_sym)

      def touch_toggle? = hover_mode? && open.nil?

      # How the scrim shows: forced by open:, else by show_on (the two hover
      # spellings are one).
      def reveal
        return open ? "open" : "closed" unless open.nil?

        hover_mode? ? "hover" : show_on.to_s
      end

      def scrim_element
        attrs = {}
        attrs[:inert] = true if open == false
        inner = scrim ? render(Community::AstryxComponentTheme::Component.new(mode: scrim.to_sym)) { overlay.to_s } : overlay
        element_tag(:div, inner, **element_attributes(:scrim, attrs))
      end

      def scrim_known
        errors.add(:scrim, "must be :dark, :light or false") unless SCRIMS.include?(scrim.respond_to?(:to_sym) ? scrim.to_sym : scrim)
      end
    end
  end
end
