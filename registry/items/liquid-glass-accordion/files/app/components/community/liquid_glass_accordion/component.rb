# frozen_string_literal: true

module Community
  module LiquidGlassAccordion
    # An accordion of liquid glass, in two forms. variant: :pills (the
    # default) is a list of glass pills, each as wide as its label: pressed,
    # a pill grows in width and height together into a card that holds its
    # content while the pills above and below make room. Its label leaves at
    # once and the content arrives once the card has room for it. Previous
    # and Next open the item above or below without closing the card, and
    # Close or Escape hands the card back to its pill, with focus. variant:
    # :tiles is a block of glass tiles that lie against each other: pressed,
    # a tile steps 10 px away from its neighbours, rounds its corners and
    # springs open a little past its height, and its answer clears from a
    # blur; pressed again, it closes.
    #
    # It composes Poetry's accordion: its items, triggers and panels own the
    # open state, the keyboard (arrows between the triggers) and the ARIA
    # (buttons in h3 headings, labelled regions). Each pill and each tile is
    # a glass host through the core's seam, and Previous, Next and Close are
    # liquid glass buttons. The server renders the finished accordion with
    # its open items, as plain frosted panels; the item's controller writes
    # the growth, the room the others make and the springs on the glass
    # engine's own frame, and without WebGL2 the panels stay frosted and
    # still move. Reduced motion takes every size at once.
    #
    # Adapted from Liquid Glass's GlassAccordion (MIT, Copyright (c) 2026
    # Bilal Abdullah Gürşen), https://github.com/bilalgursen/liquid-glass.
    # The glass is liquid-glass-liquid-glass; the buttons are
    # liquid-glass-button.
    #
    # @example Pills with the step and close buttons
    #   <%= liquid_glass_accordion(list_label: "Pillars") do |accordion| %>
    #     <% accordion.with_previous_button %>
    #     <% accordion.with_next_button %>
    #     <% accordion.with_item(value: "salah", title: "Salah") { "Five prayers a day, facing the Kaaba." } %>
    #     <% accordion.with_item(value: "sawm", title: "Sawm") { "The fast of Ramadan, from dawn until sunset." } %>
    #     <% accordion.with_close_button(class: "absolute end-4 top-4") %>
    #   <% end %>
    # @example Tiles for questions and answers, the first one open
    #   <%= liquid_glass_accordion(variant: :tiles, open: %w[hours], class: "max-w-md") do |accordion| %>
    #     <% accordion.with_item(value: "hours", title: "When does the fast begin and end?") { "From dawn until sunset." } %>
    #     <% accordion.with_item(value: "fitr", title: "What is zakat al-fitr?") { "A charity given before the Eid prayer." } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :liquid_glass_accordion

      GLASS = Community::LiquidGlassLiquidGlass::Component
      BUTTON = Community::LiquidGlassButton::Component
      IDENTIFIER = "community--liquid-glass-accordion"
      VARIANTS = %i[pills tiles].freeze
      TEMPOS = %i[default quick].freeze

      # The glass of everything that opens over the page: a 60% tint (the
      # engine's white on a light page, black on a dark one), a 10.25 px
      # frost, a bend close to the edge and a 0.3 px line in the
      # foreground's colour (8% on light glass, 79% on dark). No light or
      # shadow of its own.
      TINT = 0.6
      BLUR = 10.25
      OPTICS = {
        bend_mode: "radial", border_color: "var(--foreground)", border_alpha: 0.08, border_width: 0.3,
        frost_mix: 0.89, frost_edge: 1.15, saturation: 1.5, refraction: 1, bend_depth: 0.7, bend_curve: 12,
        dispersion: 0, magnify: 0, light: 0, cursor_light: false, shadow: 0
      }.freeze
      DARK = { border_alpha: 0.79 }.freeze
      # Room in a pill's picture of the page: it grows sideways into its card
      # and travels up and down. A tile only travels up and down.
      ROOM = { x: 320, y: 256 }.freeze
      SLACK = { y: 256 }.freeze
      # What a pill's or a tile's glass leaves out of the page it bends.
      PILLS = "[data-liquid-glass-accordion-item],[data-liquid-glass-accordion-control]"
      TILES = "[data-liquid-glass-accordion-item]"
      # The step and close buttons: their names, and their Lucide icons.
      CONTROLS = { previous: [ "Previous", :"chevron-up" ], next: [ "Next", :"chevron-down" ],
                   close: [ "Close", :x ] }.freeze

      AGENT_RULES = [
        "Items via with_item(value:, title:) { content }; value names the item in open:.",
        "variant: :pills (the default) opens each pill into a card; variant: :tiles is a block of tiles for " \
        "questions and answers, with no buttons.",
        "Pills only: with_previous_button, with_next_button and with_close_button render the step and close " \
        "buttons, which show while a card is open; place them with class:.",
        "Put the accordion over something (a picture, a coloured section): its glass bends the page behind it."
      ].freeze

      # The required slot, stated statically so checks can flag it unrendered.
      REQUIRED_SLOTS = { item: "at least one item" }.freeze

      use_stimulus do
        on :root do
          controller :"community--liquid-glass-accordion" do
            register
            value :variant, from: :variant_name
            value :bounce, from: :bounce_flag
          end
        end
      end

      renders_many :items,
                   doc: "One item: value: (its key in open:), title: (the label's text or markup), disabled: and a " \
                        "block of content; class: and other keywords land on the pill or the tile.",
                   renders: lambda { |value:, title:, disabled: false, **attrs, &block|
                     entries << { value: value.to_s, title: title, disabled: disabled, attrs: attrs, body: block }
                     nil
                   }
      renders_one :previous_button,
                  doc: "Pills: a button that opens the item above the open one (label: names it, class: places it).",
                  renders: lambda { |**attrs|
                    controls[:previous] = attrs
                    nil
                  }
      renders_one :next_button,
                  doc: "Pills: a button that opens the item below the open one (label: names it, class: places it).",
                  renders: lambda { |**attrs|
                    controls[:next] = attrs
                    nil
                  }
      renders_one :close_button,
                  doc: "Pills: a button that closes the open card and returns focus to its pill.",
                  renders: lambda { |**attrs|
                    controls[:close] = attrs
                    nil
                  }

      style :variant, default: :pills, required: true, variants: VARIANTS,
                      doc: ":pills grow into cards; :tiles part to let one open, for questions and answers."
      option :open, ActiveModel::Type::Value.new, doc: "The value (or list of values) of the items rendered open."
      option :multiple, :boolean, default: false, doc: "Lets several items stay open at once."
      option :collapsible, :boolean, default: true,
                                     doc: "Whether the open item can close; false keeps one open (one at a time)."
      option :disabled, :boolean, default: false, doc: "Stops every item from opening or closing."
      option :tempo, :symbol,
             doc: ":quick grows a card in 0.3 s and shrinks it in 0.25, and moves the tiles on a stiffer " \
                  "spring; the page's tempo (data-liquid-glass-tempo) when unset."
      option :bounce, :boolean, default: true, doc: "Tiles: the height goes a little past its size before it settles."
      option :tint, :float, default: TINT, doc: "How much tint covers the page behind the glass, 0 to 1."
      option :blur, :float, default: BLUR, doc: "How much the page behind the glass is frosted, in px."
      option :optics, ActiveModel::Type::Value.new,
             doc: "Fine tuning of the glass, the core's optics: with snake_case keys (border_color:, " \
                  "border_alpha:, refraction:, dark: { ... }), merged over the accordion's own."
      option :list_class, :string, doc: "Pills: classes for the column the pills stand in."
      option :list_label, :string, doc: "Pills: the accessible name of the list of pills."

      validates :tempo, inclusion: { in: TEMPOS }, allow_nil: true
      validates :tint, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }
      validates :blur, numericality: { greater_than_or_equal_to: 0 }

      part "liquid-glass-accordion", "The accordion: the step and close buttons and the list (pills), or the tiles",
           states: {
             "data-variant" => { condition: "always - variant:", values: VARIANTS.map(&:to_s) },
             "data-liquid-glass-tempo" => { condition: "tempo: given", values: TEMPOS.map(&:to_s) }
           },
           vars: { "--liquid-glass-accordion-tint" => "the frosted look's tint (tint:)",
                   "--liquid-glass-accordion-blur" => "the frosted look's blur (blur:)",
                   "--liquid-glass-accordion-clip" => "a moving pill's size, which cuts its label and card" }
      part "liquid-glass-accordion-control", "The span round a step or close button: shown while a card is open",
           states: { "data-shown" => "a card is open" }

      # Enforces at least one item.
      # @api private
      def before_render
        raise ArgumentError, "liquid_glass_accordion requires at least one with_item" unless items?
      end

      # The root: its variant, its tempo, and a tint or blur of the caller's
      # for the frosted look (the stylesheet holds the defaults).
      def root_attributes
        look = []
        look << "--liquid-glass-accordion-tint: #{(tint.to_f.clamp(0, 1) * 100).round(2)}%" unless tint.to_f == TINT
        look << "--liquid-glass-accordion-blur: #{[ blur.to_f, 0 ].max}px" unless blur.to_f == BLUR
        super({ "data-variant" => variant_name, "data-liquid-glass-tempo" => tempo&.to_s,
                "style" => look.join("; ").presence }.compact)
      end

      private

      def variant_name = variant.to_s

      def bounce_flag = bounce == true

      def pills? = variant.to_sym == :pills

      def entries
        @entries ||= []
      end

      def controls
        @controls ||= {}
      end

      # The open values, as the list Poetry's accordion takes.
      def open_values
        values = Array(open).map(&:to_s)
        multiple ? values : values.first(1)
      end

      # The glass's optics: the caller's over the accordion's own; the
      # caller's line applies to dark glass too, which keeps the tint.
      def glass_optics
        given = GLASS.camelized(optics.to_h).transform_keys(&:underscore).symbolize_keys
        dark = DARK.merge(tint: tint.to_f).merge(given.slice(:border_color, :border_alpha))
                   .merge(given[:dark].to_h.transform_keys { _1.to_s.underscore.to_sym })
        OPTICS.merge(given.except(:dark)).merge(dark: dark)
      end

      # The glass host on one pill or tile: the core's controller and values.
      def host_data
        @host_data ||= GLASS.host_data(tint: tint.to_f, blur: blur.to_f, swell: false, optics: glass_optics,
                                       slack: (pills? ? ROOM : SLACK), except: (pills? ? PILLS : TILES))
      end

      # Poetry's accordion with every item: the column of pills, or the tiles.
      def list
        bodies = entries.map { |entry| entry[:body] ? capture(&entry[:body]) : "" }
        attrs = { type: (multiple ? :multiple : :single), collapsible: collapsible, open: open_values,
                  class: css(pills? ? :pill_list : :tile_list, class: (list_class if pills?)) }
        attrs.merge!(role: "list", aria: { label: list_label.presence }.compact) if pills?
        render(Poetry::Ui::Accordion::Component.new(**attrs)) do |accordion|
          entries.each_with_index { |entry, index| glass_item(accordion, entry) { bodies[index] } }
        end
      end

      # One pill or tile: Poetry's item as a glass host, its label with the
      # canvas the core's controller moves to the item's first child.
      def glass_item(accordion, entry, &)
        attrs = entry[:attrs].dup
        data = host_data.merge(liquid_glass_accordion_item: entry[:value]).merge(attrs.delete(:data).to_h)
        accordion.with_item(value: entry[:value], title: label_for(entry[:title]), disabled: disabled || entry[:disabled],
                            class: css(pills? ? :pill : :tile, class: attrs.delete(:class)),
                            data: data, **(pills? ? { role: "listitem" } : {}), **attrs, &)
      end

      # The label: the glass's canvas, then a pill's plus, then the title.
      def label_for(title)
        plus = (helpers.poetry_icon(name: :"circle-plus", class: css(:plus)) if pills?)
        safe_join([ element_tag(:canvas, "", **GLASS.canvas_attributes), plus, title ].compact)
      end

      # A step or close button the caller placed, in its span: shown, and
      # reachable, only while a card is open. Tiles have none.
      def control(kind)
        return unless pills? && controls.key?(kind)

        attrs = controls[kind].dup
        name, icon = CONTROLS.fetch(kind)
        shown = open_values.any?
        ends = { previous: open_values.empty? || neighbour(-1).nil?, next: open_values.empty? || neighbour(1).nil? }
        button = render(BUTTON.new(
                          icon: icon, label: attrs.delete(:label).presence || name, pull: false, class: css(:button),
                          data: { liquid_glass_accordion_control: kind.to_s, action: "#{IDENTIFIER}##{kind}",
                                  "#{IDENTIFIER.tr("-", "_")}_target": "control" },
                          **({ inert: true } unless shown), **({ aria: { disabled: "true" } } if ends[kind])
                        ))
        span = { "data-shown" => ("" if shown), "class" => css(:control, class: attrs.delete(:class)) }.compact
        element_tag(:span, button, **element_attributes(:control, span.merge(attrs)))
      end

      # The item `offset` away from the first open one that can open, as the
      # step buttons find it (nil past either end).
      def neighbour(offset)
        index = entries.index { open_values.include?(_1[:value]) }
        return if index.nil?

        loop do
          index += offset
          return if index.negative? || index >= entries.size
          return entries[index] unless disabled || entries[index][:disabled]
        end
      end
    end
  end
end
