# frozen_string_literal: true

module Community
  module ReuiFilters
    # A filter bar over a schema of fields. A person adds a filter (picks
    # a field, then a condition, then a value), edits a filter's condition
    # and value, and removes it; the result is one query, a tree of rules
    # and groups joined by and or or (Query builds and reads it).
    #
    # variant: :basic (the default) draws the rules as a row of chips: the
    # field, the condition, the value and a menu (Duplicate, Negate,
    # Remove), then Add filter (a field picker; once chips sit beside it,
    # an icon) and, with show_clear:, Clear. variant: :advanced draws the
    # condition builder: one row per rule (Where, And or Or, the field, the
    # condition, the value, a menu), nested groups as cards with their own
    # Add filter, and Add filter, Add group and Clear all under them; in a
    # popover off an Advanced filter button carrying the rule count, or in
    # place with advanced_mode: :inline. With reorderable: a grip drags a
    # row (or a group) to another place, Alt with ArrowUp or ArrowDown moves
    # it, and its menu moves it up, down, to the top or into a group.
    #
    # The fields are hashes: id:, label:, icon: (a Lucide name, or markup),
    # and either fields: (a branch the picker drills into; a rule stores
    # the whole path) or type: (:text, :number, :range, :select,
    # :multiselect, :boolean) with options: ([{ value:, label:, icon:,
    # exclusive: }]) for the option types. default_operator:, placeholder:,
    # searchable: false (a menu with its search hidden), pin_selected:
    # (picks above the rest), sort_selected: :label, keywords:, count:,
    # column: (the storage name Query.expression prints), class_name: (the
    # editor panel's classes), the display (display: :stack, :labels or
    # :pattern, empty_text:, stack_max:, stack_count: :overflow,
    # stack_class:, labels_max:, unit:, value_labels:) and editor: (:toggles,
    # :radios, :checks, :switch or :native_select in place of the built-in
    # menu, the option's description: as a radio's hint).
    #
    # value: is the query (a hash, or its JSON). A person's change updates
    # data-community--reui-filters-query-value, writes the hidden input
    # name: carries the query in (as JSON), and dispatches
    # community--reui-filters:change with { value, reason }. A button with
    # command: "--query" and commandfor: the filters' id sets the query to
    # its value: (JSON), with no event; an element with
    # data-reui-filters-for: the id and data-reui-filters-show: "count",
    # "json" or "expression" shows the query that way.
    #
    # Adapted from ReUI's filters (MIT, Copyright (c) 2025 Keenthemes Inc),
    # https://github.com/keenthemes/reui. Its query model, operators,
    # labels and editors are Ruby here (Query, Schema) and its browser
    # state the controller's.
    #
    # @example A chip row over a status and a title
    #   <%= reui_filters(name: "filters", show_clear: true,
    #                    fields: [{ id: "title", label: "Title", type: :text, icon: :type },
    #                             { id: "status", label: "Status", type: :select, icon: :"circle-dot",
    #                               options: [{ value: "active", label: "Active" }, { value: "archived", label: "Archived" }] }],
    #                    value: Community::ReuiFilters::Query.query) %>
    # @example The builder in place, rows reorderable
    #   <%= reui_filters(id: "issue-filters", variant: :advanced, advanced_mode: :inline, reorderable: true,
    #                    fields: fields, value: query) %>
    #   <span data-reui-filters-for="issue-filters" data-reui-filters-show="count"></span>
    class Component < Poetry::Core::Component
      include Display
      include FieldPicker
      include OptionMenu
      include Editors

      helper :reui_filters

      IDENTIFIER = :"community--reui-filters"
      VARIANTS = %i[basic advanced].freeze
      MODES = %i[popover inline].freeze
      SIZES = %i[default sm].freeze

      AGENT_RULES = [
        "fields: is the schema: id:, label:, icon: (a Lucide name), then fields: for a branch or type: " \
        "(:text, :number, :range, :select, :multiselect, :boolean) with options: for the option types.",
        "value: is the query: Community::ReuiFilters::Query.query([Query.rule(id:, path:, operator:, value:)]); " \
        "Query.match?(record, query) filters records on the server.",
        "Give it name: inside a form and the query submits as JSON; Query.parse reads it back.",
        "variant: :advanced draws the condition builder (nested groups); advanced_mode: :inline puts it in place.",
        "Listen for community--reui-filters:change (detail { value, reason }) to act on a person's edit."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER do
            register
            value :query, from: :query_json
            value :schema, from: :schema_json
            value :words, from: :words_json
            value :settings, from: :settings_json
            action :command, on: :command
          end
        end
        on(:input) { controller(IDENTIFIER) { target :input } }
        on(:status) { controller(IDENTIFIER) { target :status } }
      end

      option :fields, ActiveModel::Type::Value.new, default: [], doc: "The field schema: a list of hashes."
      option :value, ActiveModel::Type::Value.new, doc: "The query: a hash (Query.query) or its JSON."
      option :name, :string, doc: "The form parameter a hidden input submits the query as, in JSON."
      option :variant, :symbol, default: :basic, doc: "basic (a chip row) or advanced (the condition builder)."
      option :advanced_mode, :symbol, default: :popover, doc: "popover (off a trigger) or inline (in place)."
      option :advanced_align, :symbol, default: :start, doc: "The advanced popover's alignment: start, center or end."
      option :reorderable, :boolean, default: false, doc: "Rows of the builder can be dragged and moved."
      option :show_clear, :boolean, default: false, doc: "A Clear button once the chip row holds a filter."
      option :size, :symbol, default: :default, doc: "default or sm: the controls' rung."
      option :operator_labels, ActiveModel::Type::Value.new, default: {}, doc: "Operator words by value."
      option :path_collapse, :symbol, default: :none, doc: "none, start or middle: how a long path is shortened."
      option :max_path_segments, :integer, default: 3, doc: "How many names a shortened path keeps."
      option :panel_class, :string, doc: "Classes for the builder's panel (its popover when it has one): the cell " \
                                         "widths, [--filter-field-width:9rem] and its siblings."

      validates :variant, inclusion: { in: VARIANTS }
      validates :advanced_mode, inclusion: { in: MODES }
      validates :size, inclusion: { in: SIZES }

      part "reui-filters", "The root: the bar or the builder, the hidden input and the templates",
           states: { "data-variant" => { condition: "always", values: VARIANTS.map(&:to_s) },
                     "data-compact" => "the query holds a rule (Add filter shows its icon only)" }
      part "reui-filters-bar", "The chip row with Add filter and Clear"
      part "reui-filters-toolbar", "The toolbar of chips"
      part "reui-filters-chip", "One rule as a chip: a button group",
           states: { "data-incomplete" => "the rule has no condition yet", "data-rule-id" => "the rule's id" }
      part "reui-filters-segment", "A chip's field, condition or value segment",
           states: { "data-empty" => "the value segment holds no value" }
      part "reui-filters-add", "The Add filter button"
      part "reui-filters-clear", "The Clear button"
      part "reui-filters-panel", "The condition builder",
           states: { "data-mode" => { condition: "always", values: MODES.map(&:to_s) } }
      part "reui-filters-row", "One rule of the builder",
           states: { "data-depth" => "its nesting", "data-drop-edge" => "a drop lands before or after it" }
      part "reui-filters-group", "A nested group's card", states: { "data-drop-into" => "a drop lands in it" }
      part "reui-filters-editor", "A value editor, cloned into its popover when it opens"
      part "reui-filters-status", "The polite live region"
      part "reui-filters-input", "The hidden input carrying the query, with name:"
      part "reui-filters-templates", "The parts the controller clones"

      # The root: the chrome, its hidden input, its live region and the
      # templates the browser adds rules from.
      # @api private
      def call
        parts = []
        parts << element_tag(:input, **element_attributes(:input, { "type" => "hidden", "name" => name,
                                                                     "value" => query_json })) if name.present?
        parts << (advanced? ? advanced_chrome : basic_bar)
        parts << element_tag(:div, "", **element_attributes(:status, { "role" => "status", "aria-live" => "polite" }))
        parts << templates
        element_tag(:div, safe_join(parts), **root_attributes)
      end

      # The root's variant, and data-compact once a rule exists.
      def root_attributes
        attrs = { "data-variant" => variant.to_s, "data-size" => size.to_s }
        attrs["data-compact"] = "" if Query.count(query).positive?
        super(attrs)
      end

      # The query as the controller reads it.
      # @api private
      def query_json = @query_json ||= query.to_json

      # The fields, the option and operator sets, as the controller reads them.
      # @api private
      def schema_json
        @schema_json ||= { fields: fields_tree.map { field_json(_1) }, options: option_sets,
                           operators: operator_sets }.to_json
      end

      # The chrome's words, filled in by the controller.
      # @api private
      def words_json = Schema::LABELS.keys.to_h { [ _1, word(_1, raw: true) ] }.to_json

      # @api private
      def settings_json
        { variant: variant, reorderable: reorderable, pathCollapse: path_collapse.to_s,
          maxPathSegments: max_path_segments, id: stem }.to_json
      end

      private

      def advanced? = variant == :advanced

      def query = @query ||= Query.parse(value || Query.query)

      def stem = @stem ||= poetry_instance_id("reui-filters")

      def fields_tree = @fields_tree ||= Schema.normalize_fields(fields)

      # Every field by its joined path.
      def field_index
        @field_index ||= {}.tap { |index| Schema.each_field(fields_tree) { |field| index[Schema.key(field["path"])] = field } }
      end

      def field_at(path) = field_index[Schema.key(path)]

      # A chrome word, from the locale or the English default.
      def word(key, raw: false, **vars)
        default = Schema::LABELS.fetch(key)
        return t("community.reui_filters.#{key}", default: default) if raw

        t("community.reui_filters.#{key}", default: default, **vars)
      end

      def operator_words
        @operator_words ||= Schema::OPERATOR_LABELS.to_h do |key, english|
          [ key, operator_labels.to_h.transform_keys(&:to_s)[key] ||
                 t("community.reui_filters.operators.#{key}", default: english) ]
        end
      end

      def operators_of(field) = Schema.operators(field, operator_words)

      def operator_of(field, rule) = operators_of(field).find { _1["value"] == rule["operator"].to_s }

      def button_size = size == :sm ? :sm : :default
      def icon_size = size == :sm ? :"icon-sm" : :icon

      # A node's DOM id stem: the filters' id and the rule's.
      def node_stem(node_id) = "#{stem}-n-#{node_id.to_s.parameterize}"

      def icon(name, **attributes) = render(Poetry::Ui::Icon::Component.new(name: name, **attributes))

      # A field's or an option's icon: a Lucide name drawn, markup as given.
      def option_icon(option)
        given = option && option["icon"]
        return if given.blank?

        given.is_a?(Symbol) ? icon(given) : given.to_s.html_safe # rubocop:disable Rails/OutputSafety
      end

      # ----------------------------------------------------------------
      # The chip row.

      def basic_bar
        chips = Query.rules(query).each_with_index.map { |rule, index| chip(rule, index) }
        toolbar = element_tag(:div, safe_join(chips),
                              **element_attributes(:toolbar, { "role" => "toolbar", "aria-orientation" => "horizontal",
                                                               "aria-label" => word(:filters_label),
                                                               "data-size" => size.to_s,
                                                               "data-community--reui-filters-target" => "toolbar" }))
        clear = render(Poetry::Ui::Button::Component.new(
                         variant: :outline, size: button_size, class: css(:clear), hidden: query["rules"].empty? || nil,
                         "data-slot" => "reui-filters-clear", "data-reui-filters-do" => "clear"
                       )) { word(:clear) }
        parts = [ toolbar, builder ]
        parts << clear if show_clear
        element_tag(:div, safe_join(parts), **element_attributes(:bar, { "data-size" => size.to_s }))
      end

      # Add filter: a popover holding the field picker.
      def builder
        render(Poetry::Ui::Popover::Component.new(id: "#{stem}-add", align: :start, label: word(:add_filter),
                                                  content_class: css(:picker_panel))) do |popover|
          popover.with_trigger(variant: :outline, size: button_size, label: word(:add_filter),
                               class: css(size == :sm ? :add_sm : :add),
                               "data-reui-filters-segment" => "builder") do
            safe_join([ icon(:"list-filter-plus"),
                        element_tag(:span, word(:add_filter), "data-slot" => "reui-filters-add-text") ])
          end
          ""
        end
      end

      # One rule as a chip. template: true draws the skeleton the
      # controller clones, its ids holding the token it replaces.
      def chip(rule, index, template: false)
        field = template ? nil : field_at(rule["path"])
        nid = template ? "#{stem}-n-#{Schema::TOKEN}" : node_stem(rule["id"])
        operator = field && operator_of(field, rule)
        takes_value = operator && Schema.arity(operator) != "none"
        attrs = { "data-slot" => "reui-filters-chip", "data-rule-id" => template ? "" : rule["id"],
                  "tabindex" => index.zero? ? "0" : "-1", "aria-label" => template ? "" : chip_name(rule, field, operator),
                  "class" => css(:chip) }
        attrs["data-incomplete"] = "" if !template && rule["operator"].to_s == ""
        segments = [
          element_tag(:div, field_segment(rule, field),
                      class: classnames(css(:segment), css(:field)), "data-slot" => "reui-filters-segment",
                      "data-reui-filters-part" => "field", title: template || !field ? nil : path_text(rule["path"])),
          segment_popover("#{nid}-op", "operator", template || !field ? "" : operator_label(operator, rule),
                          incomplete: !template && rule["operator"].to_s == ""),
          segment_popover("#{nid}-va", "value", takes_value ? value_markup(field, operator, rule["value"]) : "",
                          hidden: template || !takes_value, empty: takes_value && value_empty?(rule["value"]),
                          name: takes_value ? value_text(field, operator, rule["value"]) : nil),
          chip_menu("#{nid}-mn", template ? "" : (field ? field["label"] : rule["path"].join(" ")))
        ]
        render(Poetry::Ui::ButtonGroup::Component.new(**attrs)) { safe_join(segments) }
      end

      # The field segment: its icon slot and its path, filled in by the
      # controller for a rule it adds.
      def field_segment(rule, field)
        safe_join([ element_tag(:span, (field && option_icon(field)) || "", class: "contents", "data-reui-filters-part" => "icon"),
                    element_tag(:span, field ? path_markup(rule["path"]) : "", class: "contents",
                                                                               "data-reui-filters-part" => "path") ])
      end

      # The accessible name of a chip: its whole condition.
      def chip_name(rule, field, operator)
        return word(:remove) unless field

        text = "#{path_text(rule["path"])} #{operator_label(operator, rule)}"
        if operator && Schema.arity(operator) != "none"
          shown = value_empty?(rule["value"]) ? word(:no_value) : value_text(field, operator, rule["value"])
          text = "#{text} #{shown}"
        end
        text = "#{text}, #{word(:incomplete)}" if rule["operator"].to_s == ""
        text
      end

      # A chip segment that opens a popover: the condition or the value.
      # Its panel is empty until the controller clones the editor in.
      def segment_popover(id, part, inner, hidden: false, empty: false, incomplete: false, name: nil)
        render(Poetry::Ui::Popover::Component.new(id: id, align: :start, label: word(:filters_label),
                                                  content_class: css(:editor_panel), hidden: hidden || nil, class: "flex",
                                                  "data-reui-filters-holder" => part)) do |popover|
          popover.with_trigger(compose: true) do |wiring|
            attrs = wiring.transform_keys(&:to_s).merge(
              "type" => "button", "class" => classnames(css(:segment), css(part.to_sym)),
              "data-reui-filters-segment" => part, "data-empty" => (empty ? "" : nil),
              "data-incomplete" => (incomplete ? "" : nil), "aria-label" => name
            ).compact
            element_tag(:button, inner, **attrs)
          end
          ""
        end
      end

      def chip_menu(id, field_label)
        render(Poetry::Ui::DropdownMenu::Component.new(id: id, align: :end, content_class: css(:menu_panel), class: "flex")) do |menu|
          menu.with_trigger(variant: :outline, size: icon_size, class: css(:kebab),
                            label: word(:chip_menu, field: field_label), "data-reui-filters-segment" => "menu") do
            icon(:"ellipsis-vertical")
          end
          menu_item(menu, "duplicate", :copy, word(:duplicate))
          menu_item(menu, "negate", :"arrow-left-right", word(:negate))
          menu_item(menu, "remove", :"trash-2", word(:remove), variant: :destructive)
          ""
        end
      end

      def menu_item(menu, action, glyph, text, **options)
        menu.with_item(**options, "data-reui-filters-do" => action) do
          safe_join([ icon(glyph), element_tag(:span, text, **element_attributes(:menu_label)) ])
        end
      end

      # The keyboard's moves: up, down, to the top and into each group. The
      # controller shows the ones that go somewhere and clones the last for
      # each group when the menu opens.
      def move_items(menu)
        [ [ "move-up", :"arrow-up", word(:move_up) ], [ "move-down", :"arrow-down", word(:move_down) ],
          [ "move-top", :"corner-down-right", word(:move_to_top_level) ],
          [ "move-group", :"corner-down-right", word(:move_to_group, position: 0) ] ].each do |action, glyph, text|
          menu_item(menu, action, glyph, text, hidden: true, "data-disabled" => "", "aria-disabled" => "true")
        end
      end

      # ----------------------------------------------------------------
      # The condition builder.

      def advanced_chrome
        return panel(:inline) if advanced_mode == :inline

        count = Query.count(query)
        render(Poetry::Ui::Popover::Component.new(id: "#{stem}-adv", align: advanced_align,
                                                  label: word(:advanced_filter),
                                                  content_class: classnames(css(:advanced_panel_popover), panel_class),
                                                  "data-reui-filters-holder" => "advanced")) do |popover|
          popover.with_trigger(variant: :outline, size: button_size, "data-reui-filters-segment" => "advanced",
                               label: count.positive? ? "#{word(:advanced_filter)}, #{count_sentence(count)}" : nil) do
            badge = element_tag(:span, count.to_s, **element_attributes(:advanced_trigger_count,
                                                                         { "aria-hidden" => "true",
                                                                           "data-reui-filters-count" => "",
                                                                           "hidden" => (count.zero? || nil) }))
            safe_join([ icon(:"list-filter"), word(:advanced_filter), badge ])
          end
          panel(:popover)
        end
      end

      def count_sentence(count) = count == 1 ? word(:count_one) : word(:count_other, count: count)

      def panel(mode)
        rows = query["rules"].each_with_index.map { |node, index| tree_node(node, index, query) }
        body = element_tag(:div, safe_join(rows), "data-slot" => "reui-filters-body", class: css(:body),
                                                  hidden: rows.empty? || nil, "data-reui-filters-children" => query["id"])
        parts = [ body, empty_state(rows.any?), panel_footer ]
        element_tag(:div, safe_join(parts),
                    **element_attributes(:panel, { "role" => "group", "aria-label" => word(:advanced_filter),
                                                   "aria-description" => count_sentence(Query.count(query)),
                                                   "data-mode" => mode.to_s,
                                                   "class" => classnames(css(:panel), mode == :inline ? panel_class : nil),
                                                   "data-community--reui-filters-target" => "panel" }))
      end

      def empty_state(hidden)
        element_tag(:div, safe_join([
                                      element_tag(:span, icon(:"list-filter"), **element_attributes(:empty_icon, { "aria-hidden" => "true" })),
                                      element_tag(:p, word(:builder_empty), **element_attributes(:empty_title)),
                                      element_tag(:p, word(:builder_empty_hint), **element_attributes(:empty_hint))
                                    ]), **element_attributes(:empty, { "hidden" => (hidden || nil) }))
      end

      def panel_footer
        buttons = [
          footer_button(:plus, word(:add_condition), "add-rule"),
          footer_button(:"folder-plus", word(:add_condition_group), "add-group"),
          render(Poetry::Ui::Button::Component.new(variant: :ghost, size: button_size, class: css(:clear_all),
                                                   hidden: (Query.count(query).zero? || nil),
                                                   "data-reui-filters-do" => "clear")) { word(:clear_all) }
        ]
        element_tag(:div, safe_join(buttons), **element_attributes(:footer, { "data-reui-filters-drop" => query["id"],
                                                                              "data-empty" => (query["rules"].empty? ? "" : nil) }))
      end

      def footer_button(glyph, text, action)
        render(Poetry::Ui::Button::Component.new(variant: :outline, size: button_size, class: css(:footer_button),
                                                 "data-reui-filters-do" => action)) do
          safe_join([ icon(glyph), text ])
        end
      end

      def tree_node(node, index, parent, depth = 1)
        Query.group?(node) ? group_row(node, index, parent, depth) : rule_row(node, index, parent, depth)
      end

      # The combinator cell: Where, the toggle, or the echoed word.
      def combinator_cell(index, parent, group: false)
        element_tag(:div, combinator_inner(index, parent["combinator"]),
                    class: css(group ? :group_combinator : :combinator), "data-reui-filters-part" => "combinator",
                    "data-reui-filters-kind" => [ index, 2 ].min.to_s)
      end

      # Where, the toggle, or the echoed word, by the row's place.
      def combinator_inner(index, combinator)
        word_now = combinator == "or" ? word(:or) : word(:and)
        case index
        when 0 then element_tag(:span, word(:where), **element_attributes(:combinator_text))
        when 1
                  render(Poetry::Ui::Button::Component.new(
                           variant: :outline, size: button_size, class: css(:combinator_toggle),
                           label: word(:combinator_label, word: word_now), title: word(:combinator_label, word: word_now),
                           tabindex: "-1", "data-reui-filters-cell" => "combinator", "data-reui-filters-do" => "combinator"
                         )) { element_tag(:span, word_now, class: "truncate") }
        else element_tag(:span, word_now, **element_attributes(:combinator_text))
        end
      end

      def rule_row(rule, index, parent, depth, template: false)
        field = template ? nil : field_at(rule["path"])
        nid = template ? "#{stem}-n-#{Schema::TOKEN}" : node_stem(rule["id"])
        operator = field && operator_of(field, rule)
        takes_value = operator && Schema.arity(operator) != "none"
        attrs = { "role" => "group", "data-slot" => "reui-filters-row", "data-reui-filters-node" => template ? "" : rule["id"],
                  "data-depth" => depth.to_s,
                  "aria-label" => template ? "" : word(:row_label, condition: "#{path_text(rule["path"])} #{operator_label(operator, rule)}", depth: depth) }
        cells = [
          template ? element_tag(:div, "", class: css(:combinator), "data-reui-filters-part" => "combinator") : combinator_cell(index, parent),
          element_tag(:div, safe_join([
                                        element_tag(:div, cell_popover("#{nid}-fd", "field", field_cell_label(rule, field), title: template ? nil : path_text(rule["path"])),
                                                    class: classnames(css(:cell_box), css(:field_cell))),
                                        element_tag(:div, cell_popover("#{nid}-op", "operator", template || !field ? "" : operator_label(operator, rule), muted: true),
                                                    class: classnames(css(:cell_box), css(:operator_cell)), "data-reui-filters-part" => "operator-box"),
                                        element_tag(:div, template || !takes_value ? value_cell("#{nid}-va", nil, nil, nil, hidden: true) : value_cell("#{nid}-va", rule, field, operator),
                                                    class: classnames(css(:cell_box), css(:value_cell)), "data-reui-filters-part" => "value-box")
                                      ]), class: css(:content_band)),
          element_tag(:div, safe_join([ grip, row_menu("#{nid}-mn", template ? "" : field&.fetch("label", nil).to_s, group: false) ]),
                      class: css(:actions))
        ]
        element_tag(:div, safe_join(cells), **element_attributes(:row, attrs))
      end

      def field_cell_label(rule, field)
        label = safe_join([ element_tag(:span, (field && option_icon(field)) || "", class: "contents", "data-reui-filters-part" => "icon"),
                            element_tag(:span, field ? path_markup(rule["path"]) : "", class: "truncate",
                                                                                       "data-reui-filters-part" => "path") ])
        safe_join([ element_tag(:span, label, **element_attributes(:cell_label)), icon(:"chevron-down") ])
      end

      # A cell of the builder that opens a popover: the field or the condition.
      def cell_popover(id, part, inner, muted: false, title: nil)
        render(Poetry::Ui::Popover::Component.new(id: id, align: :start, label: word(:filters_label),
                                                  content_class: css(part == "field" ? :picker_panel : :editor_panel),
                                                  class: "flex w-full min-w-0", "data-reui-filters-holder" => part)) do |popover|
          popover.with_trigger(variant: :outline, size: button_size, tabindex: "-1", title: title,
                               class: classnames(css(:cell), muted ? "text-muted-foreground" : nil),
                               "data-reui-filters-cell" => part, "data-reui-filters-segment" => part) do
            part == "field" ? inner : safe_join([ element_tag(:span, inner, class: "truncate"), icon(:"chevron-down") ])
          end
          ""
        end
      end

      # The value cell: a box typed into in place, or a popover's button.
      def value_cell(id, rule, field, operator, hidden: false)
        inline = !hidden && Schema.inline_value?(field, operator)
        box = render(Poetry::Ui::Input::Component.new(
                       value: rule && rule["value"].to_s, aria: { label: field ? field["label"] : word(:filters_label) },
                       placeholder: field ? (field["placeholder"] || word(:value_placeholder)) : word(:value_placeholder),
                       class: css(:inline_input), tabindex: "-1", hidden: (inline ? nil : true),
                       inputmode: (field && Schema.type_of(field) == "number" ? "decimal" : nil),
                       "data-reui-filters-cell" => "value", "data-reui-filters-inline" => ""
                     ))
        popover = render(Poetry::Ui::Popover::Component.new(id: id, align: :start, label: word(:filters_label),
                                                            content_class: css(:editor_panel), class: "flex w-full min-w-0",
                                                            hidden: ((hidden || inline) ? true : nil),
                                                            "data-reui-filters-holder" => "value")) do |pop|
          pop.with_trigger(variant: :outline, size: button_size, tabindex: "-1", class: classnames(css(:cell), "h-full"),
                           "data-reui-filters-cell" => "value", "data-reui-filters-segment" => "value",
                           "aria-label" => rule && field ? value_text(field, operator, rule["value"]) : nil,
                           "data-empty" => (rule && value_empty?(rule["value"]) ? "" : nil)) do
            element_tag(:span, rule && field && !inline ? value_markup(field, operator, rule["value"]) : "", **element_attributes(:cell_text))
          end
          ""
        end
        safe_join([ box, popover ])
      end

      def grip
        render(Poetry::Ui::Button::Component.new(
                 variant: :ghost, size: icon_size, label: word(:reorder), class: classnames(css(:grip), css(:action)),
                 tabindex: "-1", hidden: true, "aria-keyshortcuts" => "Alt+ArrowUp Alt+ArrowDown",
                 "aria-description" => word(:reorder_hint), "data-reui-filters-cell" => "drag",
                 "data-reui-filters-grip" => ""
               )) { icon(:"grip-vertical") }
      end

      def row_menu(id, field_label, group:)
        render(Poetry::Ui::DropdownMenu::Component.new(id: id, align: :end, content_class: css(:menu_panel))) do |menu|
          menu.with_trigger(variant: :ghost, size: icon_size, class: css(:action), tabindex: "-1",
                            label: group ? word(:group_menu) : word(:chip_menu, field: field_label),
                            "data-reui-filters-cell" => "menu", "data-reui-filters-segment" => "menu") do
            icon(:"ellipsis-vertical")
          end
          menu_item(menu, "duplicate", :copy, word(:duplicate))
          if group
            menu_item(menu, "ungroup", :ungroup, word(:ungroup))
          else
            menu_item(menu, "negate", :"arrow-left-right", word(:negate))
            menu_item(menu, "wrap", :layers, word(:wrap_in_group))
          end
          move_items(menu) if reorderable
          menu_item(menu, "remove", :"trash-2", group ? word(:remove_group) : word(:remove), variant: :destructive)
          ""
        end
      end

      def group_row(group, index, parent, depth, template: false)
        nid = template ? "#{stem}-n-#{Schema::TOKEN}" : node_stem(group["id"])
        description = group&.fetch("combinator", nil) == "or" ? word(:group_any) : word(:group_all)
        children = template ? [] : group["rules"].each_with_index.map { |node, at| tree_node(node, at, group, depth + 1) }
        empty = element_tag(:p, word(:group_placeholder), **element_attributes(:group_empty, {
                                                                                 "hidden" => (children.any? || nil),
                                                                                 "data-reui-filters-drop" => template ? "" : group["id"],
                                                                                 "data-reui-filters-empty" => ""
                                                                               }))
        add = render(Poetry::Ui::Button::Component.new(variant: :outline, size: button_size, class: css(:group_add),
                                                       label: word(:add_to_group), tabindex: "-1",
                                                       "data-reui-filters-cell" => "add", "data-reui-filters-do" => "add-into")) do
          safe_join([ icon(:plus), word(:add_condition) ])
        end
        card = element_tag(:div, safe_join([
                                             element_tag(:div, "", class: css(:group_header), "data-reui-filters-drop" => template ? "" : group["id"], "data-reui-filters-drop-index" => "0"),
                                             element_tag(:div, safe_join(children + [ empty ]), class: css(:group_children), "data-reui-filters-children" => template ? "" : group["id"]),
                                             element_tag(:div, safe_join([ add, element_tag(:div, safe_join([ grip, row_menu("#{nid}-mn", "", group: true) ]), class: classnames("ms-auto", css(:actions))) ]),
                                                         class: css(:group_footer), "data-reui-filters-drop" => template ? "" : group["id"])
                                           ]), **element_attributes(:group))
        cells = [ template ? element_tag(:div, "", class: css(:group_combinator), "data-reui-filters-part" => "combinator") : combinator_cell(index, parent, group: true), card ]
        element_tag(:div, safe_join(cells), "role" => "group", "class" => css(:group_row), "data-slot" => "reui-filters-row",
                                            "data-reui-filters-node" => template ? "" : group["id"], "data-reui-filters-group" => "",
                                            "data-depth" => depth.to_s, "aria-label" => template ? "" : word(:group_label, description: description, depth: depth))
      end

      # ----------------------------------------------------------------
      # What the controller clones.

      def templates
        list = []
        if advanced?
          list << template_tag("row", rule_row(nil, 0, query, 1, template: true))
          list << template_tag("group", group_row(nil, 0, query, 1, template: true))
        else
          list << template_tag("chip", chip(nil, 1, template: true))
        end
        list << template_tag("combinator:0", combinator_inner(0, "and"))
        list << template_tag("combinator:1", combinator_inner(1, "and"))
        list << template_tag("combinator:2", combinator_inner(2, "and"))
        list << template_tag("separator", separator_icon)
        list << template_tag("ellipsis", element_tag(:span, "...", **element_attributes(:ellipsis, { "aria-hidden" => "true" })))
        list << template_tag("picker", editor_shell("fields", :editor_list, field_picker("#{stem}-pk-#{Schema::TOKEN}")))
        list.concat(editor_templates)
        list.concat(icon_templates)
        element_tag(:div, safe_join(list), **element_attributes(:templates, { "hidden" => true }))
      end

      def template_tag(name, inner)
        element_tag(:template, inner, "data-reui-filters-template" => name)
      end

      # Each distinct icon once, keyed by its digest.
      def icon_key(given)
        return if given.blank?

        markup = given.is_a?(Symbol) ? icon(given).to_s : given.to_s
        key = Digest::MD5.hexdigest(markup)[0, 10]
        icon_markup[key] = markup
        key
      end

      def icon_markup = @icon_markup ||= {}

      def icon_templates
        schema_json
        icon_markup.map do |key, markup|
          element_tag(:template, markup.html_safe, "data-reui-filters-template" => "icon:#{key}") # rubocop:disable Rails/OutputSafety
        end
      end

      # A field as the controller reads it.
      def field_json(field)
        data = { id: field["id"], label: field["label"], icon: icon_key(field["icon"]), type: Schema.type_of(field),
                 path: field["path"], keywords: field["keywords"], count: field["count"], disabled: field["disabled"] }
        if Schema.branch?(field)
          data[:children] = field["fields"].map { field_json(_1) }
          data[:count] ||= field["fields"].size
        else
          data.merge!(leaf_json(field))
        end
        data.compact
      end

      def leaf_json(field)
        { operators: operator_set_key(field), defaultOperator: field["default_operator"]&.to_s,
          placeholder: field["placeholder"], options: option_set_key(field), searchable: field["searchable"],
          pin: field["pin_selected"], sort: field["sort_selected"]&.to_s, editor: field["editor"]&.to_s,
          editorKey: field["editor"] ? Schema.key(field["path"]) : nil, className: field["class_name"],
          display: field["display"]&.to_s, emptyText: field["empty_text"], stackMax: field["stack_max"],
          stackCount: field["stack_count"]&.to_s, stackClass: field["stack_class"], labelsMax: field["labels_max"],
          unit: field["unit"], valueLabels: field["value_labels"]&.transform_keys(&:to_s),
          inline: Schema.inline_value?(field, { "arity" => "one" }), column: field["column"] }
      end

      # Option lists by their content, so fields sharing one share a key.
      def option_set_key(field)
        return unless field["options"]

        list = field["options"].map do |option|
          { value: option["value"].to_s, label: option["label"].to_s, icon: icon_key(option["icon"]),
            description: option["description"], keywords: option["keywords"], exclusive: option["exclusive"],
            disabled: option["disabled"] }.compact
        end
        key = Digest::MD5.hexdigest(list.to_json)[0, 10]
        option_sets[key] ||= list
        unless field["editor"]
          option_rows[key] ||= field["options"].map do |option|
            { value: option["value"].to_s, label: option["label"].to_s, icon: option_icon(option),
              description: option["description"], keywords: option["keywords"], disabled: option["disabled"],
              exclusive: option["exclusive"] }
          end
          option_modes[key] = (option_modes[key] || []) | (Schema.type_of(field) == "multiselect" ? %w[many] : %w[one many])
        end
        key
      end

      def option_sets = @option_sets ||= {}

      # Each option set's rows with their icons drawn, and the modes (one
      # pick, many) a field over it is edited in.
      def option_rows = @option_rows ||= {}
      def option_modes = @option_modes ||= {}

      def operator_set_key(field)
        list = operators_of(field).map { |op| { value: op["value"], label: op["label"], arity: op["arity"], inverse: op["inverse"] }.compact }
        key = Digest::MD5.hexdigest(list.to_json)[0, 10]
        operator_sets[key] ||= list
        key
      end

      def operator_sets = @operator_sets ||= {}
    end
  end
end
