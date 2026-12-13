# frozen_string_literal: true

module Community
  module LiquidGlassSearch
    # A search field of liquid glass that looks in several layers at once
    # (apps, files, people: whatever the page names) and opens into its
    # results, one body of glass throughout. Left empty under focus or the
    # pointer, its layers bud off its end as droplets; typed in, they melt
    # back, the best match completes the text and the field grows down into
    # its rows, with the layers that answered lined up as chips above them.
    # A droplet or a chip looks in that layer alone.
    #
    # layers: is the list of layers, each { value:, label:, icon: (a Lucide
    # name), items: [{ value:, label:, description:, keywords:, icon:,
    # disabled: }] } or, for a layer that answers later, url: (fetched with
    # the text as q, answering a JSON array of the same items). Poetry's
    # command controller owns the list's keyboard, highlight and announced
    # count; this item's controller ranks and lists the rows, and the core
    # liquid-glass-liquid-glass draws the glass and the droplets.
    #
    # The server renders the finished field: a frosted, translucent pill
    # with its lens and placeholder (and, with default_layer:, that layer's
    # chip and rows, open). The glass takes over once its first frame is
    # drawn; without WebGL2 the frosted look stays and the droplets are
    # round buttons at the field's end.
    #
    # Adapted from Liquid Glass's GlassSearch (MIT, Copyright (c) 2026 Bilal
    # Abdullah Gürşen), https://github.com/bilalgursen/liquid-glass. The
    # glass is liquid-glass-liquid-glass, composed through its seam.
    #
    # @example Layers of known items
    #   <%= liquid_glass_search(label: "Search", placeholder: "Search", class: "w-full max-w-md",
    #                           layers: [
    #                             { value: "apps", label: "Apps", icon: "layout-grid",
    #                               items: [{ value: "notes", label: "Notes" }, { value: "maps", label: "Maps" }] },
    #                             { value: "people", label: "People", icon: "users",
    #                               items: [{ value: "muadh", label: "Muadh ibn Jabal", description: "Teacher of Yemen" }] }
    #                           ]) %>
    # @example A layer the server answers, and the field opened on one layer
    #   <%= liquid_glass_search(label: "Search", default_layer: "apps",
    #                           layers: [
    #                             { value: "apps", label: "Apps", icon: "layout-grid", items: [{ value: "notes", label: "Notes" }] },
    #                             { value: "files", label: "Files", icon: "folder", url: "/search/files" }
    #                           ]) %>
    class Component < Poetry::Core::Component
      helper :liquid_glass_search

      GLASS = Community::LiquidGlassLiquidGlass::Component
      TEMPOS = %i[default quick].freeze
      # The field is 48 px tall; the glass draws four droplets at most.
      HEIGHT = 48
      DROPLETS = 4

      # The field's own glass, as the original gives it: Button's glass with
      # a frosted face that takes a quarter of the kit's light, a hairline of
      # dark on its very edge, vivid colour through it and Card's shadow.
      OPTICS = {
        outline_color: "#000000", outline_alpha: 0.13, outline_width: 0.85, inner: 0.25, reflection: 0.25,
        caustic: 0.25, rim: 0.75, mirror: 0.25, saturation: 2, shadow: 1.74, shadow_softness: 4.17,
        shadow_offset: 1.82, shadow_flush: true
      }.freeze

      AGENT_RULES = [
        "layers: is the data: each layer { value:, label:, icon: (a Lucide name), items: [...] } or url: for one " \
        "the server answers with a JSON array of { value, label, description, keywords, disabled }.",
        "Act on a chosen row by listening for community--liquid-glass-search:action (detail value, label, layer).",
        "class: sizes the field (w-80 unless a w-* is given); it is always 48 px tall at rest and opens downwards " \
        "over what lies below it.",
        "It is clear glass: put it over something to bend (a picture, colour, a grid), not on a flat card."
      ].freeze

      use_stimulus do
        on :root do
          controller :"poetry--core--command" do
            register
            value :filter, false
          end
          controller :"community--liquid-glass-search" do
            register
            value :layers_after, from: :layers_after_ms
            value :limit, from: :limit_count
            value :layer, from: :default_layer_value, if: :default_layer?
            value :tempo, from: :tempo_name, if: :tempo?
            action :chose, on: "poetry:command:select"
            action :filtered, on: "poetry:command:filter"
            action :focused, on: :focusin
            action :blurred, on: :focusout
            action :entered, on: :pointerenter
            action :left, on: :pointerleave
            action :morphed, on: :"turbo:morph-element"
          end
        end
        on :field do
          controller :"community--liquid-glass-search" do
            target :field
            action :press, on: :pointerdown
          end
        end
        on :input do
          controller :"community--liquid-glass-search" do
            target :input
            action :typed, on: :input
            action :key, on: :keydown
          end
          controller :"poetry--core--command" do
            action :filter_input, on: :input
            action :keydown, on: :keydown
          end
        end
        on :item do
          controller :"poetry--core--command" do
            action :activate, on: :click
            action :pointer_highlight, on: :pointermove
          end
        end
        on :chosen do
          controller :"community--liquid-glass-search" do
            target :chosen
            action :release, on: :click
          end
        end
        on :chip do
          controller :"community--liquid-glass-search" do
            target :chip
            action :pick, on: :click
          end
        end
        on :drop do
          controller :"community--liquid-glass-search" do
            target :drop
            action :pick, on: :click
          end
        end
        %i[clip room placeholder sizer still flow completion typed rest origin best body separator chips list empty
           leaving layer_template item_template].each do |part|
          on part do
            controller(:"community--liquid-glass-search") { target part }
          end
        end
      end

      option :layers, ActiveModel::Type::Value.new, required: true,
                                                   doc: "The layers, in order: { value:, label:, icon: (a Lucide name), " \
                                                        "items: [{ value:, label:, description:, keywords:, icon:, disabled: }] " \
                                                        "} or url: for one the server answers (fetched with q, answering a " \
                                                        "JSON array of the same items)."
      option :label, :string, required: true, doc: "The field's accessible name."
      option :placeholder, :string, doc: "Shown while the field is empty; one too long for it flows through it."
      option :default_layer, :string, doc: "The layer (its value) the field looks in alone at first; nil: every layer."
      option :layers_after, :integer, default: 2000,
                                      doc: "How long the empty field waits, under focus or the pointer, before its " \
                                           "layers bud off, in ms."
      option :arrive, :boolean, default: false,
                                doc: "The field comes in a little large, out of a blur, as it renders: for a field " \
                                     "that is summoned."
      option :empty, :string, default: "No results", doc: "Shown when nothing matches, in the page's language."
      option :limit, :integer, default: 50, doc: "The most rows listed at once."
      option :tint, :float, default: 0.74, doc: "How much tint covers the backdrop, 0 to 1."
      option :blur, :float, default: 3.5, doc: "How much the backdrop is frosted, in px like CSS blur()."
      option :optics, ActiveModel::Type::Value.new,
             doc: "Fine tuning, the original's GlassOptics with snake_case keys, merged over the field's own."
      option :tempo, :symbol,
             doc: ":quick grows the field into its results in 250 ms and shuts it in 200; :default the speed it " \
                  "was made with. nil: the page's tempo."

      validates :tint, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }
      validates :blur, numericality: { greater_than_or_equal_to: 0 }
      validates :tempo, inclusion: { in: TEMPOS }, allow_nil: true

      part "liquid-glass-search", "The field's wrapper, 48 px tall; Poetry's command controller rides here",
           states: {
             "data-state" => { condition: "always - open while the field shows its results", values: %w[open closed] },
             "data-chosen" => { condition: "while one layer is looked in alone" },
             "data-apart" => { condition: "while the droplets are out (controller-written)" },
             "data-drops" => { condition: "how many droplets fit the field (controller-written)" },
             "data-leaving" => { condition: "while the glass shuts over the last rows (controller-written)" },
             "data-tempo" => { condition: "the tempo, the field's own or the page's", values: %w[default quick] },
             "data-arrive" => { condition: "arrive: - the field comes in as it renders" }
           }
      part "liquid-glass-search-field", "The glass: the core's host, growing down over what lies below"
      part "liquid-glass-search-clip", "What cuts the rows at the glass's edge"
      part "liquid-glass-search-row", "The field's own line: lens, chosen layer, text and best match's icon"
      part "liquid-glass-search-lens", "The lens at the start of the field"
      part "liquid-glass-search-chosen", "The chosen layer's chip in the field; a press lets it go"
      part "liquid-glass-search-room", "The text's room, over which the placeholder and completion are drawn"
      part "liquid-glass-search-placeholder", "The placeholder, drawn by the field; it flows when it does not fit"
      part "liquid-glass-search-sizer", "The placeholder measured"
      part "liquid-glass-search-still", "The placeholder at rest"
      part "liquid-glass-search-flow", "The flowing placeholder: two copies, sliding by one"
      part "liquid-glass-search-completion", "The best match's rest after the text, and its layer"
      part "liquid-glass-search-typed", "What was typed, unseen, to place the completion"
      part "liquid-glass-search-rest", "The completion"
      part "liquid-glass-search-origin", "The completion's layer"
      part "liquid-glass-search-best", "The best match's icon at the field's end"
      part "liquid-glass-search-body", "What the field grows down into"
      part "liquid-glass-search-separator", "The hairline under the field's line"
      part "liquid-glass-search-chips", "The layers that answered, as chips"
      part "liquid-glass-search-chip", "One layer's chip; a press looks in it alone"
      part "liquid-glass-search-list", "The rows: Poetry's command list, role listbox"
      part "liquid-glass-search-empty", "Shown when nothing matches, a disabled option"
      part "liquid-glass-search-leaving", "The last rows, a picture, while the glass shuts over them"
      part "liquid-glass-search-drop", "One layer's droplet at the field's end; a press looks in it alone"
      part "liquid-glass-search-drop-icon", "The droplet's icon, which comes in as it lands"
      part "liquid-glass-search-icon", "A row's icon"
      part "liquid-glass-search-text", "A row's label (Poetry's command item text) over its description"
      part "liquid-glass-search-description", "A row's quieter second line"
      part "liquid-glass-search-source", "A row's layer, while every layer is looked in"
      part "liquid-glass-search-layer-template", "A layer: its value, label and url, and its blank row"
      part "liquid-glass-search-item-template", "A known item's row, cloned when it is listed"

      # The wrapper: Poetry's command and this item's controller, and the field's state.
      def root_attributes
        super({ "data-state" => open? ? "open" : "closed", "data-chosen" => (chosen ? "" : nil),
                "data-drops" => drops.size.to_s, "data-tempo" => tempo&.to_s, "data-arrive" => (arrive ? "" : nil) }.compact)
      end

      def before_render
        raise ArgumentError, "liquid_glass_search needs layers: (at least one)" if layer_list.empty?
      end

      private

      def layers_after_ms = layers_after.to_i

      def limit_count = limit.to_i

      def default_layer? = chosen.present?

      def default_layer_value = chosen[:value]

      def tempo? = tempo.present?

      def tempo_name = tempo.to_s

      # The layers, with their items, as hashes with symbol keys.
      def layer_list
        @layer_list ||= Array(layers).map do |given|
          layer = given.to_h.symbolize_keys
          %i[value label icon].each do |key|
            raise ArgumentError, "liquid_glass_search: each layer needs #{key}:" if layer[key].blank?
          end
          items = Array(layer[:items]).map do |item|
            item = item.to_h.symbolize_keys
            raise ArgumentError, "liquid_glass_search: each item needs value: and label:" if item[:value].blank? || item[:label].blank?

            item.merge(value: item[:value].to_s, label: item[:label].to_s, keywords: Array(item[:keywords]).map(&:to_s))
          end
          layer.merge(value: layer[:value].to_s, label: layer[:label].to_s, items: items)
        end
      end

      # The layer looked in alone at first, or nil.
      def chosen = @chosen ||= layer_list.find { |layer| layer[:value] == default_layer.to_s }

      # Whether the server renders the field open: one layer chosen, listing what it knows.
      def open? = chosen.present? && first_rows.any?

      # The rows a chosen layer lists before anything is typed: its known items, in order.
      def first_rows = chosen ? chosen[:items].first([ limit.to_i, 1 ].max) : []

      # The droplets: one per layer, four at most, none for a single layer.
      def drops = layer_list.size > 1 ? layer_list.first(DROPLETS) : []

      def base_id = @base_id ||= poetry_instance_id("liquid-glass-search")

      def list_id = "#{base_id}-list"

      # GlassLayer's props as the field gives them: still under the pointer, shaded for its height at rest.
      def glass_data
        given = (optics || {}).to_h.symbolize_keys
        GLASS.host_data(material: :clear, tint: tint, blur: blur, swell: false, rest_height: HEIGHT, droplet: :merged,
                        optics: OPTICS.merge(given))
      end

      def field_attributes
        element_attributes(:field, { "class" => css(:field),
                                     "data-state" => open? ? "open" : "closed", data: glass_data })
      end

      def input_attributes
        element_attributes(:input, {
                             "type" => "text", "data-slot" => "command-input", "id" => "#{base_id}-input",
                             "role" => "combobox", "aria-expanded" => open?.to_s, "aria-controls" => list_id,
                             "aria-autocomplete" => "list", "aria-label" => label, "autocomplete" => "off",
                             "autocorrect" => "off", "spellcheck" => "false", "enterkeyhint" => "search",
                             "placeholder" => placeholder.presence
                           }.compact)
      end

      # The original's lens: a circle and its handle.
      def lens
        circle = element_tag(:circle, "", cx: "11", cy: "11", r: "7")
        handle = element_tag(:path, "", d: "m20 20-3.5-3.5")
        element_tag(:svg, safe_join([ circle, handle ]),
                    **element_attributes(:lens, { "viewBox" => "0 0 24 24", "fill" => "none", "stroke" => "currentColor",
                                                  "stroke-width" => "2", "stroke-linecap" => "round",
                                                  "stroke-linejoin" => "round", "aria-hidden" => "true" }))
      end

      def icon(name) = render(Poetry::Ui::Icon::Component.new(name: name.to_s.to_sym))

      # The chosen layer's chip in the field, one per layer, shown for the chosen one.
      def chosen_chip(layer)
        element_tag(:button, safe_join([ icon(layer[:icon]), layer[:label] ]),
                    **element_attributes(:chosen, { "type" => "button", "data-layer" => layer[:value],
                                                    "aria-label" => layer[:label], "aria-pressed" => "true",
                                                    "hidden" => (chosen == layer ? nil : true) }.compact))
      end

      # A layer's chip under the field, shown once it has answered.
      def chip(layer)
        element_tag(:button, safe_join([ icon(layer[:icon]), layer[:label] ]),
                    **element_attributes(:chip, { "type" => "button", "data-layer" => layer[:value],
                                                  "data-liquid-glass-pick" => "", "aria-pressed" => "false",
                                                  "tabindex" => "-1", "hidden" => true }))
      end

      # One layer's droplet at the field's end, placed from it by its index from the end.
      def drop(layer, index)
        from_end = drops.size - 1 - index
        fallback = element_tag(:span, "", "aria-hidden" => "true", "data-liquid-glass-fallback" => "", class: css(:drop_fallback))
        glyph = element_tag(:span, icon(layer[:icon]), **element_attributes(:drop_icon, { "aria-hidden" => "true" }))
        element_tag(:button, safe_join([ fallback, glyph ]),
                    **element_attributes(:drop, {
                                           "class" => classnames(css(:drop), css(:"drop_#{from_end}")),
                                           "type" => "button", "data-layer" => layer[:value],
                                           "data-liquid-glass-drop" => "", "aria-label" => layer[:label],
                                           "title" => layer[:label], "aria-pressed" => "false",
                                           "aria-hidden" => "true", "tabindex" => "-1"
                                         }))
      end

      # One row: the item's icon (or its layer's), its label and description, and its layer.
      # A layer's blank row (item nil) is filled in by the controller.
      def row(layer, item, id: nil, highlighted: false)
        attrs = { "data-slot" => "command-item", "class" => css(:item), "id" => id, "role" => "option",
                  "data-poetry-collection-item" => "", "data-liquid-glass-item" => "",
                  "data-value" => (item && "#{layer[:value]}:#{item[:value]}"), "data-filter-value" => item&.dig(:label),
                  "data-keywords" => item && item[:keywords].join(" ").presence,
                  "data-highlighted" => (highlighted ? "" : nil) }
        if item && item[:disabled]
          attrs["aria-disabled"] = "true"
          attrs["data-disabled"] = ""
        end
        element_tag(:div, **element_attributes(:item, attrs.compact)) do
          safe_join([
                      element_tag(:span, icon(item&.dig(:icon).presence || layer[:icon]), **element_attributes(:icon, { "aria-hidden" => "true" })),
                      element_tag(:span, **element_attributes(:text)) do
                        safe_join([
                                    element_tag(:span, item&.dig(:label).to_s, **element_attributes(:label, { "data-slot" => "command-item-text" })),
                                    element_tag(:span, item&.dig(:description).to_s,
                                                **element_attributes(:description, { "hidden" => (item&.dig(:description).present? ? nil : true) }.compact))
                                  ])
                      end,
                      element_tag(:span, layer[:label], **element_attributes(:source))
                    ])
        end
      end

      # A layer: its value, label and url, and its blank row for what its url answers.
      def layer_template(layer)
        element_tag(:template, row(layer, nil),
                    **element_attributes(:layer_template, { "data-layer" => layer[:value], "data-label" => layer[:label],
                                                            "data-url" => layer[:url].presence }.compact))
      end

      # A known item's row, with what the controller ranks it by.
      def item_template(layer, item)
        element_tag(:template, row(layer, item),
                    **element_attributes(:item_template, {
                                           "data-layer" => layer[:value], "data-value" => item[:value],
                                           "data-label" => item[:label], "data-description" => item[:description].presence,
                                           "data-words" => item[:keywords].join("\n").presence,
                                           "data-disabled" => (item[:disabled] ? "" : nil)
                                         }.compact))
      end

      # The rows a chosen layer lists as the page loads (the controller lists them again as it connects).
      def first_row_tags
        index = layer_list.flat_map { |layer| layer[:items].map { |item| [ layer, item ] } }.index { |layer, _| layer == chosen }
        first_rows.each_with_index.map do |item, offset|
          row(chosen, item, id: "#{list_id}-s#{index + offset}", highlighted: offset.zero?)
        end
      end

      # The best match's icon at the field's end, for a field rendered open.
      def best_icon = open? ? icon(first_rows.first[:icon].presence || chosen[:icon]) : ""

      # Poetry's command's count, said politely after typing pauses.
      def status
        element_tag(:span, "", "data-slot" => "command-status", "role" => "status", "aria-live" => "polite",
                               "class" => css(:status),
                               "data-zero" => helpers.t("poetry.command.results", count: 0),
                               "data-one" => helpers.t("poetry.command.results", count: 1),
                               "data-other" => helpers.t("poetry.command.results.other", count: "%{count}")) # rubocop:disable Style/FormatStringToken
      end
    end
  end
end
