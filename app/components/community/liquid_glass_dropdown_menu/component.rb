# frozen_string_literal: true

module Community
  module LiquidGlassDropdownMenu
    # A menu of actions that is one body of liquid glass with the button
    # that opens it: Poetry's dropdown menu, its trigger a pill of clear
    # glass and its list a pane of frosted glass. The list swells out of
    # the button and holds on by a neck that thins and snaps, the items
    # arriving one after another (over: :center or :edge instead unfolds
    # the button itself into the menu); closing plays the same motion
    # backwards. A key opens and closes it at once.
    #
    # The server renders Poetry's menu, finished: the trigger a translucent
    # pill and the list a frosted pane, the look that stays without WebGL2.
    # A Stimulus controller loads the core's popup (glass_popup.js) and
    # plays its opening and closing on Poetry's own open state. Poetry owns
    # the behaviour: the keyboard, typeahead, focus, placement and ARIA.
    #
    # The block builds the menu: menu.with_trigger { ... } is the button's
    # content, and every row Poetry's dropdown menu takes (with_item, with
    # variant: :destructive, disabled: and href:; with_separator, with_label,
    # with_checkbox_item, with_group) goes into the glass list.
    #
    # Adapted from Liquid Glass's GlassDropdownMenu (MIT, Copyright (c) 2026
    # Bilal Abdullah Gürşen), https://github.com/bilalgursen/liquid-glass.
    # The glass is liquid-glass-liquid-glass's popup.
    #
    # @example A list that stretches out of its button
    #   <%= liquid_glass_dropdown_menu do |menu| %>
    #     <% menu.with_trigger { "Actions" } %>
    #     <% menu.with_item { "Rename" } %>
    #     <% menu.with_separator %>
    #     <% menu.with_item(variant: :destructive) { "Delete" } %>
    #   <% end %>
    # @example The button unfolds into the menu, which settles around it
    #   <%= liquid_glass_dropdown_menu(over: :center, tempo: :quick) do |menu| %>
    #     <% menu.with_trigger(class: "h-12 px-6 text-[15px]") do %>Options<%= poetry_icon(name: :"chevron-down", class: "opacity-60") %><% end %>
    #     <% menu.with_item do %><%= poetry_icon(name: :pencil) %>Rename<% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :liquid_glass_dropdown_menu

      IDENTIFIER = "community--liquid-glass-dropdown-menu"
      OVERS = %i[center edge].freeze
      FROMS = %i[top bottom].freeze
      TEMPOS = %i[default quick].freeze
      SIDES = %i[top right bottom left].freeze
      ALIGNS = %i[start center end].freeze
      # The rows the block may add to the list: Poetry's dropdown menu's own.
      ROWS = %i[with_item with_checkbox_item with_radio_group with_label with_separator with_group with_sub].freeze

      AGENT_RULES = [
        "Build it in the block: menu.with_trigger { \"Actions\" } is the button, then menu.with_item, menu.with_separator.",
        "Items are actions; a destructive one takes variant: :destructive. Choosing a value is a select, not this.",
        "An icon-only trigger needs with_trigger(label: \"More\"), its accessible name.",
        "The trigger is clear glass: put something behind it to bend (a pattern, an image), as the demo does."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER.to_sym do
            register
            value :over, from: :over_name, if: :over
            value :from, from: :from_name
            value :tempo, from: :tempo_name, if: :tempo
          end
        end
        on :trigger do
          controller(IDENTIFIER.to_sym) { target :trigger }
        end
        on :label do
          controller(IDENTIFIER.to_sym) { target :label }
        end
      end

      option :over, :symbol, doc: ":center or :edge: the button itself unfolds into the menu (left out, the list swells out of it on a neck)."
      option :from, :symbol, default: :top, doc: "With over: the way the menu comes into place: :top (from above) or :bottom."
      option :tempo, :symbol, doc: ":quick opens it in 250 ms and closes it in 200; :default, or the page's tempo when unset."
      option :side, :symbol, default: :bottom, doc: "The side of the button the list opens on (it flips when there is no room)."
      option :align, :symbol, default: :center, doc: "The list's alignment against the button: :start, :center or :end."
      option :side_offset, :integer, doc: "The gap in px between the button and the list (12, or 0 with over:)."
      option :modal, :boolean, default: true, doc: "While open, a press outside closes it and the page does not scroll."
      option :disabled, :boolean, default: false, doc: "Disables the button."
      option :content_class, :string, doc: "Classes merged onto the list's pane (min-w-56 widens it)."

      validates :over, inclusion: { in: OVERS }, allow_nil: true
      validates :from, inclusion: { in: FROMS }
      validates :tempo, inclusion: { in: TEMPOS }, allow_nil: true
      validates :side, inclusion: { in: SIDES }
      validates :align, inclusion: { in: ALIGNS }

      part "liquid-glass-dropdown-menu", "Poetry's dropdown menu root, which lays out as its contents"
      part "liquid-glass-dropdown-menu-label", "The trigger's content, which sways with the glass and is spelled letter by letter with over:"
      part "liquid-glass-dropdown-menu-list", "Poetry's menu group that holds the rows: the list the glass fades in and carries"

      # What the block builds, kept until the menu renders: the trigger's
      # content and options, and the rows in the order they were added.
      class Rows
        attr_reader :trigger, :rows

        def initialize
          @trigger = nil
          @rows = []
        end

        # The button's content (the block) and its options: class:, label:.
        def with_trigger(**options, &block)
          @trigger = [ options, block ]
          nil
        end

        ROWS.each do |name|
          define_method(name) do |**options, &block|
            @rows << [ name, options, block ]
            nil
          end
        end
      end

      # Keeps the block, which builds the menu, for #call.
      # @api private
      def render_in(view_context, **, &block)
        @menu_block = block
        super
      end

      # Poetry's dropdown menu: the glass trigger, and the rows inside the glass list.
      # @api private
      def call
        built = Rows.new
        capture(built, &@menu_block) if @menu_block
        raise ArgumentError, "liquid_glass_dropdown_menu needs menu.with_trigger { ... } in its block" unless built.trigger
        raise ArgumentError, "liquid_glass_dropdown_menu needs at least one row: menu.with_item { ... }" if built.rows.empty?

        render(Poetry::Ui::DropdownMenu::Component.new(**menu_options)) do |menu|
          menu.with_trigger(**trigger_options(built.trigger.first)) { trigger_label(built.trigger.last) }
          menu.with_group(**list_options) do |list|
            built.rows.each { |name, options, block| list.public_send(name, **dressed(name, options), &block) }
            nil
          end
          nil
        end
      end

      private

      def over_name = over.to_s

      def from_name = from.to_s

      def tempo_name = tempo.to_s

      # Poetry's dropdown menu, with this item's root attributes (its controller and values, its
      # slot and the caller's own) through the identity: seam.
      def menu_options
        Poetry::Core::HTML::Attributes.merged(root_attributes.except("data-component")).symbolize_keys.merge(
          identity: self.class.component_title, side: (over&.to_sym == :center ? :bottom : side), align: align,
          side_offset: side_offset || (over ? 0 : 12), modal: modal, disabled: disabled,
          content_class: css(:content, class: [ (css(:"over_#{over}") if over && side_offset.nil?), content_class ].compact.join(" "))
        )
      end

      # The trigger: Poetry's ghost button as the glass's host, in the original's classes.
      def trigger_options(given)
        options = given.dup
        label = options.delete(:label)
        attributes = { "data-liquid-glass-host" => "" }.merge(stimulus_attributes_for(:trigger))
        Poetry::Core::HTML::Attributes.merged(attributes, options.except(:class)).symbolize_keys.merge(
          variant: :ghost, size: :default, label: label.presence, class: css(:trigger, class: options[:class])
        )
      end

      # The button's content in one element, so it sways with the glass as the neck pulls and snaps.
      def trigger_label(block)
        element_tag(:span, capture(&block), **element_attributes(:label))
      end

      # The group that holds the rows: the list the glass fades in and carries (no role of its own).
      def list_options
        { role: "none", class: css(:list), data: { slot: "liquid-glass-dropdown-menu-list", liquid_glass_list: "" } }
      end

      # A row in the original's classes: items and the separator, which arrives with them.
      def dressed(name, options)
        case name
        when :with_item, :with_checkbox_item then options.merge(class: css(:item, class: options[:class]))
        when :with_separator
          options.merge(class: css(:separator, class: options[:class]),
                        data: (options[:data] || {}).merge(liquid_glass_item: ""))
        else options
        end
      end
    end
  end
end
