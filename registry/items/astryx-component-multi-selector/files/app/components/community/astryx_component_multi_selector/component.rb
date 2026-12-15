# frozen_string_literal: true

module Community
  module AstryxComponentMultiSelector
    # A field for choosing several values from a list: a trigger showing
    # the choices (a count, the labels or badges; the placeholder while
    # none) that opens a list of rows with checkboxes under it. A click,
    # Enter, Space or an arrow opens it; focus stays on the trigger, which
    # names the highlighted row (aria-activedescendant). The arrows, Home
    # and End move the highlight, Enter, Space or a click toggles a row and
    # keeps the list open, Escape and Tab close it, and a letter jumps to
    # the next row that starts with it. Each opening lists the chosen rows
    # first in their group.
    #
    # Rows are strings or hashes of value:, label:, description: (a second
    # line), icon: (a Lucide name) and disabled:; { type: :divider } draws a
    # rule and { type: :section, title:, options: [...] } a group under a
    # heading. select_all: true adds a first row that chooses every enabled
    # row the search shows, mixed while some are. search: true puts a
    # search field on top that takes focus and filters by label; with
    # create: true a query that names no row offers a Create row. clear:
    # true adds a button that empties the choice. name: posts name[] after
    # a blank name[]. labelled_by: renders the control alone.
    #
    # The label, description, marks, label tooltip and status are the
    # astryx-component-field item's; each row's box is the
    # astryx-component-checkbox-indicator item, the trigger's badges wear
    # the astryx-component-badge restyle, the busy mark is the
    # astryx-component-spinner item and the disabled reason the
    # astryx-component-tooltip restyle.
    #
    # live_status: true is the field's status seam: the field and this box
    # render their status parts in <template>s, and a host's script sets or
    # clears the status by writing the field's status and message values;
    # the glyph then takes the chevron's place in the browser too. Not with
    # labelled_by:.
    #
    # Adapted from Astryx's MultiSelector (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/MultiSelector/ (MultiSelector.tsx, hooks.ts,
    # types.ts) at v0.7.22, the trigger's surface from
    # Field/inputStyles.stylex.ts, the search row from
    # Field/PanelSearchInput.tsx and the states from
    # utils/interactionOverlay.stylex.ts and utils/focusOutline.stylex.ts.
    #
    # @example Columns to show
    #   <%= astryx_component_multi_selector(id: "columns", name: "columns", label: "Columns", placeholder: "Select columns...",
    #                                       options: %w[Name Email Role Status Created]) %>
    #
    # @example A status a host's script sets on the field's root
    #   <%= astryx_component_multi_selector(id: "reviewers", name: "reviewers", label: "Reviewers", live_status: true,
    #                                       options: %w[Ana Ben Chen]) %>
    #
    # @example Countries, searchable, with select all and badges
    #   <%= astryx_component_multi_selector(id: "countries", name: "countries", label: "Countries", search: true,
    #                                       select_all: true, trigger_display: :badges, value: %w[Canada Japan],
    #                                       options: %w[Australia Canada France Japan]) %>
    #
    # @example A trigger that reads the first choice and a count ("Scheduled, +2")
    #   <%= astryx_component_multi_selector(id: "status", name: "status", label: "Status", variant: :secondary,
    #                                       value_format: "%{first}, +%{rest}", value_format_one: "%{first}",
    #                                       options: %w[Scheduled Dispatched Done Cancelled], value: %w[Scheduled Done Cancelled]) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_multi_selector

      SIZES = %i[sm md lg].freeze
      VARIANTS = %i[input secondary ghost].freeze
      STATUSES = %i[error warning success].freeze
      STATUS_VARIANTS = %i[attached detached tooltip].freeze
      DISPLAYS = %i[count labels badges].freeze
      INDICATOR_POSITIONS = %i[start end].freeze
      GLYPHS = { error: :"circle-x", warning: :"triangle-alert", success: :"circle-check" }.freeze
      FIELD = Community::AstryxComponentField::Component::CONTROLLER
      SHOWN_LABELS = 3

      # The original's English, the default of each lookup.
      ENGLISH = {
        placeholder: "Select…", search_placeholder: "Search…", search_label: "Search options",
        empty: "No options", empty_search: "No results found", clear_all: "Clear all %{label}",
        clear_search: "Clear %{label}", select_all: "Select all", partially: "%{label}, partially selected",
        selected: "%{count} selected", overflow: "+%{count}", create: "Create \"%{query}\"", created: "%{label} created",
        result: "%{count} result", results: "%{count} results", cleared: "Selection cleared",
        all_selected: "All selected", selection: "%{count} of %{total} selected", read_only: "Read only",
        error: "Error details", warning: "Warning details", success: "Success details"
      }.freeze

      AGENT_RULES = [
        "options: are strings or hashes { value:, label:, description:, icon:, disabled: }, with { type: :divider } " \
        "and { type: :section, title:, options: [...] } between them; values are unique.",
        "value: is an array of chosen values; name: posts them as name[] after a blank name[], so an empty choice posts [\"\"].",
        "Listen for community--astryx-component-multi-selector:change (detail { value }) to act on a change; a created " \
        "row adds change: { type: \"create\", query }.",
        "create: true needs search: true; trigger_display: is count, labels or badges (max_badges: before +N)."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--astryx-component-multi-selector" do
            register
            value :selection, from: :selection_list
            value :disabled
            value :read_only, from: :read_only_state
            value :search
            value :creatable, from: :creatable?
            value :clearable, from: :clear
            value :loading
            value :default_open
            value :display, from: :display_mode
            value :max_badges
            value :placeholder, from: :placeholder_text
            value :name, from: :post_name
            value :empty_text, from: :empty_text_value
            value :empty_search_text, from: :empty_search_text_value
            value :words, from: :words
            action :morphed, on: "turbo:morph-element"
          end
          controller(FIELD) { target :edge, if: :live_status? }
        end
        on(:status) { controller(FIELD) { target :glyph, if: :live_status? } }
        on(:chevron) { controller(FIELD) { target :rest, if: :live_status? } }
        on(:glyph_template) { controller(FIELD) { target :glyph_template } }
        on :box do
          controller :"community--astryx-component-multi-selector" do
            target :box
            action :press, on: :click
            action :reveal, on: :focusin, if: :disabled_message?
            action :conceal, on: :focusout, if: :disabled_message?
          end
        end
        on :trigger do
          controller :"community--astryx-component-multi-selector" do
            target :trigger
            action :keydown, on: :keydown
            action :keyup, on: :keyup
          end
        end
        on :value_text do
          controller(:"community--astryx-component-multi-selector") { target :value_text }
        end
        on :badges do
          controller(:"community--astryx-component-multi-selector") { target :badges }
        end
        on :badge do
          controller(:"community--astryx-component-multi-selector") { target :badge }
        end
        on :values do
          controller(:"community--astryx-component-multi-selector") { target :values }
        end
        on :clear do
          controller :"community--astryx-component-multi-selector" do
            target :clear
            action :hold, on: :pointerdown
            action :clear, on: :click
          end
        end
        on :panel do
          controller(:"community--astryx-component-multi-selector") { target :panel }
        end
        on :search_field do
          controller(:"community--astryx-component-multi-selector") { action :search_keydown, on: :keydown }
        end
        on :search do
          controller :"community--astryx-component-multi-selector" do
            target :search
            action :filter, on: :input
          end
        end
        on :search_clear do
          controller :"community--astryx-component-multi-selector" do
            target :search_clear
            action :hold, on: :pointerdown
            action :clear_search, on: :click
          end
        end
        on :list do
          controller :"community--astryx-component-multi-selector" do
            target :list
            action :hold, on: :pointerdown
            action :point, on: :pointerover
            action :pick, on: :click
          end
        end
        on :empty do
          controller(:"community--astryx-component-multi-selector") { target :empty }
        end
        on :live do
          controller(:"community--astryx-component-multi-selector") { target :live }
        end
      end

      option :id, :string, required: true,
                           doc: "The trigger's DOM id: the label's for, and the start of every other id the selector renders."
      option :label, :string, doc: "The field's label, always rendered for assistive technology (required without labelled_by:)."
      option :labelled_by, :string, doc: "The id of an element that names the trigger: renders the control alone, with no field."
      option :described_by, :string, doc: "More ids that describe the trigger, after the field's own."
      option :label_hidden, :boolean, default: false, doc: "Keeps the label and the description for assistive technology only."
      option :description, :string, doc: "Help text under the label, above the trigger."
      option :required, :boolean, default: false, doc: "Shows the Required mark and sets aria-required."
      option :optional, :boolean, default: false, doc: "Shows the Optional mark; it wins over required:."
      option :label_tooltip, :string, doc: "Help shown by an info tip after the label."
      option :options, ActiveModel::Type::Value.new, default: [].freeze,
                       doc: "The rows: strings, or hashes of value:, label:, description:, icon: (a Lucide name) and disabled:; " \
                            "{ type: :divider } draws a rule, { type: :section, title:, options: [...] } a group under a heading."
      option :value, ActiveModel::Type::Value.new, default: [].freeze,
                     doc: "The chosen values, in the order they were chosen; the placeholder shows without any."
      option :name, :string, doc: "The form param: name[] after a blank name[], one per chosen value."
      option :placeholder, :string, doc: "The trigger's text while nothing is chosen (\"Select…\")."
      option :trigger_display, :symbol, default: :count,
                                        doc: "count (\"2 selected\"), labels (the first three, then +N) or badges (max_badges:, then +N)."
      option :value_format, :string,
             doc: "The trigger's text once something is chosen, with %{count}, %{labels} (all, joined by a comma), %{first} and " \
                  "%{rest} (the count after the first); for count and labels, not badges. It follows every choice made in the browser."
      option :value_format_one, :string,
             doc: "value_format: for exactly one choice (value_format: \"%{first}, +%{rest}\" with value_format_one: \"%{first}\"); " \
                  "value_format: is used when this is absent."
      option :max_badges, :integer, default: 3, doc: "With trigger_display: :badges, how many badges show before +N."
      option :size, :symbol, default: :md, doc: "The trigger's height: sm 28px, md 32px, lg 36px; the rows follow."
      option :variant, :symbol, default: :input,
                                doc: "input is the bordered field; secondary the neutral fill and ghost no fill, both borderless " \
                                     "and as wide as their content, for toolbars."
      option :start_icon, :symbol, format: :"icon-name", doc: "An icon at the trigger's start, by its Lucide name."
      option :clear, :boolean, default: false, doc: "Shows a button that empties the choice while there is one."
      option :select_all, :boolean, default: false,
                                    doc: "A first row choosing every enabled row the search shows, or none once all are; mixed between."
      option :select_all_label, :string, doc: "The select-all row's label (\"Select all\")."
      option :search, :boolean, default: false,
                                doc: "A search field on top of the list filters the rows by label and takes focus on open."
      option :search_placeholder, :string, doc: "The search field's placeholder (\"Search…\")."
      option :create, :boolean, default: false,
                                doc: "With search:, a query that names no row offers a first row, Create \"<query>\", that adds it."
      option :empty_text, :string, doc: "What the list says with no options (\"No options\")."
      option :empty_search_text, :string, doc: "What the list says when the search matches nothing (\"No results found\")."
      option :loading, :boolean, default: false, doc: "Shows a spinner in the trigger and holds back the empty text."
      option :indicator_position, :symbol, default: :start, doc: "Which edge of each row carries its checkbox: start or end."
      option :default_open, :boolean, default: false, doc: "Opens the list when the page loads, without moving focus."
      option :disabled, :boolean, default: false,
                                  doc: "Dims the selector, which keeps its tab stop, opens nothing and posts no value."
      option :disabled_message, :string, doc: "With disabled:, why: a tooltip above the trigger and its description."
      option :read_only, :boolean, default: false,
                                   doc: "Shows the choice undimmed with no chevron and no list; it still posts."
      option :status, :symbol, doc: "error, warning or success: the trigger's edge and the status message's tint."
      option :status_message, :string, doc: "The status's message."
      option :status_variant, :symbol, default: :attached,
                                       doc: "attached tucks the message under the trigger with a glyph inside it (detached for " \
                                            "secondary and ghost); detached floats it below; tooltip shows only the glyph, a " \
                                            "button that shows the message."

      validates :size, inclusion: { in: SIZES }
      validates :variant, inclusion: { in: VARIANTS }
      option :live_status, :boolean, default: false,
                                     doc: "The status can change in the browser: a host's script writes the field's status and " \
                                          "message values (astryx-component-field's live_status:); not with labelled_by:."

      validates :status, inclusion: { in: STATUSES }, allow_nil: true
      validates :status_variant, inclusion: { in: STATUS_VARIANTS }
      validates :trigger_display, inclusion: { in: DISPLAYS }
      validates :indicator_position, inclusion: { in: INDICATOR_POSITIONS }

      part "astryx-component-multi-selector", "The control: the trigger box, the posted values and the list",
           states: {
             "data-size" => { condition: "always - the trigger's height", values: SIZES.map(&:to_s) },
             "data-variant" => { condition: "always - the trigger's look", values: VARIANTS.map(&:to_s) },
             "data-display" => { condition: "always - what the trigger shows", values: DISPLAYS.map(&:to_s) },
             "data-status" => { condition: "set when status: is", values: STATUSES.map(&:to_s) },
             "data-disabled" => "set when disabled: is",
             "data-read-only" => "set when read_only: is (and disabled: is not)",
             "data-has-value" => "something is chosen (the controller flips it)",
             "data-open" => "the list is open (the controller sets it)"
           }
      part "astryx-component-multi-selector-box", "The trigger's box: the start icon, the trigger, the spinner, the clear button " \
                                                  "and the chevron"
      part "astryx-component-multi-selector-start", "The start icon"
      part "astryx-component-multi-selector-trigger", "The button showing the choice: role=combobox, or a plain button with search:"
      part "astryx-component-multi-selector-value", "The trigger's content: the text and the badges"
      part "astryx-component-multi-selector-value-text", "The placeholder, the count or the labels"
      part "astryx-component-multi-selector-badges", "With trigger_display: :badges, the badges and the +N"
      part "astryx-component-multi-selector-overflow", "The +N after the badges"
      part "astryx-component-multi-selector-badge", "The template the controller copies for each badge"
      part "astryx-component-multi-selector-values", "The hidden fields posting name[]"
      part "astryx-component-multi-selector-clear", "The clear button, shown while something is chosen"
      part "astryx-component-multi-selector-status", "The status glyph, in the chevron's place (a button with the tooltip variant)"
      part "astryx-component-multi-selector-chevron", "The chevron, turned while the list is open"
      part "astryx-component-multi-selector-panel", "The popup, a manual popover the controller places under the trigger",
           states: { "data-open" => "the list is open", "data-closed" => "the list is shut",
                     "data-side" => "below or above the trigger" }
      part "astryx-component-multi-selector-search-row", "With search: the row holding the search field"
      part "astryx-component-multi-selector-search-field", "The search field's box: the magnifier, the input and its clear button"
      part "astryx-component-multi-selector-search-icon", "The search field's magnifier"
      part "astryx-component-multi-selector-search", "The search input, role=combobox"
      part "astryx-component-multi-selector-search-clear", "The button that empties the query, shown while there is one"
      part "astryx-component-multi-selector-scroller", "The list's scrolling box, at most 300px tall"
      part "astryx-component-multi-selector-list", "The listbox, aria-multiselectable"
      part "astryx-component-multi-selector-empty", "The empty text, an option that cannot be chosen"
      part "astryx-component-multi-selector-section", "A group of rows under its heading, hidden while none of its rows match"
      part "astryx-component-multi-selector-heading", "A section's heading"
      part "astryx-component-multi-selector-option", "One row, role=option; aria-selected marks a chosen one",
           states: {
             "data-value" => "a row's value",
             "data-label" => "the text that search and type-to-select match",
             "data-index" => "the row's place in options:, which each opening sorts by after the chosen rows",
             "data-select-all" => "the select-all row",
             "data-create" => "the Create row",
             "data-highlighted" => "the highlighted row (the controller moves it)",
             "data-keyboard" => "the highlight came from a key: the row is ringed",
             "data-disabled" => "disabled: - never highlighted or chosen"
           }
      part "astryx-component-multi-selector-indicator", "A row's checkbox"
      part "astryx-component-multi-selector-option-content", "A row's content: the icon, then the label over the description"
      part "astryx-component-multi-selector-option-icon", "A row's icon"
      part "astryx-component-multi-selector-option-text", "A row's label over its description"
      part "astryx-component-multi-selector-option-label", "A row's label"
      part "astryx-component-multi-selector-option-description", "A row's second line"
      part "astryx-component-multi-selector-row-template", "The row the controller copies for a created value"
      part "astryx-component-multi-selector-live", "The polite live region for result counts and the choice's count"
      part "astryx-component-multi-selector-glyph-template", "With live_status: the status glyph of one status, which the field's " \
                                                             "controller stamps in the chevron's place",
           states: { "data-status" => { condition: "always - the status it holds", values: STATUSES.map(&:to_s) },
                     "data-plain" => "the tooltip variant's glyph for a status with no message" }

      # One selectable option.
      # @api private
      Entry = Struct.new(:value, :label, :description, :icon, :disabled, :index, keyword_init: true)

      # A group of options under a title.
      # @api private
      Section = Struct.new(:title, :entries, keyword_init: true)

      # Checks the name.
      # @api private
      def before_render
        raise ArgumentError, "astryx_component_multi_selector needs label: or labelled_by:" if label.blank? && labelled_by.blank?
      end

      # The field round the control, or the control alone with labelled_by:.
      # @api private
      def call
        return control if alone?

        render(field) { control }
      end

      # Whether the field's status seam is on: never for the control alone.
      # @api private
      def live_status? = live_status && !alone?

      # The control's attributes: its size, look, display, status and states, beside the host's.
      def root_attributes
        attrs = { "data-size" => size.to_s, "data-variant" => variant.to_s, "data-display" => display_mode,
                  "data-status" => status&.to_s }
        attrs["data-disabled"] = "" if disabled
        attrs["data-read-only"] = "" if read_only?
        attrs["data-has-value"] = "" if chosen.any?
        super(attrs.compact)
      end

      # The listbox's id.
      def list_id = "#{id}-listbox"

      # Whether the disabled selector explains itself in a tooltip.
      # @api private
      def disabled_message? = disabled && disabled_message.present?

      # Read only, unless disabled wins.
      # @api private
      def read_only? = read_only && !disabled

      # The read-only flag the controller reads.
      # @api private
      def read_only_state = read_only?

      # Whether a query can offer a Create row.
      # @api private
      def creatable? = create && search

      # The chosen values, for the controller.
      # @api private
      def selection_list = chosen

      # What the trigger shows.
      # @api private
      def display_mode = trigger_display.to_s

      # The param each value posts under, or none when disabled.
      # @api private
      def post_name = name.present? && !disabled ? "#{name}[]" : ""

      # The placeholder the trigger shows while nothing is chosen.
      # @api private
      def placeholder_text = placeholder.presence || say(:placeholder)

      # The text of an empty list.
      # @api private
      def empty_text_value = empty_text.presence || say(:empty)

      # The text of a search that matches nothing.
      # @api private
      def empty_search_text_value = empty_search_text.presence || say(:empty_search)

      # The phrases the controller fills in, with their %{} slots.
      # @api private
      def words
        {
          **format_words,
          selected: say(:selected, count: "%{count}"), overflow: say(:overflow, count: "%{count}"),
          partially: say(:partially, label: select_all_text), create: say(:create, query: "%{query}"),
          created: say(:created, label: "%{label}"), result: say(:result, count: "%{count}"),
          results: say(:results, count: "%{count}"), cleared: say(:cleared), all_selected: say(:all_selected),
          selection: say(:selection, count: "%{count}", total: "%{total}")
        }
      end

      # The value_format: phrases the controller fills in on each choice.
      # @api private
      def format_words
        { value_format: value_format.presence, value_format_one: value_format_one.presence }.compact
      end

      private

      def alone? = labelled_by.present?

      def field
        @field ||= Community::AstryxComponentField::Component.new(
          id:, label:, label_hidden:, description:, required:, optional:, label_tooltip:, disabled:,
          status:, status_message:, status_variant: field_status_variant, live_status: live_status?
        )
      end

      # An attached message needs the bordered trigger: the borderless
      # looks float it.
      def field_status_variant
        return :detached if variant.to_sym != :input && status_variant.to_sym == :attached

        status_variant.to_sym
      end

      def control
        parts = [ disabled_message? ? tooltip_box : box, values, panel, live_region, names ]
        element_tag(:div, safe_join(parts.compact), **root_attributes)
      end

      # The rows, sections and dividers, in the order given.
      def tree
        @tree ||= begin
          index = -1
          Array(options).map do |raw|
            next entry(raw, index += 1) unless raw.respond_to?(:to_h)

            attrs = raw.to_h.symbolize_keys
            case attrs[:type]&.to_sym
            when :divider then :divider
            when :section
              Section.new(title: attrs[:title].presence, entries: Array(attrs[:options]).map { entry(it, index += 1) })
            else entry(attrs, index += 1)
            end
          end
        end
      end

      def entry(raw, index)
        attrs = raw.respond_to?(:to_h) ? raw.to_h.symbolize_keys : { value: raw }
        value = attrs.fetch(:value).to_s
        Entry.new(value:, label: (attrs[:label].presence || value).to_s, description: attrs[:description].presence,
                  icon: attrs[:icon].presence, disabled: attrs[:disabled] ? true : false, index:)
      end

      # Every selectable option, sections flattened.
      def entries
        @entries ||= begin
          list = tree.flat_map do |item|
            case item
            when Section then item.entries
            when Entry then [ item ]
            else []
            end
          end
          raise ArgumentError, "astryx_component_multi_selector options need unique values" unless list.map(&:value).uniq.size == list.size

          list
        end
      end

      def chosen
        @chosen ||= Array(value).map(&:to_s).uniq
      end

      def chosen?(item) = chosen.include?(item.value)

      def label_of(value) = entries.find { it.value == value }&.label || value

      # The box: the start icon, the trigger, the spinner, the clear button
      # and the chevron or status glyph.
      def box(extra = {})
        inner = safe_join([ start_icon_tag, trigger, spinner, clear_button, *end_marks ].compact)
        element_tag(:div, inner, **Poetry::Core::HTML::Attributes.merged(element_attributes(:box), extra).symbolize_keys)
      end

      # A disabled selector with a reason: the box is the trigger of
      # Poetry's tooltip, above it, and the controller hands it the focus
      # of the trigger inside.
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

      # The trigger: a combobox naming the highlighted row; with search: a
      # button named by the label and the choice, the search field being
      # the combobox.
      def trigger
        attrs = control_attributes.merge("type" => "button", "aria-expanded" => "false")
        if read_only?
          attrs.merge!("role" => "combobox", "aria-readonly" => "true")
        else
          attrs.merge!("aria-haspopup" => "listbox", "aria-controls" => list_id)
          attrs["role"] = "combobox" unless search
        end
        if search && !read_only?
          attrs.delete("aria-required")
          attrs["aria-labelledby"] = "#{alone? ? labelled_by : "#{id}-name"} #{id}-value"
        end
        attrs["aria-disabled"] = "true" if disabled
        attrs["aria-busy"] = "true" if loading
        element_tag(:button, display, **element_attributes(:trigger, attrs.compact))
      end

      # The field's wiring (id, description, status, required), or, alone,
      # the id and the element that names it; then described_by:'s ids and
      # the reasons.
      def control_attributes
        attrs = alone? ? { "id" => id, "aria-labelledby" => labelled_by } : field.control_attributes.dup
        attrs["aria-invalid"] = "true" if attrs["aria-invalid"] || status&.to_sym == :error
        attrs["aria-required"] = "true" if required && !optional
        described = [ attrs["aria-describedby"], described_by.presence, ("#{id}-disabled-reason" if disabled_message?),
                      ("#{id}-read-only" if read_only?) ].compact.join(" ")
        attrs["aria-describedby"] = described.presence
        attrs.compact
      end

      # What the trigger shows: the placeholder, the count, the labels or
      # the badges.
      def display
        text = element_tag(:span, display_text, **element_attributes(:value_text, { "hidden" => (true if badges?) }.compact))
        parts = [ text, (badge_row if trigger_display.to_sym == :badges), (badge_template if trigger_display.to_sym == :badges) ]
        element_tag(:span, safe_join(parts.compact), **element_attributes(:value, { "id" => "#{id}-value" }))
      end

      def badges? = trigger_display.to_sym == :badges && chosen.any?

      def display_text
        return placeholder_text if chosen.empty?

        return formatted_text if value_format.present? && trigger_display.to_sym != :badges

        case trigger_display.to_sym
        when :labels
          shown = chosen.first(SHOWN_LABELS).map { label_of(it) }
          rest = chosen.size - shown.size
          (rest.positive? ? shown + [ say(:overflow, count: rest) ] : shown).join(", ")
        else say(:selected, count: chosen.size)
        end
      end

      # value_format: filled for the chosen labels, as the controller does.
      def formatted_text
        labels = chosen.map { label_of(it) }
        phrase = labels.one? && value_format_one.present? ? value_format_one : value_format
        slots = { "count" => labels.size, "labels" => labels.join(", "), "first" => labels.first, "rest" => labels.size - 1 }
        phrase.gsub(/%\{(count|labels|first|rest)\}/) { slots[$1].to_s }
      end

      def badge_row
        shown = chosen.first([ max_badges, 0 ].max)
        rest = chosen.size - shown.size
        overflow = element_tag(:span, say(:overflow, count: rest), "data-slot" => "astryx-component-multi-selector-overflow") if rest.positive?
        element_tag(:span, safe_join([ *shown.map { badge(label_of(it)) }, overflow ].compact),
                    **element_attributes(:badges, { "hidden" => (true unless badges?) }.compact))
      end

      def badge(text)
        render(Poetry::Ui::Badge::Component.new(variant: :secondary)) do
          element_tag(:span, text, class: "astryx-component-badge-label")
        end
      end

      def badge_template
        element_tag(:template, badge(""), **element_attributes(:badge))
      end

      def spinner
        return unless loading

        render(Community::AstryxComponentSpinner::Component.new(size: :sm, "aria-hidden" => "true"))
      end

      def clear_button
        return if disabled || read_only? || !clear

        attrs = element_attributes(:clear, { "type" => "button" }).symbolize_keys
        render(Poetry::Ui::Button::Component.new(variant: :ghost, size: :"icon-xs", label: say(:clear_all, label: label.to_s), **attrs)) do
          render(Poetry::Ui::Icon::Component.new(name: :x))
        end
      end

      # The status glyph in the chevron's place, unless the message floats
      # below with its own; else the chevron, which a read-only selector
      # does not show. With live_status: the chevron stays, hidden while a
      # glyph shows, and each status's glyph waits in a template behind it.
      def end_marks
        glyph = status_glyph(status, status_message) if status && glyph_shown?
        return [ glyph || chevron ] unless live_status?

        [ glyph, (chevron(hidden: glyph.present?) unless read_only?), *glyph_templates ]
      end

      # The message floats below with its own glyph: the trigger shows none.
      def glyph_shown? = alone? || field_status_variant != :detached

      def chevron(hidden: false)
        return if read_only?

        element_tag(:span, render(Poetry::Ui::Icon::Component.new(name: :"chevron-down")),
                    **element_attributes(:chevron, { "aria-hidden" => "true", "hidden" => (true if hidden) }.compact))
      end

      def status_glyph(type, message)
        glyph = render(Poetry::Ui::Icon::Component.new(name: GLYPHS.fetch(type.to_sym)))
        if field_status_variant == :tooltip && message.present?
          return element_tag(:div, status_tip(type, glyph, message), **element_attributes(:status, { "data-status" => type.to_s }))
        end

        element_tag(:span, glyph, **element_attributes(:status, { "data-status" => type.to_s, "aria-hidden" => "true" }))
      end

      def status_tip(type, glyph, message)
        render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, content_class: "astryx-component-tooltip")) do |tip|
          tip.with_trigger(variant: :ghost, size: :"icon-xs", label: say(type.to_sym)) { glyph }
          message
        end
      end

      # With live_status: each status's glyph in a template, for the field's
      # controller to stamp. The tooltip variant's glyph is a button whose
      # tooltip takes the message the controller writes in; beside it, the
      # plain glyph for a status with no message.
      def glyph_templates
        return [] unless glyph_shown?

        STATUSES.flat_map do |type|
          if field_status_variant == :tooltip
            words = element_tag(:span, type.to_s, "data-astryx-component-field-message" => "")
            [ glyph_template(type, status_glyph(type, words)), glyph_template(type, status_glyph(type, nil), plain: true) ]
          else
            [ glyph_template(type, status_glyph(type, nil)) ]
          end
        end
      end

      def glyph_template(type, glyph, plain: false)
        attrs = { "data-status" => type.to_s, "data-plain" => ("" if plain) }.compact
        element_tag(:template, glyph, **element_attributes(:glyph_template, attrs))
      end

      # The posted values: a blank name[] first, so an empty choice still
      # posts, then one per chosen value. A disabled selector posts nothing.
      def values
        return if post_name.blank?

        fields = [ "", *chosen ].map { tag.input(type: "hidden", name: post_name, value: it, autocomplete: "off") }
        element_tag(:span, safe_join(fields), **element_attributes(:values, { "hidden" => true }))
      end

      # The popup: a manual popover the controller shows in the top layer
      # under the trigger, holding the search row and the listbox. A
      # read-only selector has none.
      def panel
        return if read_only?

        attrs = { "id" => "#{id}-panel", "popover" => "manual", "data-closed" => "", "hidden" => true }
        scroller = element_tag(:div, list, **element_attributes(:scroller))
        element_tag(:div, safe_join([ search_row, scroller, row_template ].compact), **element_attributes(:panel, attrs))
      end

      # The search row and the rule under it: a magnifier, the input (the
      # combobox while the list is open) and a button that empties it.
      def search_row
        return unless search

        icon = element_tag(:span, render(Poetry::Ui::Icon::Component.new(name: :search)),
                           **element_attributes(:search_icon, { "aria-hidden" => "true" }))
        parts = safe_join([ icon, search_input, search_clear ])
        row = element_tag(:div, element_tag(:div, parts, **element_attributes(:search_field)), **element_attributes(:search_row))
        safe_join([ row, render(Poetry::Ui::Separator::Component.new) ])
      end

      def search_input
        attrs = {
          "type" => "text", "id" => "#{id}-search", "role" => "combobox", "aria-label" => say(:search_label),
          "aria-autocomplete" => "list", "aria-expanded" => "false", "aria-controls" => list_id,
          "aria-required" => ("true" if required && !optional), "autocomplete" => "off", "spellcheck" => "false",
          "placeholder" => search_placeholder.presence || say(:search_placeholder)
        }
        element_tag(:input, **element_attributes(:search, attrs.compact))
      end

      def search_clear
        attrs = element_attributes(:search_clear, { "type" => "button", "hidden" => true }).symbolize_keys
        render(Poetry::Ui::Button::Component.new(variant: :ghost, size: :"icon-xs",
                                                 label: say(:clear_search, label: say(:search_label)), **attrs)) do
          render(Poetry::Ui::Icon::Component.new(name: :x))
        end
      end

      def list
        attrs = { "id" => list_id, "role" => "listbox", "aria-multiselectable" => "true" }
        attrs.merge!(label.present? ? { "aria-label" => label } : { "aria-labelledby" => labelled_by })
        element_tag(:div, safe_join([ create_row, select_all_row, empty_option, *rows ].compact), **element_attributes(:list, attrs))
      end

      # The empty text: an option that cannot be chosen, shown while no
      # row is, and never while loading.
      def empty_option
        attrs = { "role" => "option", "aria-disabled" => "true", "aria-selected" => "false",
                  "hidden" => (true unless entries.empty? && !loading) }
        element_tag(:div, empty_text_value, **element_attributes(:empty, attrs.compact))
      end

      # The Create row the controller fills with the query: first, no box.
      def create_row
        return unless creatable?

        attrs = { "id" => "#{id}-create", "role" => "option", "aria-selected" => "false", "data-create" => "", "hidden" => true }
        label_span = element_tag(:span, "", **element_attributes(:option_label))
        element_tag(:div, label_span, **element_attributes(:option, attrs))
      end

      def select_all_text = select_all_label.presence || say(:select_all)

      # The select-all row: checked when every enabled row is, mixed (and
      # named so) while some are; hidden while no row shows.
      def select_all_row
        return unless select_all

        enabled = entries.reject(&:disabled)
        picked = enabled.count { chosen?(it) }
        state = if enabled.any? && picked == enabled.size then :checked
        elsif picked.positive? then :indeterminate
        else :unchecked
        end
        attrs = {
          "id" => "#{id}-select-all", "role" => "option", "aria-selected" => (state == :checked).to_s, "data-select-all" => "",
          "data-label" => select_all_text, "data-astryx-indicator-scope" => "",
          "aria-label" => (say(:partially, label: select_all_text) if state == :indeterminate),
          "hidden" => (true if entries.empty?)
        }
        parts = [ indicator(state, false), element_tag(:span, select_all_text, **element_attributes(:option_label)) ]
        parts.reverse! if indicator_position.to_sym == :end
        element_tag(:div, safe_join(parts), **element_attributes(:option, attrs.compact))
      end

      # The rows in the order given, the chosen ones first in each run
      # between dividers and in each section, as the original lists them.
      def rows
        run = []
        flush = lambda do
          out = sorted(run).map { option(it) }
          run = []
          out
        end
        tree.flat_map do |item|
          case item
          when :divider then [ *flush.call, render(Poetry::Ui::Separator::Component.new("aria-hidden" => "true")) ]
          when Section then [ *flush.call, section(item) ]
          else
            run << item
            []
          end
        end + flush.call
      end

      def sorted(items) = items.partition { chosen?(it) }.flatten

      # A group named by its title, the heading hidden from assistive
      # technology so the title is read once.
      def section(item)
        return if item.entries.empty?

        heading = element_tag(:div, item.title, **element_attributes(:heading, { "aria-hidden" => "true" })) if item.title
        attrs = { "role" => "group", "aria-label" => item.title }.compact
        element_tag(:div, safe_join([ heading, *sorted(item.entries).map { option(it) } ].compact), **element_attributes(:section, attrs))
      end

      def option(item)
        selected = chosen?(item)
        attrs = {
          "id" => "#{id}-option-#{item.index}", "role" => "option", "aria-selected" => selected.to_s,
          "data-value" => item.value, "data-label" => item.label, "data-index" => item.index.to_s,
          "aria-disabled" => ("true" if item.disabled), "data-disabled" => ("" if item.disabled),
          "data-astryx-indicator-scope" => ("" unless item.disabled)
        }
        parts = [ indicator(selected ? :checked : :unchecked, item.disabled), option_content(item) ]
        parts.reverse! if indicator_position.to_sym == :end
        element_tag(:div, safe_join(parts), **element_attributes(:option, attrs.compact))
      end

      # A row's checkbox: the original draws the medium box at md and lg.
      def indicator(state, disabled)
        box = render(Community::AstryxComponentCheckboxIndicator::Component.new(state:, size: size.to_sym == :sm ? :sm : :md,
                                                                                 disabled:))
        element_tag(:span, box, **element_attributes(:indicator))
      end

      # The label, with the icon before it and the description under it.
      def option_content(item)
        if item.icon
          icon = element_tag(:span, render(Poetry::Ui::Icon::Component.new(name: item.icon)),
                             **element_attributes(:option_icon, { "aria-hidden" => "true" }))
        end
        words = safe_join([
          element_tag(:span, item.label, **element_attributes(:option_label)),
          (element_tag(:span, item.description, **element_attributes(:option_description)) if item.description)
        ].compact)
        text = element_tag(:span, words, **element_attributes(:option_text))
        element_tag(:span, safe_join([ icon, text ].compact), **element_attributes(:option_content))
      end

      # The row a created value takes: copied by the controller, checked.
      def row_template
        return unless creatable?

        attrs = { "role" => "option", "aria-selected" => "true", "data-value" => "", "data-label" => "", "data-index" => "",
                  "data-astryx-indicator-scope" => "" }
        parts = [ indicator(:checked, false), option_content(Entry.new(label: "")) ]
        parts.reverse! if indicator_position.to_sym == :end
        row = element_tag(:div, safe_join(parts), **element_attributes(:option, attrs))
        element_tag(:template, row, **element_attributes(:row_template))
      end

      def live_region
        element_tag(:span, "", **element_attributes(:live, { "aria-live" => "polite", "aria-atomic" => "true" }))
      end

      # Hidden text the trigger refers to: the label (the searchable
      # trigger's name), the disabled reason, the read-only note.
      def names
        safe_join([
          (content_tag(:span, label, id: "#{id}-name", hidden: true) if search && !alone?),
          (content_tag(:span, disabled_message, id: "#{id}-disabled-reason", hidden: true) if disabled_message?),
          (content_tag(:span, say(:read_only), id: "#{id}-read-only", hidden: true) if read_only?)
        ].compact)
      end

      def say(key, **values)
        t("community.astryx_component_multi_selector.#{key}", default: ENGLISH.fetch(key), **values)
      end
    end
  end
end
