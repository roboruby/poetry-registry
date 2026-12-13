# frozen_string_literal: true

module Community
  module LiquidGlassButton
    # A button made of liquid glass: Poetry's button is the glass's host.
    # Clear glass bends the page behind it; tinted glass is painted in the
    # button's own CSS background, so a bg-* class colours it. It swells
    # under the pointer and grows when pressed, and a pointer that holds it
    # and drags away pulls it after itself, stretched like gel (pull: false
    # keeps it in its place). The server renders the finished button, a
    # translucent pill for clear glass; the glass, drawn by the core's
    # controller, takes over once its first frame is drawn, and without
    # WebGL2 the CSS look stays. A label or an icon the page changes later
    # (a morph that turns Save into Saved) comes in out of a blur, letter
    # by letter for plain text.
    #
    # Adapted from Liquid Glass's GlassButton (MIT, Copyright (c) 2026
    # Bilal Abdullah Gürşen), https://github.com/bilalgursen/liquid-glass.
    # The glass is liquid-glass-liquid-glass, composed through its seam.
    #
    # @example Clear glass with an icon after the label
    #   <%= liquid_glass_button(icon: :"arrow-right") { "Get started" } %>
    # @example Tinted glass in the theme's primary colour
    #   <%= liquid_glass_button(material: :tinted, class: "bg-primary text-primary-foreground") { "Save" } %>
    # @example A large link, and an icon-only button
    #   <%= liquid_glass_button(size: :lg, href: "/docs") { "Read the docs" } %>
    #   <%= liquid_glass_button(icon: :plus, label: "Add", class: "w-12 px-0") %>
    class Component < Poetry::Core::Component
      helper :liquid_glass_button

      GLASS = Community::LiquidGlassLiquidGlass::Component
      MATERIALS = %i[clear tinted].freeze
      SIZES = %i[sm md lg xl].freeze
      SIDES = %i[start end].freeze
      TEMPOS = %i[default quick].freeze
      TYPES = %i[button submit reset].freeze

      AGENT_RULES = [
        "The visible text is the content block: liquid_glass_button { \"Save\" }; an icon alone needs label:.",
        "Tinted glass takes its colour from the button's own background: material: :tinted with a bg-* and a text-* class.",
        "Navigation passes href: (a real link); a pending action passes loading: true, set by the server.",
        "Its corners are a pill unless class: carries a rounded-* class; its focus ring is an outline."
      ].freeze

      use_stimulus do
        on :root do
          controller(:"community--liquid-glass-button") { register }
        end
        on :text do
          controller(:"community--liquid-glass-button") { target :swap }
        end
        on :icon do
          controller(:"community--liquid-glass-button") { target :swap }
        end
      end

      style :material, default: :clear, required: true, variants: MATERIALS,
                       doc: ":clear bends the page behind it; :tinted is painted in the button's own bg-* class."
      style :size, default: :md, required: true, variants: SIZES,
                   doc: ":sm (32px), :md (40px), :lg (48px) or :xl (64px) tall, with the type and icons to match."

      option :icon, :symbol, doc: "A Lucide icon's name, drawn beside the label (alone, it needs label:)."
      option :icon_position, :symbol, default: :end, doc: ":start or :end: which side of the label the icon takes."
      option :tint, :float, doc: "Clear glass: how much tint covers what it shows, 0 (none) to 1 (solid); 0.6 when unset."
      option :pull, :boolean, default: true,
                              doc: "Held and dragged, it follows the pointer a little way, stretches and swings back."
      option :tempo, :symbol, doc: ":quick changes a label or an icon in 250 ms instead of about 400 (:default)."
      option :type, :symbol, default: :button, doc: "The native button type; ignored when the button is a link."
      option :href, :string, doc: "The link target; renders an <a> in place of the <button>."
      option :disabled, :boolean, default: false, doc: "Disables the button: faded, and the glass keeps still."
      option :loading, :boolean, default: false, doc: "Pending, set by the server: disabled, busy and a spinner."
      option :label, :string, doc: "The accessible name, for a button whose content is not text."

      validates :icon_position, inclusion: { in: SIDES }
      validates :tempo, inclusion: { in: TEMPOS }, allow_nil: true
      validates :type, inclusion: { in: TYPES }
      validates :tint, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }, allow_nil: true

      part "liquid-glass-button", "The button (or link): Poetry's, as the glass's host",
           states: {
             "data-material" => { condition: "always - material:", values: MATERIALS.map(&:to_s) },
             "data-liquid-glass-ready" => { condition: "once the glass's first frame is drawn" },
             "data-liquid-glass-tone" => { condition: "clear glass, once measured: the colour it ends up",
                                           values: %w[light dark] }
           }
      part "liquid-glass-button-text", "The label: the content block, which changes letter by letter"
      part "liquid-glass-button-icon", "The icon beside the label, at its start or its end"

      # Something has to show: the label, or an icon named by label:.
      # @api private
      def before_render
        return if content?
        raise ArgumentError, "liquid_glass_button renders nothing visible: pass a block (the label) or icon:" if icon.blank?
        raise ArgumentError, "an icon-only liquid_glass_button needs label: (its accessible name)" if label.blank?
      end

      # The root: the material the clear look keys on and the tempo of a
      # change. Every keyword the caller passed rides along.
      def root_attributes
        super({ "data-material" => material.to_s, "data-liquid-glass-tempo" => tempo&.to_s }.compact)
      end

      private

      # Poetry's button rendered as this item's root, as the glass's host:
      # the core's controller and values (joined with this item's and the
      # caller's), this item's slot, classes and the caller's attributes,
      # and this item's name through the identity: seam. The ghost variant
      # brings the least of Poetry's own look: the glass, the fallback and
      # the sizes are this item's.
      def button_options
        glass = { data: GLASS.host_data(**{ material: material, tint: tint, pull: pull }.compact) }
        Poetry::Core::HTML::Attributes.merged(glass, root_attributes.except("data-component")).symbolize_keys.merge(
          identity: self.class.component_title, variant: :ghost, size: :default,
          type: type, href: href.presence, disabled: disabled, loading: loading, label: label.presence
        )
      end

      # The canvas the glass is drawn in; the core's controller makes it the button's first child.
      def canvas_tag = element_tag(:canvas, "", **GLASS.canvas_attributes)

      # The icon on this side of the label, when there is one.
      def icon_tag(side)
        return if icon.blank? || icon_position.to_sym != side

        element_tag(:span, helpers.poetry_icon(name: icon.to_sym),
                    **element_attributes(:icon, { "aria-hidden" => "true", "data-position" => side.to_s }))
      end
    end
  end
end
