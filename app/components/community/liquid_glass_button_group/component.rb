# frozen_string_literal: true

module Community
  module LiquidGlassButtonGroup
    # Related actions in one body of liquid glass. The buttons share one
    # lens: point at any of them and the whole body swells, press one and
    # it grows. The group is a toolbar: one Tab stop for all of it, the
    # arrow keys (Home and End too) move between its items, a group nested
    # in it is a group of the same toolbar, and a disabled item stays
    # reachable and does nothing when pressed.
    #
    # The glass is the glass button's: tinted white unless the class brings
    # a background of its own (class: "bg-primary text-primary-foreground"),
    # or clear (material: :clear), bending the page behind it. Its items are
    # plain buttons lying in it, with no glass of their own. Nested groups
    # keep some actions in one body and others apart: the outer group draws
    # no glass and only spaces them. An icon item can show its word
    # (reveal:) under the pointer or the keyboard's focus; the body grows
    # with it, and the bodies beside it follow.
    #
    # The block is given the group, which renders its parts where they are
    # written: group.item, group.separator, group.text and group.group (a
    # nested group, given its own block). The server renders the finished
    # group, a white or coloured pill (clear glass translucent); the core's
    # controller draws the glass once its first frame is ready, and without
    # WebGL2 that look stays. Poetry's roving focus moves between the items,
    # and a Stimulus controller shows the words and refuses disabled items.
    # A group that a liquid-glass-menu opens out of (popup: true) draws no
    # glass of its own: the menu's glass grows out of the whole body.
    #
    # Adapted from Liquid Glass's GlassButtonGroup (MIT, Copyright (c) 2026
    # Bilal Abdullah Gürşen), https://github.com/bilalgursen/liquid-glass.
    # The glass is liquid-glass-liquid-glass, composed through its seam, and
    # a label or an icon that changes comes in as liquid-glass-button's does.
    #
    # @example A message's actions, with a separator
    #   <%= liquid_glass_button_group(label: "Message") do |group| %>
    #     <%= group.item { "Archive" } %>
    #     <%= group.item { "Report" } %>
    #     <%= group.separator %>
    #     <%= group.item(icon: :ellipsis, label: "More") %>
    #   <% end %>
    # @example Some actions together and some apart, an icon that shows its word
    #   <%= liquid_glass_button_group(label: "Message") do |bar| %>
    #     <%= bar.group(class: "bg-primary text-primary-foreground") do |back| %>
    #       <%= back.item(icon: :"arrow-left", reveal: "Back") %>
    #     <% end %>
    #     <%= bar.group do |actions| %>
    #       <%= actions.item(icon: :archive) { "Archive" } %>
    #       <%= actions.item(icon: :flag) { "Report" } %>
    #     <% end %>
    #   <% end %>
    # @example A split button, text that is not a button, and a stacked group
    #   <%= liquid_glass_button_group(size: :lg, class: "bg-primary text-primary-foreground") do |group| %>
    #     <%= group.text(icon: :"git-branch") { "main" } %>
    #     <%= group.separator %>
    #     <%= group.item(icon: :copy) { "Copy" } %>
    #   <% end %>
    #   <%= liquid_glass_button_group(label: "Map", orientation: :vertical, size: :lg) do |group| %>
    #     <%= group.item(icon: :plus, label: "Zoom in", class: "px-0") %>
    #     <%= group.item(icon: :minus, label: "Zoom out", class: "px-0", disabled: true) %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :liquid_glass_button_group

      IDENTIFIER = "community--liquid-glass-button-group"
      # The glass button's controller: a label or an icon that changes comes in out of a blur.
      SWAP = "community--liquid-glass-button"
      GLASS = Community::LiquidGlassLiquidGlass::Component
      ORIENTATIONS = %i[horizontal vertical].freeze
      SIZES = %i[sm md lg].freeze
      MATERIALS = %i[tinted clear].freeze
      TEMPOS = %i[default quick].freeze
      SIDES = %i[start end].freeze
      TYPES = %i[button submit reset].freeze
      # The glass sizes its shadow by its height: a stack is several items tall, so its shadow is
      # brought back to about one item's.
      STACKED = { shadow_offset: 0.35, shadow_softness: 0.35 }.freeze

      AGENT_RULES = [
        "The block is given the group: <%= group.item { \"Archive\" } %>, group.separator, group.text { ... } " \
        "and group.group { |inner| ... } render where they are written; nest with group.group, never a second helper.",
        "Name the outermost group (label: \"Message\"): it is the toolbar, one Tab stop with the arrow keys between items.",
        "Tinted glass is white unless class: brings a bg-* and a text-* class; material: :clear bends the page behind it.",
        "An icon item needs label: (its accessible name) or reveal: \"Back\" (a word shown under the pointer or focus).",
        "Never put a liquid_glass_button inside: the items lie in the group's glass and have none of their own."
      ].freeze

      requires_content "its items: group.item, group.separator, group.text and nested group.group"

      use_stimulus do
        on :root do
          behavior :roving_focus, orientation: :option, loop: :option, if: :toolbar?
          controller(IDENTIFIER.to_sym, if: :toolbar?) { register }
        end
        on :reveal_item do
          controller IDENTIFIER.to_sym do
            target :reveal
            action :enter, on: :pointerenter
            action :leave, on: :pointerleave
            action :focus, on: :focus
            action :blur, on: :blur
          end
        end
        on :word do
          controller(IDENTIFIER.to_sym) { target :word }
        end
        on :swap_item do
          controller(SWAP.to_sym) { register }
        end
        on :swap do
          controller(SWAP.to_sym) { target :swap }
        end
      end

      style :orientation, default: :horizontal, required: true, variants: ORIENTATIONS,
                          doc: "Side by side, or stacked (the arrow keys follow; set on the outermost group)."
      style :size, default: :md, required: true, variants: SIZES,
                   doc: ":sm, :md or :lg: items 28, 32 or 40 px tall, a horizontal group 32, 40 or 48 px."
      style :material, default: :tinted, required: true, variants: MATERIALS,
                       doc: ":tinted is white, or the colour of the class's own bg-*; :clear bends the page behind it."

      option :label, :string, doc: "The group's accessible name; the outermost group (the toolbar) should have one."
      option :tint, :float, doc: "Clear glass: how much tint covers what it shows, 0 (none) to 1 (solid); 0.6 when unset."
      option :disabled, :boolean, default: false,
                                  doc: "Stops every item from acting; they stay reachable with the arrow keys."
      option :loop, :boolean, default: true, doc: "Whether the arrow keys wrap from the last item to the first."
      option :tempo, :symbol, doc: ":quick changes a label or an icon in 250 ms instead of about 400 (:default)."
      option :popup, :boolean, default: false,
                               doc: "The group a liquid-glass-menu opens out of: the menu's glass is its glass."

      validates :tempo, inclusion: { in: TEMPOS }, allow_nil: true
      validates :tint, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }, allow_nil: true

      part "liquid-glass-button-group", "A group: the toolbar (outermost) or a group in it; one body of glass, " \
                                        "or a row of bodies when it holds groups",
           states: {
             "data-orientation" => { condition: "always - orientation:", values: ORIENTATIONS.map(&:to_s) },
             "data-size" => { condition: "always - size:", values: SIZES.map(&:to_s) },
             "data-liquid-glass-ready" => { condition: "a body of glass, once its first frame is drawn" },
             "data-liquid-glass-tone" => { condition: "clear glass, once measured", values: %w[light dark] }
           }
      part "liquid-glass-button-group-item", "An item: Poetry's ghost button, with no glass of its own; disabled, " \
                                             "it carries aria-disabled, stays reachable and does not act",
           states: {
             "data-revealed" => { condition: "an item with reveal:, while its word is shown" }
           }
      part "liquid-glass-button-group-icon", "An item's icon, before or after its label"
      part "liquid-glass-button-group-label", "An item's label, the content block"
      part "liquid-glass-button-group-reveal", "An item's icon and its word, for reveal:"
      part "liquid-glass-button-group-word", "The word of reveal:, as wide as it is open"
      part "liquid-glass-button-group-word-text", "The word itself"
      part "liquid-glass-button-group-separator", "Poetry's separator between items, turned across the group"
      part "liquid-glass-button-group-text", "Text that is not a button: a unit, a branch, a count"

      # Enforces the block of items.
      # @api private
      def before_render
        ensure_content!
      end

      # Renders the parts the block writes, then the group around them: a body of glass, or a row
      # of bodies when the block nested groups in it.
      # @api private
      def call
        body = content
        element_tag(:div, safe_join([ (canvas_tag if glass?), body ].compact), **root_attributes)
      end

      # The group's root: the toolbar or a group of it, its orientation and size, its name and
      # tempo, and for a body the glass's host: the core's controller and values, or for a
      # popup's anchor only the host marker (the menu's glass draws it).
      def root_attributes
        own = { "role" => toolbar? ? "toolbar" : "group", "aria-orientation" => (orientation.to_s if toolbar?),
                "data-orientation" => orientation.to_s, "data-size" => size.to_s, "aria-label" => label.presence,
                "data-liquid-glass-tempo" => tempo&.to_s }
        if body? && popup
          own["data-liquid-glass-host"] = ""
          own["data-liquid-glass-fill"] = "" if material.to_sym == :tinted
        end
        attributes = super(own.compact)
        return attributes unless glass?

        Poetry::Core::HTML::Attributes.merged({ data: GLASS.host_data(**glass_options) }, attributes)
      end

      # The root's classes: a body's (the dictionary's, white for tinted glass with no background
      # of the caller's), or a row's. The caller's classes come after these and win.
      # @api private
      def css(element = nil, **options)
        return super if element
        return Style::ROW[orientation.to_sym] unless body?

        classnames(super, (Style::WHITE if white?))
      end

      # An item: Poetry's ghost button, lying in the group's glass. The block is its label;
      # icon: puts a Lucide icon at its start (icon_position: :end, after it); label: names an
      # icon alone; reveal: "Back" makes an icon that shows its word under the pointer or the
      # keyboard's focus (and names it). disabled: keeps it reachable and stops it acting.
      # href: makes it a link; every other keyword (id:, data:, aria:, a menu's wiring) rides
      # along.
      def item(icon: nil, icon_position: :start, reveal: nil, label: nil, disabled: false, href: nil, type: :button,
               **attributes, &block)
        face = block ? helpers.capture(&block) : nil
        check_item!(face, icon, reveal, label, attributes)
        options = item_options(reveal: reveal, label: label, disabled: disabled || disabled?, href: href, type: type,
                               attributes: attributes)
        inner = reveal.present? ? reveal_face(reveal, icon, face) : swap_face(face, icon, icon_position.to_sym)
        helpers.render(Poetry::Ui::Button::Component.new(**options)) { inner }
      end

      # A hairline between two items: Poetry's separator, turned across the group.
      def separator(**attributes)
        own = { "data-slot" => "#{root_slot}-separator",
                "class" => css(:separator, class: classnames(Style::RULES[size.to_sym], attributes.delete(:class))) }
        options = Poetry::Core::HTML::Attributes.merged(own, attributes).symbolize_keys
        helpers.render(Poetry::Ui::Separator::Component.new(orientation: vertical? ? :horizontal : :vertical,
                                                           decorative: false, **options))
      end

      # Text that is not a button (a unit, a branch's name, a count), with an optional icon before it.
      def text(icon: nil, **attributes, &block)
        words = block ? helpers.capture(&block) : nil
        classes = css(:text, class: classnames(Style::ITEM_SIZES[size.to_sym], attributes.delete(:class)))
        own = element_attributes(:text, { "class" => classes })
        element_tag(:span, safe_join([ icon_tag(icon), words ].compact),
                    **Poetry::Core::HTML::Attributes.merged(own, attributes).symbolize_keys)
      end

      # A group nested in this one: a body of glass of its own (or a row of them), a group of the
      # same toolbar. It takes the same options as the helper and its own block.
      def group(**options, &block)
        @groups = true
        helpers.render(self.class.new(**options).nest_in(self), &block)
      end

      # Makes this group a group of the parent's toolbar.
      # @api private
      def nest_in(parent)
        @parent = parent
        self
      end

      # Whether this group or one around it is disabled.
      # @api private
      def disabled?
        disabled == true || @parent&.disabled? == true
      end

      private

      # The outermost group is the toolbar; a group nested in it is one of its groups.
      def toolbar? = @parent.nil?

      # A body of glass, unless the block nested groups in it.
      def body? = !@groups

      # A body that draws its own glass (a popup's anchor is drawn by the popup).
      def glass? = body? && !popup

      def vertical? = orientation.to_sym == :vertical

      # Tinted glass is white unless the caller's class brings a background of its own.
      def white?
        material.to_sym == :tinted && !@html_attributes[:class].to_s.match?(/(^|\s)!?bg-/)
      end

      # The glass's options: the button's glass, its shadow brought back to one item's when stacked.
      def glass_options
        { material: material, tint: tint, optics: (STACKED if vertical?) }.compact
      end

      def canvas_tag = element_tag(:canvas, "", **GLASS.canvas_attributes)

      # Something has to show, and an item that is only an icon needs a name.
      def check_item!(face, icon, reveal, label, attributes)
        if face.blank? && icon.blank?
          raise ArgumentError, "a liquid_glass_button_group item renders nothing visible: pass a block or icon:"
        end
        return if face.present? || reveal.present? || label.present? || attributes.key?(:"aria-label") ||
                  attributes.dig(:aria, :label).present?

        raise ArgumentError, "an icon-only liquid_glass_button_group item needs label: or reveal: (its accessible name)"
      end

      # Poetry's button's options: ghost, in the item's classes, a collection item of the toolbar;
      # a disabled button says so with aria-disabled and stays focusable (a disabled link keeps
      # Poetry's: no href). The caller's keywords (a menu's wiring) come last and win, and a
      # composed trigger keeps the slot its menu gave it.
      def item_options(reveal:, label:, disabled:, href:, type:, attributes:)
        opening = (classnames(css(:reveal_item), Style::REVEAL_SIZES[size.to_sym]) if reveal.present?)
        classes = css(:item, class: classnames(Style::ITEM_SIZES[size.to_sym], opening, attributes.delete(:class)))
        slot = attributes.dig(:data, :slot) || attributes[:"data-slot"] || "#{root_slot}-item"
        own = { "data-slot" => slot, "data-poetry-collection-item" => "", "class" => classes }
        own["aria-disabled"] = "true" if disabled && href.blank?
        wiring = stimulus_attributes_for(reveal.present? ? :reveal_item : :swap_item)
        merged = Poetry::Core::HTML::Attributes.merged(own, wiring, attributes).symbolize_keys
        merged.merge(variant: :ghost, size: :default, type: type, href: href.presence,
                     disabled: (disabled if href.present?), label: (reveal.presence || label.presence))
      end

      # A plain item's face: its icon and its label, each changing as the glass button's do.
      def swap_face(face, icon, side)
        label = (element_tag(:span, face, **element_attributes(:label, stimulus_attributes_for(:swap))) if face.present?)
        mark = icon_tag(icon, swap: true)
        safe_join((side == :end ? [ label, mark ] : [ mark, label ]).compact)
      end

      # An icon that shows its word: the icon stays, and the word comes in beside it as the item
      # opens (the item's stylesheet and controller). The word is the item's name, read once.
      def reveal_face(word, icon, face)
        mark = icon.present? ? icon_tag(icon) : face
        text = element_tag(:span, word, **element_attributes(:word_text))
        shown = element_tag(:span, text, **element_attributes(:word, { "aria-hidden" => "true" }))
        element_tag(:span, safe_join([ mark, shown ]), **element_attributes(:reveal))
      end

      # A Lucide icon in a span of its own; swap: marks it as one that changes like the glass button's.
      def icon_tag(icon, swap: false)
        return if icon.blank?

        wiring = swap ? stimulus_attributes_for(:swap) : {}
        element_tag(:span, helpers.poetry_icon(name: icon.to_sym),
                    **element_attributes(:icon, { "aria-hidden" => "true" }.merge(wiring)))
      end
    end
  end
end
