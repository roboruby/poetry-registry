# frozen_string_literal: true

module Community
  module LiquidGlassMenu
    # A menu its button grows into: Poetry's dropdown menu, its button a
    # pill of clear glass whose own glass becomes the menu. Pressed, the
    # button's outline is thrown towards the menu, below, above or beside
    # it, swells into it, lands a little past it and settles, and the
    # rows come into focus under the glass; closing, it shrinks back into
    # the button. Rows are Poetry's: actions, checkbox and radio items,
    # groups with a label, shortcuts, separators and submenus, each
    # submenu a card of the same glass beside its row.
    #
    # The server renders Poetry's menu, finished: the button a translucent
    # pill and the menu a frosted pane, the look that stays without WebGL2.
    # A Stimulus controller loads the core's popup (glass_popup.js) and
    # plays its grow on Poetry's own open state, and dresses each submenu
    # in a liquid-glass-card. Poetry owns the behaviour: the keyboard,
    # typeahead, focus, submenus, placement and ARIA.
    #
    # The block builds the menu: menu.with_trigger { ... } is the button's
    # content, and every row Poetry's dropdown menu takes goes into the
    # glass list, nested ones too (with_group, with_radio_group, with_sub).
    #
    # Adapted from Liquid Glass's GlassMenu (MIT, Copyright (c) 2026
    # Bilal Abdullah Gürşen), https://github.com/bilalgursen/liquid-glass.
    # The glass is liquid-glass-liquid-glass's popup, and each submenu is a
    # liquid-glass-card.
    #
    # @example The three dots of a row, with a submenu
    #   <%= liquid_glass_menu(align: :center) do |menu| %>
    #     <% menu.with_trigger(label: "More", class: "w-12 px-0") { poetry_icon(name: :ellipsis) } %>
    #     <% menu.with_item do %><%= poetry_icon(name: :heart) %>Save to library<% end %>
    #     <% menu.with_sub do |sub| %>
    #       <% sub.with_trigger do %><%= poetry_icon(name: :"folder-input") %>Move to<% end %>
    #       <% sub.with_item { "Archive" } %>
    #     <% end %>
    #     <% menu.with_separator %>
    #     <% menu.with_item(variant: :destructive) { "Delete" } %>
    #   <% end %>
    # @example A view menu: options, one choice among a few, a shortcut
    #   <%= liquid_glass_menu(align: :center, content_class: "min-w-56") do |menu| %>
    #     <% menu.with_trigger { "View" } %>
    #     <% menu.with_group do |group| %>
    #       <% group.with_label { "Show" } %>
    #       <% group.with_checkbox_item(checked: true) { "Sidebar" } %>
    #     <% end %>
    #     <% menu.with_radio_group(value: "name") do |sort| %>
    #       <% sort.with_radio_item(value: "name") { "Name" } %>
    #       <% sort.with_radio_item(value: "size") { "Size" } %>
    #     <% end %>
    #     <% menu.with_item(shortcut: "⌘R") { "Refresh" } %>
    #   <% end %>
    # @example Opening to one side
    #   <%= liquid_glass_menu(side: :right, align: :center) do |menu| %>
    #     <% menu.with_trigger(label: "Open to the right", class: "w-12 px-0") { poetry_icon(name: :"arrow-right") } %>
    #     <% menu.with_item { "Rename" } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :liquid_glass_menu

      IDENTIFIER = "community--liquid-glass-menu"
      TEMPOS = %i[default quick].freeze
      SIDES = %i[top right bottom left].freeze
      ALIGNS = %i[start center end].freeze
      # The rows of Poetry's dropdown menu, and those whose block adds rows of their own.
      ROWS = %i[with_item with_checkbox_item with_radio_item with_label with_separator].freeze
      NESTS = %i[with_group with_radio_group with_sub].freeze
      # A submenu's glass: GlassCard with the popup's SURFACE_CARD (glass_popup.js), the glass of
      # everything that opens over the page (a 60% tint, a 10.25 px frost, a 0.3 px line).
      SURFACE_CARD = {
        tint: 0.6, blur: 10.25,
        optics: { border_color: "#000000", border_alpha: 0.08, border_width: 0.3, frost_mix: 0.89,
                  frost_edge: 1.15, saturation: 1.5, bend_depth: 0.7, bend_curve: 12,
                  dark: { tint_color: "#000000", border_color: "#ffffff", border_alpha: 0.79 } }
      }.freeze
      # A submenu lies 8 px clear of its menu's edge (its row is 6 px inside it), first rows level.
      SUB_OFFSETS = { "poetry--core--popper-side-offset-value" => 14, "poetry--core--popper-align-offset-value" => -6 }.freeze

      AGENT_RULES = [
        "Build it in the block: menu.with_trigger { \"View\" } is the button, then the rows of Poetry's dropdown menu.",
        "Use it for a menu with structure (checkbox and radio items, groups with a label, a submenu) or one that opens to a side.",
        "An icon-only trigger needs with_trigger(label: \"More\", class: \"w-12 px-0\"), its accessible name.",
        "The button is clear glass: put something behind it to bend (a pattern, an image), as the demo does."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER.to_sym do
            register
            value :tempo, from: :tempo_name, if: :tempo
          end
        end
        on :trigger do
          controller(IDENTIFIER.to_sym) { target :trigger }
        end
        on :card do
          controller(IDENTIFIER.to_sym) { target :card }
        end
      end

      option :tempo, :symbol, doc: ":quick opens it in 250 ms and closes it in 200; :default, or the page's tempo when unset."
      option :side, :symbol, default: :bottom, doc: "The side of the button the menu lies on (it flips when there is no room)."
      option :align, :symbol, default: :start, doc: "How the menu lines up with the button: :start, :center or :end."
      option :side_offset, :integer, default: 8, doc: "The gap in px between the button and the menu."
      option :modal, :boolean, default: true, doc: "While open, a press outside closes it and the page does not scroll."
      option :disabled, :boolean, default: false, doc: "Disables the button."
      option :content_class, :string, doc: "Classes merged onto the menu's pane (min-w-56 widens it)."

      validates :tempo, inclusion: { in: TEMPOS }, allow_nil: true
      validates :side, inclusion: { in: SIDES }
      validates :align, inclusion: { in: ALIGNS }

      part "liquid-glass-menu", "The root, which lays out as its contents, around Poetry's dropdown menu"
      part "liquid-glass-menu-label", "The button's content, which sways with the glass and goes as the glass leaves it"
      part "liquid-glass-menu-list", "Poetry's menu group that holds the rows: the list the glass brings into focus"
      part "liquid-glass-menu-card", "The template of the liquid-glass-card each submenu wears"

      # What the block builds, kept until the menu renders: the trigger's content and options,
      # and the rows in their order, each nesting row with the rows its own block adds.
      class Rows
        attr_reader :trigger, :rows

        def initialize(component)
          @component = component
          @trigger = nil
          @rows = []
        end

        # The button's content (the block) and its options: class:, label:, compose:.
        # In a submenu: its row's content and options.
        def with_trigger(**options, &block)
          @trigger = [ options, block ]
          nil
        end

        ROWS.each do |name|
          define_method(name) do |**options, &block|
            @rows << [ name, options, block, nil ]
            nil
          end
        end

        NESTS.each do |name|
          define_method(name) do |**options, &block|
            inner = Rows.new(@component)
            @component.record(inner, &block) if block
            @rows << [ name, options, nil, inner ]
            nil
          end
        end

        # Whether a submenu is among the rows, at any depth.
        def sub?
          rows.any? { |name, _, _, inner| name == :with_sub || inner&.sub? }
        end
      end

      # Keeps the block, which builds the menu, for #call.
      # @api private
      def render_in(view_context, **, &block)
        @menu_block = block
        super
      end

      # Runs a nesting row's block on its recorder, its output dropped.
      # @api private
      def record(rows, &)
        capture(rows, &)
        nil
      end

      # The root around Poetry's dropdown menu: the glass trigger and the rows inside the glass
      # list, and the card a submenu wears when there is one.
      # @api private
      def call
        built = Rows.new(self)
        record(built, &@menu_block) if @menu_block
        raise ArgumentError, "liquid_glass_menu needs menu.with_trigger { ... } in its block" unless built.trigger
        raise ArgumentError, "liquid_glass_menu needs at least one row: menu.with_item { ... }" if built.rows.empty?

        element_tag(:div, **root_attributes) do
          safe_join([ (card_template if built.sub?), menu(built) ].compact)
        end
      end

      private

      def tempo_name = tempo.to_s

      # Poetry's dropdown menu, laid out as its contents.
      def menu(built)
        render(Poetry::Ui::DropdownMenu::Component.new(**menu_options)) do |menu|
          trigger(menu, *built.trigger)
          menu.with_group(**list_options) do |list|
            replay(list, built.rows)
            nil
          end
          nil
        end
      end

      def menu_options
        { class: css(:menu), side: side, align: align, side_offset: side_offset, modal: modal, disabled: disabled,
          content_class: css(:content, class: content_class) }
      end

      # The trigger: Poetry's ghost button as the glass's host, in the original's classes; with
      # compose: true, the caller's own control (as a button group's item), given the wiring.
      def trigger(menu, given, block)
        options = given.dup
        if options.delete(:compose)
          return menu.with_trigger(compose: true, **options) do |wiring|
            capture(wiring.merge(data: wiring[:data].merge(trigger_target_data)), &block)
          end
        end

        label = options.delete(:label)
        attributes = { "data-liquid-glass-host" => "" }.merge(stimulus_attributes_for(:trigger))
        menu.with_trigger(**Poetry::Core::HTML::Attributes.merged(attributes, options.except(:class)).symbolize_keys,
                          variant: :ghost, size: :default, label: label.presence, class: css(:trigger, class: options[:class])) do
          element_tag(:span, capture(&block), **element_attributes(:label))
        end
      end

      # The trigger target as a data hash, for a composed trigger's wiring.
      def trigger_target_data
        stimulus_attributes_for(:trigger).to_h { |name, value| [ name.to_s.delete_prefix("data-").to_sym, value ] }
      end

      # The group that holds the rows: the list the glass brings into focus (no role of its own).
      def list_options
        { role: "none", class: css(:list), data: { slot: "liquid-glass-menu-list", liquid_glass_list: "" } }
      end

      # Each recorded row into Poetry's builder, in the original's classes; a nesting row's own
      # rows into the builder its block is given.
      def replay(builder, rows)
        rows.each do |name, options, block, inner|
          next builder.public_send(name, **dressed(name, options), &block) unless inner

          builder.public_send(name, **dressed(name, options)) do |nested|
            if inner.trigger
              trigger_options, trigger_block = inner.trigger
              nested.with_trigger(**dressed(:sub_trigger, trigger_options), &trigger_block)
            end
            replay(nested, inner.rows)
            nil
          end
        end
      end

      # A row's options in the original's classes. Checkbox and radio items keep the menu open
      # and come into focus with the glass, as the sub trigger does.
      def dressed(name, options)
        case name
        when :with_item then with_class(options, :item)
        when :with_checkbox_item, :with_radio_item
          glass_item({ close_on_select: false }.merge(with_class(options, :choice)))
        when :with_label then with_class(options, :heading)
        when :with_separator then with_class(options, :separator)
        when :with_group, :with_radio_group then with_class(options, :group)
        when :with_sub
          options.merge(content_class: css(:sub_content, class: options[:content_class]),
                        data: SUB_OFFSETS.merge(options[:data] || {}))
        when :sub_trigger then glass_item(with_class(options, :sub_trigger))
        else options
        end
      end

      def with_class(options, element)
        options.merge(class: css(element, class: options[:class]))
      end

      def glass_item(options)
        options.merge(data: (options[:data] || {}).merge(liquid_glass_item: ""))
      end

      # The card each submenu wears, in a template: the controller gives its attributes, its
      # canvas and its shadow to every submenu's content (Poetry's submenu takes only classes).
      def card_template
        card = render(Community::LiquidGlassCard::Component.new(**SURFACE_CARD, class: css(:card_corners)))
        element_tag(:template, card, **element_attributes(:card, stimulus_attributes_for(:card)))
      end
    end
  end
end
