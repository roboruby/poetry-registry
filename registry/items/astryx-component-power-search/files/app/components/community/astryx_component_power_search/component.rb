# frozen_string_literal: true

module Community
  module AstryxComponentPowerSearch
    # A structured filter bar: each filter is a token inside the field that
    # reads its field, operator and value ("Status: is Open", the value in
    # bold), a search input follows the tokens, and the fields open in a
    # list under the field.
    #
    # config: names the fields, each with its operators and the kind of
    # value each operator takes (string, string_list, integer, float, time,
    # date_absolute, date_relative, date_range, enum, enum_list,
    # entity_list or empty). filters: are the filters at load. Focus or a
    # click in the input lists every field; typing filters them by label
    # and aliases and adds "Field operator" rows, value matches
    # ("Title contains "foo"", "Status is Open") and, with
    # content_search_field_key:, a row searching that field for the text.
    # A value typed with no field's name ("progress") lists the complete
    # filters of each operator that sets is_value_only_match_allowed:
    # ("Status is In Progress"), at most three per field and then a "More"
    # row that opens the field's editor on the text.
    # Choosing a field opens the editor under the field: Field and Operator
    # selectors, the value's own editor, then Cancel and Apply (Delete too
    # when a token is edited). A click on a token edits it, its X removes
    # it, Backspace in the empty input removes the last one, and Clear all
    # removes every filter that is not read only.
    #
    # Every change posts the filters as JSON under name:, dispatches
    # community--astryx-component-power-search:change with { filters,
    # changeType, index } and is said politely.
    #
    # A page's script sets the filters after load by writing the control's
    # data-community--astryx-component-power-search-value-value (the posted
    # JSON) or with a button's command "--value"; the tokens and the hidden
    # field follow and nothing is dispatched. It sets the result count with
    # data-community--astryx-component-power-search-result-count-value or the
    # command "--result-count"; the new words are said politely.
    #
    # The label, description, marks and status are the astryx-component-field
    # item's; the tokens are astryx-component-token items; the editor is
    # Poetry's popover in the astryx-component-popover restyle around the
    # selector, text, number, time, date, date range and tokenizer items.
    #
    # Adapted from Astryx's PowerSearch (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/PowerSearch/ (PowerSearch.tsx,
    # PowerSearchEditPopover.tsx, PowerSearchValueEditor.tsx,
    # usePowerSearchSource.ts, valueOnlyMatches.ts, formatTokenValue.ts,
    # relativeDateOptions.ts) at v0.7.22, the field surface from
    # Tokenizer/Tokenizer.tsx.
    #
    # @example Issues filtered by status and title
    #   <%= astryx_component_power_search(
    #         id: "issues", name: "filters", placeholder: "Search by status, title...",
    #         config: { name: "Issues", fields: [
    #           { key: "status", label: "Status", operators: [
    #             { key: "is", i18n_key: "is", value: { type: "enum", values: [{ value: "open", label: "Open" }, { value: "closed", label: "Closed" }] } }] },
    #           { key: "title", label: "Title", operators: [{ key: "contains", i18n_key: "contains", value: { type: "string" } }] }] },
    #         filters: [{ field: "status", operator: "is", value: { type: "enum", value: "open" } }]) %>
    #
    # @example Value matches, and filters and a count set from the page
    #   <%= astryx_component_power_search(
    #         id: "jobs", name: "filters", result_count: 30,
    #         config: { name: "Jobs", fields: [
    #           { key: "status", label: "Status", operators: [
    #             { key: "is", label: "is", is_value_only_match_allowed: true,
    #               value: { type: "enum", values: [{ value: "open", label: "Open" }, { value: "done", label: "Done" }] } }] }] }) %>
    #   <%= poetry_button(variant: :secondary, command: "--value", commandfor: "jobs",
    #                     value: [{ field: "status", operator: "is", value: { type: "enum", value: "open" } }].to_json) { "Open jobs" } %>
    #   <%= poetry_button(variant: :secondary, command: "--result-count", commandfor: "jobs", value: 4) { "Four results" } %>
    class Component < Poetry::Core::Component
      helper :astryx_component_power_search

      SIZES = %i[sm md lg].freeze
      STATUSES = %i[error warning success].freeze
      STATUS_VARIANTS = %i[attached detached tooltip].freeze
      GLYPHS = { error: :"circle-x", warning: :"triangle-alert", success: :"circle-check" }.freeze
      TYPES = %w[empty string string_list integer float time date_absolute date_relative date_range enum enum_list
                 entity_list].freeze
      TYPE_ICONS = { "date_absolute" => "calendar", "date_range" => "calendar", "date_relative" => "calendar",
                     "time" => "clock", "enum" => "menu", "enum_list" => "menu" }.freeze
      RELATIVE = [ [ "d", :day, [ 1, 3, 7, 14, 30 ] ], [ "w", :week, [ 1, 2, 4 ] ], [ "m", :month, [ 1, 3, 6, 12 ] ] ].freeze
      PANEL_CLASS = "astryx-component-popover astryx-component-button astryx-component-popover-padding-0 " \
                    "astryx-component-power-search-panel"

      # The shipped operator words, by key.
      OPERATORS = {
        contains: "contains", not_contains: "does not contain", starts_with: "starts with",
        not_starts_with: "does not start with", ends_with: "ends with", not_ends_with: "does not end with",
        is: "is", is_not: "is not", equals: "is", not_equals: "is not", greater_than: "is greater than",
        less_than: "is less than", greater_than_or_equal: "is greater than or equal to",
        less_than_or_equal: "is less than or equal to", before: "is before", after: "is after", between: "is between",
        is_true: "is true", is_false: "is false", is_any_of: "is any of", is_none_of: "is none of"
      }.freeze

      # The original's English, the default of each lookup.
      ENGLISH = {
        label: "Search", placeholder: "Search…", field: "Field", operator: "Operator", delete: "Delete",
        cancel: "Cancel", apply: "Apply", value: "Value", values: "Values", time: "Time", date: "Date",
        relative_date: "Relative date", entities: "Entities", date_range: "date range",
        search_placeholder: "Search…", enter_value: "Enter value…", add_values: "Add values…",
        enter_number: "Enter number…", select_values: "Select values…", field_operator: "%{field}: %{operator}",
        label_value: "%{label} %{value}", item: "%{count} item", items: "%{count} items",
        result: "%{count} result", results: "%{count} results", all_removed: "All filters removed",
        editable_removed: "Editable filters removed", empty: "No results found", results_label: "Search results",
        clear_all: "Clear all", added: "Added %{label}", removed: "Removed %{label}", error: "Error details",
        warning: "Warning details", success: "Success details",
        day_ago: "%{count} day ago", days_ago: "%{count} days ago", day_from_now: "%{count} day from now",
        days_from_now: "%{count} days from now", week_ago: "%{count} week ago", weeks_ago: "%{count} weeks ago",
        week_from_now: "%{count} week from now", weeks_from_now: "%{count} weeks from now",
        month_ago: "%{count} month ago", months_ago: "%{count} months ago", month_from_now: "%{count} month from now",
        months_from_now: "%{count} months from now",
        value_only_text: "%{field} %{operator} \"%{value}\"", value_only_value: "%{field} %{operator} %{value}",
        value_only_more: "More %{field} matching '%{text}'"
      }.freeze

      AGENT_RULES = [
        "config: { fields: [{ key:, label:, operators: [{ key:, label: | i18n_key:, value: { type:, ... } }] }] } " \
        "describes every field; the browser filters it, so keep it to the fields a person can filter by.",
        "filters: and the posted JSON share one shape: [{ field:, operator:, value: { type:, value: | unixSeconds: }, " \
        "isReadOnly: }]; parse params[name] with JSON.parse on the server.",
        "Listen for community--astryx-component-power-search:change (detail { filters, changeType, index }) to " \
        "refresh results; pass result_count: so the field says how many matched, and after a change in the " \
        "browser write data-community--astryx-component-power-search-result-count-value on the control.",
        "To set the filters from the page, write the posted JSON to " \
        "data-community--astryx-component-power-search-value-value, or press a button with command: \"--value\" " \
        "and commandfor: the id:; no change event follows.",
        "custom and nested value types are not supported: raise them as separate controls."
      ].freeze

      renders_one :end_content, doc: "Content at the field's end, after the result count and before Clear all."

      use_stimulus do
        on :root do
          behavior :popper, side: "bottom", align: "start", side_offset: 4, unless: :inert?
          controller :"community--astryx-component-power-search" do
            register
            value :config, from: :client_config
            value :filters, from: :client_filters
            value :disabled, from: :inert?
            value :max_search_results
            value :max_token_length
            value :placeholder, from: :placeholder_text
            value :words
            action :entered, on: :focusin
            action :left, on: :focusout
            action :removed, on: "community--astryx-component-token:remove"
            action :editor_closed, on: "poetry:popover:closed"
            action :morphed, on: "turbo:morph-element"
          end
        end
        on :box do
          controller(:popper, unless: :inert?) { target :anchor }
          controller :"community--astryx-component-power-search" do
            target :box
            action :hold, on: :mousedown
            action :press, on: :click
            action :reveal, on: :focusin, if: :disabled_message?
            action :conceal, on: :focusout, if: :disabled_message?
          end
        end
        on :input do
          controller :"community--astryx-component-power-search" do
            target :input
            action :command, on: :command
            action :typed, on: :input
            action :keydown, on: :keydown
            action :focused, on: :focus
          end
        end
        on :token do
          controller(:"community--astryx-component-power-search") { action :edit, on: :click }
        end
        on :end do
          controller(:"community--astryx-component-power-search") { target :end }
        end
        on :count do
          controller(:"community--astryx-component-power-search") { target :count }
        end
        on :clear do
          controller :"community--astryx-component-power-search" do
            target :clear
            action :clear_all, on: :click
          end
        end
        on :value do
          controller(:"community--astryx-component-power-search") { target :value }
        end
        on :templates do
          controller(:"community--astryx-component-power-search") { target :templates }
        end
        on :editor do
          controller(:"community--astryx-component-power-search") { target :editor }
        end
        on :menu do
          controller(:popper, unless: :inert?) { target :content }
          controller(:"community--astryx-component-power-search") { target :menu }
        end
        on :list do
          controller :"community--astryx-component-power-search" do
            target :list
            action :hold_row, on: :mousedown
            action :point, on: :pointermove
            action :pick, on: :click
          end
        end
        on :empty do
          controller(:"community--astryx-component-power-search") { target :empty }
        end
      end

      option :id, :string, required: true,
                           doc: "The input's DOM id: the label's for, and the start of every other id the search renders."
      option :config, ActiveModel::Type::Value.new, required: true,
                                                    doc: "{ name:, fields: [...], content_search_field_key: }: each field a " \
                                                         "hash of key:, label: and operators: (key:, label: or i18n_key:, " \
                                                         "value: { type:, ... }), and optionally icon:, description:, " \
                                                         "group:, default_operator:, typeahead_aliases: and " \
                                                         "typeahead_min_query_length:."
      option :filters, ActiveModel::Type::Value.new, default: [].freeze,
                                                     doc: "The filters at load: hashes of field:, operator:, value: " \
                                                          "{ type:, value: } and read_only:."
      option :name, :string, doc: "The form param the filters post under, as one JSON array."
      option :label, :string, doc: "The field's label (\"Search\"), hidden unless label_hidden: false."
      option :label_hidden, :boolean, default: true, doc: "Keeps the label and the description for assistive technology only."
      option :description, :string, doc: "Help text under the label, above the field."
      option :placeholder, :string, doc: "The input's placeholder while no filter shows (\"Search…\")."
      option :start_icon, :symbol, format: :"icon-name", doc: "An icon at the field's start, by its Lucide name."
      option :clear, :boolean, default: true, doc: "Shows a Clear all button at the field's end while a filter shows."
      option :result_count, ActiveModel::Type::Value.new,
                            doc: "How many results the filters match: a number reads \"12 results\", a string shows as is. " \
                                 "A page's script changes it with the control's result-count value or \"--result-count\"."
      option :max_search_results, :integer, default: 10, doc: "The most rows the list shows for a typed query."
      option :max_token_length, :integer, default: 40, doc: "The longest token text before its value is cut."
      option :size, :symbol, default: :md, doc: "The field's height: sm 28px, md 32px, lg 36px; the tokens follow."
      option :read_only, :boolean, default: false, doc: "Shows the filters with no remove, edit or Clear all, and opens nothing."
      option :disabled, :boolean, default: false,
                                  doc: "Dims the field, which keeps its tab stop, posts nothing and opens nothing."
      option :disabled_message, :string, doc: "With disabled:, why: a tooltip above the field and the input's description."
      option :loading, :boolean, default: false, doc: "Shows a spinner named Loading at the field's end and marks the input busy."
      option :status, :symbol, doc: "error, warning or success: the field's edge and the status message's tint."
      option :status_message, :string, doc: "The status's message."
      option :status_variant, :symbol, default: :attached,
                                       doc: "attached tucks the message under the field with a glyph inside it; detached " \
                                            "floats it below; tooltip shows only the glyph, a button that shows the message."
      option :autofocus, :boolean, default: false, doc: "Focuses the input when the page loads."

      validates :size, inclusion: { in: SIZES }
      validates :status, inclusion: { in: STATUSES }, allow_nil: true
      validates :status_variant, inclusion: { in: STATUS_VARIANTS }
      validates :max_search_results, numericality: { greater_than: 0 }
      validates :max_token_length, numericality: { greater_than: 0 }

      part "astryx-component-power-search", "The control: the field box, the posted field, the list and the editor, " \
                                            "inside the field's column",
           states: {
             "data-size" => { condition: "always - the field's height", values: SIZES.map(&:to_s) },
             "data-status" => { condition: "set when status: is", values: STATUSES.map(&:to_s) },
             "data-disabled" => "set when disabled: is",
             "data-read-only" => "set when read_only: is",
             "data-has-value" => "a token shows (the controller flips it)",
             "data-focused" => "focus is inside the field (the controller sets it)",
             "data-open" => "the list is open",
             "data-editing" => "the editor is open"
           }
      part "astryx-component-power-search-box", "The bordered field, role=group named by the label: the start icon, " \
                                                "the tokens, the input and the end lane"
      part "astryx-component-power-search-start", "The start icon"
      part "astryx-component-power-search-token-text", "A token's visible text: its label, then its value in bold"
      part "astryx-component-power-search-token-label", "\"Field: operator\""
      part "astryx-component-power-search-token-value", "The value, in bold"
      part "astryx-component-power-search-input", "The text input, role=combobox"
      part "astryx-component-power-search-end", "The end lane at the first row's end: the spinner, the result " \
                                                "count, the end content, Clear all and the status glyph"
      part "astryx-component-power-search-count", "The result count, said politely when it changes; hidden while there is none"
      part "astryx-component-power-search-end-content", "The host's end content"
      part "astryx-component-power-search-clear", "The Clear all button, shown while a token shows"
      part "astryx-component-power-search-status", "The status glyph (a button with the tooltip variant)"
      part "astryx-component-power-search-value", "The hidden field posting the filters as JSON"
      part "astryx-component-power-search-templates", "The <template>s the browser copies: a token, a list row, " \
                                                      "the row icons and every editor control"
      part "astryx-component-power-search-menu", "The popup, a manual popover placed under the field",
           states: { "data-open" => "the list is open", "data-closed" => "the list is shut" }
      part "astryx-component-power-search-list", "The listbox, named Search results"
      part "astryx-component-power-search-empty", "The no-matches message, an option that cannot be chosen"
      part "astryx-component-power-search-option", "One row, role=option",
           states: { "data-highlighted" => "the keyboard or pointer highlight" }
      part "astryx-component-power-search-item", "A row's content: the icon, then the label over the description"
      part "astryx-component-power-search-editor", "The editor: Poetry's popover, anchored to the whole field"
      part "astryx-component-power-search-editor-frame", "The editor's panel content: the row and the footer"
      part "astryx-component-power-search-editor-row", "The Field, Operator and value cells, side by side, " \
                                                       "stacked in a panel under 400px"
      part "astryx-component-power-search-cell", "One cell of the row",
           states: { "data-cell" => { condition: "always", values: %w[field operator value] } }
      part "astryx-component-power-search-editor-footer", "Delete at the start; Cancel and Apply at the end"

      # One field of the config.
      # @api private
      Field = Struct.new(:key, :label, :description, :icon, :group, :aliases, :min_query, :value_match, :operators,
                         :default_operator, keyword_init: true)
      # One operator of a field: its key, words, value type and that type's settings.
      # @api private
      Operator = Struct.new(:key, :label, :type, :settings, :value_only, keyword_init: true)
      # One filter: its field, operator, value (the posted shape) and lock.
      # @api private
      Filter = Struct.new(:uid, :field, :operator, :value, :read_only, keyword_init: true)

      # Raises on a config the search cannot draw.
      # @api private
      def before_render
        super
        fields
        chosen
      end

      # The field round the control.
      # @api private
      def call
        render(field_wrapper) { control }
      end

      # The control's attributes: its size, status and states, beside the host's.
      def root_attributes
        attrs = { "data-size" => size.to_s, "data-status" => status&.to_s }
        attrs["data-disabled"] = "" if disabled
        attrs["data-read-only"] = "" if read_only
        attrs["data-has-value"] = "" if chosen.any?
        super(attrs.compact)
      end

      # The input's id.
      def input_id = id

      # The listbox's id.
      def list_id = "#{id}-listbox"

      # Whether the field takes no change: disabled or read only.
      # @api private
      def inert? = disabled || read_only

      # Whether the disabled field explains itself in a tooltip.
      # @api private
      def disabled_message? = disabled && disabled_message.present?

      # The placeholder the input shows while no token does.
      # @api private
      def placeholder_text = placeholder.presence || say(:placeholder)

      # What the controller needs of the config: the fields with their
      # operators, value types, choices and words, and the content field.
      # @api private
      def client_config
        {
          fields: fields.map do |field|
            {
              key: field.key, label: field.label, description: field.description, group: field.group,
              icon: field.icon, aliases: field.aliases, minQuery: field.min_query, valueMatch: field.value_match,
              defaultOperator: field.default_operator.key,
              operators: field.operators.map do |op|
                { key: op.key, label: op.label, type: op.type, choices: choices(op), valueOnly: op.value_only }
              end
            }
          end,
          contentField: content_field&.key
        }
      end

      # The filters in the posted shape, each with the id its token carries.
      # @api private
      def client_filters
        chosen.map { |filter| posted(filter).merge("uid" => filter.uid) }
      end

      # The phrases the controller fills in, with their %{} slots.
      # @api private
      def words
        %i[added removed all_removed editable_removed result results field_operator label_value item items date_range
           empty value_only_text value_only_value value_only_more].index_with { |key| say(key, **slots_for(key)) }
      end

      private

      def field_wrapper
        @field_wrapper ||= Community::AstryxComponentField::Component.new(
          id:, label: label.presence || say(:label), label_hidden:, description:, disabled:,
          status:, status_message:, status_variant:
        )
      end

      def control
        parts = [ disabled_message? ? tooltip_box : box, value_field, templates, menu, editor, disabled_reason ]
        element_tag(:div, safe_join(parts.compact), **root_attributes)
      end

      # --- the config ---

      def settings = @settings ||= (config.respond_to?(:to_h) ? config.to_h : {}).deep_transform_keys { it.to_s.underscore.to_sym }

      def fields
        @fields ||= begin
          list = Array(settings[:fields]).map { build_field(it.to_h) }
          raise ArgumentError, "astryx_component_power_search config needs fields:" if list.empty?
          raise ArgumentError, "astryx_component_power_search fields need unique keys" unless list.map(&:key).uniq.size == list.size

          list
        end
      end

      def build_field(raw)
        operators = Array(raw[:operators]).map { build_operator(it.to_h, raw[:key]) }
        raise ArgumentError, "astryx_component_power_search field #{raw[:key]} needs operators:" if operators.empty?

        default = operators.find { it.key == raw[:default_operator].to_s } || operators.first
        Field.new(key: raw.fetch(:key).to_s, label: raw.fetch(:label).to_s, description: raw[:description].presence,
                  icon: raw[:icon].presence&.to_s, group: raw[:group].presence&.to_s,
                  aliases: Array(raw[:typeahead_aliases]).map(&:to_s), min_query: raw[:typeahead_min_query_length]&.to_i,
                  value_match: raw[:is_value_match_allowed] != false, operators:, default_operator: default)
      end

      def build_operator(raw, field_key)
        value = (raw[:value] || {}).to_h
        type = value[:type].to_s
        unless TYPES.include?(type)
          raise ArgumentError, "astryx_component_power_search #{field_key}.#{raw[:key]}: the #{type.inspect} value type " \
                               "is not supported (#{TYPES.join(", ")})"
        end

        Operator.new(key: raw.fetch(:key).to_s, label: operator_label(raw), type:, settings: value,
                     value_only: raw[:is_value_only_match_allowed] == true)
      end

      def operator_label(raw)
        return raw[:label].to_s if raw.key?(:label)

        key = raw[:i18n_key].to_s.split(".").last.to_s.underscore
        say_operator(key.presence || raw[:key].to_s.underscore)
      end

      def say_operator(key)
        t("community.astryx_component_power_search.operator.#{key}", default: OPERATORS.fetch(key.to_sym, key.humanize(capitalize: false)))
      end

      def content_field
        key = settings[:content_search_field_key].presence
        key && fields.find { it.key == key.to_s }
      end

      def field_for(key) = fields.find { it.key == key.to_s }

      # An operator's choices: enum values, relative dates, entities.
      def choices(op)
        case op.type
        when "enum", "enum_list" then Array(op.settings[:values]).map { { value: it[:value].to_s, label: it[:label].to_s } }
        when "date_relative" then relative_options(op)
        when "entity_list" then entities(op).map { { value: it["id"], label: it["label"] } }
        end
      end

      def relative_options(op)
        RELATIVE.flat_map do |letter, unit, amounts|
          amounts.flat_map do |count|
            plural = count == 1 ? unit.to_s : "#{unit}s"
            [ ([ "#{count}#{letter}_ago", say(:"#{plural}_ago", count:) ] unless op.settings[:is_past_allowed] == false),
              ([ "#{count}#{letter}_from_now", say(:"#{plural}_from_now", count:) ] unless op.settings[:is_future_allowed] == false) ]
          end
        end.compact.map { |value, text| { value:, label: text } }
      end

      def entities(op) = Array(op.settings[:entities]).map { entity(it) }

      def entity(raw)
        raw = raw.to_h.transform_keys(&:to_sym)
        { "id" => raw.fetch(:id).to_s, "label" => (raw[:label] || raw[:id]).to_s, "photo" => raw[:photo].presence }.compact
      end

      # --- the filters ---

      def chosen
        @chosen ||= Array(filters).each_with_index.map do |raw, index|
          raw = raw.to_h.deep_transform_keys { it.to_s.underscore.to_sym }
          field = field_for(raw[:field]) || raise(ArgumentError, "astryx_component_power_search: no field #{raw[:field].inspect}")
          op = field.operators.find { it.key == raw[:operator].to_s } ||
               raise(ArgumentError, "astryx_component_power_search: #{field.key} has no operator #{raw[:operator].inspect}")
          Filter.new(uid: "f#{index}", field:, operator: op, value: normalize(raw[:value].to_h, op),
                     read_only: raw[:read_only] == true || raw[:is_read_only] == true)
        end
      end

      # A value in the posted shape (the original's FilterValue).
      def normalize(raw, op)
        type = op.type
        case type
        when "empty" then { "type" => type }
        when "date_absolute" then { "type" => type, "unixSeconds" => (raw[:unix_seconds] || seconds_of(raw[:value])).to_i }
        when "date_range"
          range = raw[:value].to_h
          { "type" => type, "value" => { "start" => range_part(range[:start]), "end" => range_part(range[:end]) } }
        when "string_list", "enum_list" then { "type" => type, "value" => Array(raw[:value]).map(&:to_s) }
        when "entity_list"
          known = entities(op)
          chosen_entities = Array(raw[:value]).map do |item|
            item.is_a?(Hash) ? entity(item) : known.find { it["id"] == item.to_s } || entity(id: item)
          end
          { "type" => type, "value" => chosen_entities }
        when "integer" then { "type" => type, "value" => raw[:value].to_i }
        when "float" then { "type" => type, "value" => raw[:value].to_f }
        else { "type" => type, "value" => raw[:value].to_s }
        end
      end

      def range_part(raw)
        return { "type" => "ABSOLUTE", "unixSeconds" => seconds_of(raw) } unless raw.is_a?(Hash)
        return { "type" => "ABSOLUTE", "unixSeconds" => raw[:unix_seconds].to_i } if raw[:type].to_s.casecmp?("absolute")

        raw.transform_keys { it.to_s.camelize(:lower) }
      end

      def seconds_of(date) = Date.parse(date.to_s).to_time(:utc).to_i

      def posted(filter)
        entry = { "field" => filter.field.key, "operator" => filter.operator.key, "value" => filter.value }
        entry["isReadOnly"] = true if filter.read_only
        entry
      end

      # --- a token's words ---

      # The token's "Field: operator", its value text (nil for none) and
      # its whole text, which names it.
      def token_words(filter)
        field = filter.field
        op = filter.operator
        title = op.label.empty? ? field.label : say(:field_operator, field: field.label, operator: op.label)
        limit = [ max_token_length - field.label.length - op.label.length, 10 ].max
        text = value_text(op, filter.value, limit)
        [ title, text, text.nil? ? title : say(:label_value, label: title, value: text) ]
      end

      def value_text(op, value, limit)
        case value["type"]
        when "string" then cut(value["value"], limit)
        when "integer", "float" then number_text(value["value"])
        when "enum" then cut(choice_label(op, value["value"]), limit)
        when "string_list" then list_text(value["value"], limit)
        when "enum_list" then list_text(value["value"].map { choice_label(op, it) }, limit)
        when "entity_list" then list_text(value["value"].map { it["label"] }, limit)
        when "time" then value["value"]
        when "date_absolute" then cut(date_text(value["unixSeconds"]), limit)
        when "date_relative" then cut(choice_label(op, value["value"]), limit)
        when "date_range" then range_text(value["value"]) || say(:date_range)
        end
      end

      def choice_label(op, key) = Array(choices(op)).find { it[:value] == key.to_s }&.dig(:label) || key.to_s

      def cut(text, limit)
        letters = text.to_s.grapheme_clusters
        letters.size <= limit + 3 ? text.to_s : "#{letters.first(limit).join}..."
      end

      def number_text(number)
        number.is_a?(Float) && number.finite? && number == number.truncate && number.abs < 1e21 ? number.to_i.to_s : number.to_s
      end

      def list_text(labels, limit)
        return if labels.empty?
        return cut(labels.first, limit) if labels.one?
        return say(:items, count: labels.size) if labels.sum { it.grapheme_clusters.size } > limit

        labels.join(", ")
      end

      def date_text(seconds) = Time.at(seconds.to_i).utc.strftime("%b %-d, %Y")

      # The two days of an absolute range, written as the browser's
      # English range format writes them; nil for a part that reads the clock.
      def range_text(range)
        return unless range.values.all? { it["type"] == "ABSOLUTE" }

        from, to = [ range["start"], range["end"] ].map { Time.at(it["unixSeconds"].to_i).utc }
        dash = " – "
        if from.to_date == to.to_date then from.strftime("%b %-d, %Y")
        elsif from.year == to.year && from.month == to.month then "#{from.strftime("%b %-d")}#{dash}#{to.day}, #{to.year}"
        elsif from.year == to.year then "#{from.strftime("%b %-d")}#{dash}#{to.strftime("%b %-d, %Y")}"
        else "#{from.strftime("%b %-d, %Y")}#{dash}#{to.strftime("%b %-d, %Y")}"
        end
      end

      # --- the box ---

      def box(extra = {})
        inner = safe_join([ start_icon_tag, *chosen.map { token(it) }, input_tag, end_lane ].compact)
        attrs = { "role" => "group", "aria-label" => label.presence || say(:label) }
        element_tag(:div, inner, **Poetry::Core::HTML::Attributes.merged(element_attributes(:box, attrs), extra).symbolize_keys)
      end

      # A disabled field with a reason: the box is the trigger of Poetry's
      # tooltip, above it, and the controller hands it the input's focus.
      def tooltip_box
        render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, class: "contents",
                                                  content_class: "astryx-component-tooltip")) do |tooltip|
          tooltip.with_trigger(compose: true) { |wiring| box(trigger_wiring(wiring)) }
          disabled_message
        end
      end

      def trigger_wiring(wiring)
        data = wiring.fetch(:data, {}).transform_keys { "data-#{it.to_s.dasherize}" }
        { "id" => wiring[:id] }.merge(data)
      end

      def start_icon_tag
        return unless start_icon

        element_tag(:span, render(Poetry::Ui::Icon::Component.new(name: start_icon)),
                    **element_attributes(:start, { "aria-hidden" => "true" }))
      end

      # A filter's token: a button named by its whole text that edits it,
      # its X removing it. A read-only filter, or a read-only or disabled
      # field, shows the token alone.
      def token(filter)
        title, text, whole = token_words(filter)
        token_tag(title:, text:, whole:, uid: filter.uid, live: !inert? && !filter.read_only)
      end

      def token_tag(title:, text:, whole:, uid:, live:)
        attrs = { label: whole, label_hidden: true, size:, removable: live, disabled:, data: { filter: uid } }
        if live
          attrs[:data][:action] = stimulus_attributes_for(:token)["data-action"]
          attrs.merge!("aria-haspopup": "dialog", "aria-expanded": "false")
        end
        render(Community::AstryxComponentToken::Component.new(**attrs)) do |token|
          token.with_end_content { token_text(title, text) }
        end
      end

      def token_text(title, text)
        words = [ element_tag(:span, title, **element_attributes(:token_label)),
                  (element_tag(:span, text, **element_attributes(:token_value)) unless text.nil?) ]
        element_tag(:span, safe_join(words.compact), **element_attributes(:token_text, { "aria-hidden" => "true" }))
      end

      def input_tag
        attrs = {
          "type" => "text", "role" => "combobox", "autocomplete" => "off", "autocorrect" => "off", "spellcheck" => "false",
          "enterkeyhint" => "search", "aria-autocomplete" => "list", "aria-expanded" => "false", "aria-controls" => list_id,
          "placeholder" => (chosen.empty? ? placeholder_text : nil), "autofocus" => (true if autofocus),
          "aria-busy" => ("true" if loading)
        }
        attrs.merge!("readonly" => true, "aria-disabled" => ("true" if disabled)) if inert?
        attrs.merge!(field_wrapper.control_attributes)
        attrs["aria-describedby"] = described_by
        element_tag(:input, **element_attributes(:input, attrs.compact))
      end

      def described_by
        [ field_wrapper.control_attributes["aria-describedby"], ("#{id}-disabled-reason" if disabled_message?) ]
          .compact.join(" ").presence
      end

      def end_lane
        parts = [ spinner, count_tag, end_content_tag, clear_button, status_glyph ].compact
        element_tag(:div, safe_join(parts), **element_attributes(:end))
      end

      def spinner
        return unless loading

        render(Community::AstryxComponentSpinner::Component.new(size: :sm))
      end

      # The count, rendered while there is none too (hidden), so a page's
      # script can give it one.
      def count_tag
        text = count_text
        element_tag(:span, text.to_s, **element_attributes(:count, text.nil? ? { "hidden" => true } : {}))
      end

      def count_text
        case result_count
        when nil then nil
        when Integer then say(result_count == 1 ? :result : :results, count: ActiveSupport::NumberHelper.number_to_delimited(result_count))
        else result_count.to_s
        end
      end

      def end_content_tag
        return unless end_content?

        element_tag(:span, end_content, **element_attributes(:end_content))
      end

      def clear_button
        return if inert? || !clear

        attrs = element_attributes(:clear, { "type" => "button" }).symbolize_keys
        render(Poetry::Ui::Button::Component.new(variant: :ghost, size: :"icon-xs", label: say(:clear_all), **attrs)) do
          render(Poetry::Ui::Icon::Component.new(name: :x))
        end
      end

      # The status glyph inside the field: plain beside an attached
      # message, a button that shows the message for the tooltip variant,
      # none for a detached one.
      def status_glyph
        return unless status && status_variant.to_sym != :detached

        glyph = render(Poetry::Ui::Icon::Component.new(name: GLYPHS.fetch(status.to_sym)))
        if status_variant.to_sym == :tooltip && status_message.present?
          return element_tag(:span, status_tip(glyph), **element_attributes(:status, { "data-status" => status.to_s }))
        end

        element_tag(:span, glyph, **element_attributes(:status, { "data-status" => status.to_s, "aria-hidden" => "true" }))
      end

      def status_tip(glyph)
        render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, content_class: "astryx-component-tooltip")) do |tip|
          tip.with_trigger(variant: :ghost, size: :"icon-xs", label: say(status.to_sym)) { glyph }
          status_message
        end
      end

      # The posted filters: one hidden field holding the JSON array. A
      # disabled field posts nothing.
      def value_field
        return if name.blank? || disabled

        attrs = { "type" => "hidden", "name" => name, "value" => chosen.map { posted(it) }.to_json, "autocomplete" => "off" }
        element_tag(:input, **element_attributes(:value, attrs))
      end

      # --- what the browser copies ---

      # The tokens, the list row, each row icon and every editor control,
      # each in a <template>: a token as a person can change it and one
      # locked (a read-only filter's, or any in an inert field), a field's
      # Field selector, a field and operator's Operator selector and empty
      # value editor, and each filter's value editor as it was loaded. An
      # inert field has the locked token alone, for a page's script.
      def templates
        locked = template(:token, "locked", token_tag(title: "%{title}", text: "%{value}", whole: "%{label}", uid: "", live: false))
        return element_tag(:span, locked, **element_attributes(:templates, { "hidden" => true })) if inert?

        list = [ template(:token, "", token_tag(title: "%{title}", text: "%{value}", whole: "%{label}", uid: "", live: true)),
                 locked, template(:row, "", row_content), *icon_templates ]
        fields.each do |field|
          list << template(:field, field.key, field_selector(field))
          field.operators.each do |op|
            list << template(:operator, "#{field.key}:#{op.key}", operator_selector(field, op))
            list << template(:editor, "#{field.key}:#{op.key}", value_editor(op, nil))
          end
        end
        chosen.each { |filter| list << template(:filter, filter.uid, value_editor(filter.operator, filter.value)) }
        element_tag(:span, safe_join(list), **element_attributes(:templates, { "hidden" => true }))
      end

      def template(kind, key, content)
        element_tag(:template, content || "", "data-kind" => kind.to_s, "data-key" => key)
      end

      def icon_templates
        names = fields.flat_map { |field| [ field.icon, *field.operators.map { TYPE_ICONS.fetch(it.type, "search") } ] }
        names.compact.uniq.map { template(:icon, it, render(Poetry::Ui::Icon::Component.new(name: it))) }
      end

      # The list row's content: the icon, then the label over the
      # description, filled in by the browser.
      def row_content
        icon = element_tag(:span, "", **element_attributes(:item_start, { "aria-hidden" => "true" }))
        text = element_tag(:span, safe_join([ element_tag(:span, "", **element_attributes(:item_label)),
                                              element_tag(:span, "", **element_attributes(:item_description)) ]),
                           **element_attributes(:item_text))
        element_tag(:div, element_tag(:span, safe_join([ icon, text ]), **element_attributes(:item)),
                    **element_attributes(:option, { "role" => "option", "aria-selected" => "false" }))
      end

      def field_selector(field)
        options = fields.map { { value: it.key, label: it.label } }
        render(Community::AstryxComponentSelector::Component.new(id: "#{id}-field", label: say(:field), label_hidden: true,
                                                                 options:, value: field.key))
      end

      def operator_selector(field, op)
        options = field.operators.map { { value: it.key, label: it.label } }
        render(Community::AstryxComponentSelector::Component.new(id: "#{id}-operator", label: say(:operator),
                                                                 label_hidden: true, options:, value: op.key))
      end

      # The value's editor for an operator, filled with a value when one is given.
      def value_editor(op, value)
        editor_id = "#{id}-value"
        settings = op.settings
        case op.type
        when "string"
          render(Community::AstryxComponentTextInput::Component.new(id: editor_id, label: say(:value), label_hidden: true,
                                                                    placeholder: say(:enter_value), value: value&.dig("value")))
        when "integer", "float"
          render(Community::AstryxComponentNumberInput::Component.new(
                   id: editor_id, label: say(:value), labelled_by: value_name_id, placeholder: say(:enter_number),
                   value: value&.dig("value"), min: settings[:min_value], max: settings[:max_value], units: settings[:units],
                   integer_only: op.type == "integer"
                 ))
        when "time"
          render(Community::AstryxComponentTimeInput::Component.new(id: editor_id, label: say(:time), label_hidden: true,
                                                                    value: value&.dig("value"), min: settings[:min_value],
                                                                    max: settings[:max_value], entry_error_behavior: :complete))
        when "date_absolute"
          day = value && Time.at(value["unixSeconds"].to_i).utc.to_date.iso8601
          render(Community::AstryxComponentDateInput::Component.new(id: editor_id, label: say(:date), label_hidden: true,
                                                                    value: day))
        when "date_range" then range_editor(editor_id, value)
        when "date_relative" then choice_editor(editor_id, say(:relative_date), op, value)
        when "enum" then choice_editor(editor_id, say(:value), op, value)
        when "enum_list", "string_list", "entity_list" then list_editor(editor_id, op, value)
        end
      end

      def range_editor(editor_id, value)
        parts = value && value["value"]
        range = if parts&.values&.all? { it["type"] == "ABSOLUTE" }
                  parts.transform_values { Time.at(it["unixSeconds"].to_i).utc.to_date.iso8601 }.symbolize_keys
        end
        render(Community::AstryxComponentDateRangeInput::Component.new(id: editor_id, label: say(:date_range),
                                                                       label_hidden: true, value: range, clear: false))
      end

      def choice_editor(editor_id, words, op, value)
        render(Community::AstryxComponentSelector::Component.new(id: editor_id, label: words, label_hidden: true,
                                                                 options: choices(op), value: value&.dig("value")))
      end

      def list_editor(editor_id, op, value)
        chosen_values = Array(value&.dig("value"))
        options = case op.type
        when "enum_list"
                    { label: say(:values), placeholder: say(:select_values), entries_on_focus: true,
                      items: choices(op).map { { id: it[:value], label: it[:label] } }, value: chosen_values,
                      max_menu_items: [ choices(op).size, 1 ].max }
        when "string_list"
                    { label: say(:values), placeholder: say(:add_values), create: true,
                      value: chosen_values.map { { id: it, label: it } } }
        else
                    { label: say(:entities), placeholder: say(:search_placeholder),
                      items: entities(op).map { { id: it["id"], label: it["label"] } },
                      value: chosen_values.map { { id: it["id"], label: it["label"] } } }
        end
        render(Community::AstryxComponentTokenizer::Component.new(id: editor_id, label_hidden: true, **options))
      end

      def value_name_id = "#{id}-value-name"

      # --- the list ---

      # The list: a manual popover the controller shows in the top layer,
      # placed under the field by Poetry's popper.
      def menu
        return if inert?

        attrs = { "id" => "#{id}-menu", "popover" => "manual", "data-closed" => "", "hidden" => true }
        element_tag(:div, list, **element_attributes(:menu, attrs))
      end

      def list
        attrs = { "id" => list_id, "role" => "listbox", "aria-label" => say(:results_label) }
        empty = element_tag(:div, say(:empty), **element_attributes(:empty, { "role" => "option", "aria-disabled" => "true",
                                                                              "aria-selected" => "false", "hidden" => true }))
        element_tag(:div, empty, **element_attributes(:list, attrs))
      end

      # --- the editor ---

      # The editor: Poetry's popover, its trigger hidden and its anchor
      # laid over the whole field, so the panel opens under the field at
      # its width.
      def editor
        return if inert?

        popover = Poetry::Ui::Popover::Component.new(side: :bottom, align: :start, side_offset: 4, label: say(:label),
                                                     content_class: PANEL_CLASS)
        panel = render(popover) do |part|
          part.with_anchor { "" }
          part.with_trigger(variant: :ghost, size: :sm, hidden: true, tabindex: "-1") { say(:label) }
          editor_frame
        end
        element_tag(:div, panel, **element_attributes(:editor))
      end

      def editor_frame
        cells = %w[field operator value].map { element_tag(:div, "", **element_attributes(:cell, { "data-cell" => it })) }
        row = element_tag(:div, safe_join(cells), **element_attributes(:editor_row))
        name_tag = content_tag(:span, say(:value), id: value_name_id, hidden: true)
        element_tag(:div, safe_join([ name_tag, element_tag(:div, row, **element_attributes(:editor_body)), footer ]),
                    **element_attributes(:editor_frame))
      end

      def footer
        delete = command_button(:delete, :ghost, hidden: true)
        ends = element_tag(:div, safe_join([ command_button(:cancel, :ghost), command_button(:apply, :default, disabled: true) ]),
                           **element_attributes(:editor_actions))
        element_tag(:div, safe_join([ element_tag(:div, delete, **element_attributes(:editor_start)), ends ]),
                    **element_attributes(:editor_footer))
      end

      def command_button(command, variant, **extra)
        render(Poetry::Ui::Button::Component.new(variant:, size: :sm, type: "button",
                                                 "data-astryx-component-power-search-command": command.to_s, **extra)) do
          say(command)
        end
      end

      def disabled_reason
        return unless disabled_message?

        content_tag(:span, disabled_message, id: "#{id}-disabled-reason", hidden: true)
      end

      def slots_for(key)
        case key
        when :added, :removed then { label: "%{label}" }
        when :result, :results, :item, :items then { count: "%{count}" }
        when :field_operator then { field: "%{field}", operator: "%{operator}" }
        when :label_value then { label: "%{label}", value: "%{value}" }
        when :value_only_text, :value_only_value then { field: "%{field}", operator: "%{operator}", value: "%{value}" }
        when :value_only_more then { field: "%{field}", text: "%{text}" }
        else {}
        end
      end

      def say(key, **values)
        t("community.astryx_component_power_search.#{key}", default: ENGLISH.fetch(key), **values)
      end
    end
  end
end
