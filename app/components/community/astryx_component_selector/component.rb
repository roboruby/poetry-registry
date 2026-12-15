# frozen_string_literal: true

module Community
  module AstryxComponentSelector
    # A field for choosing one value from a list: a trigger showing the
    # chosen option (or a placeholder) that opens the list. Opened by a
    # click or by Enter, Space or an arrow, the list lies over the trigger
    # with the chosen row (else the first) on the trigger's line, like a
    # native select; focus stays on the trigger, which names the
    # highlighted row (aria-activedescendant). The arrows, Home and End
    # move the highlight, Enter, Space or a click chooses, Escape and Tab
    # close, and a letter jumps to the next row that starts with it (with
    # the list shut it chooses that row). The chosen row is medium weight
    # with a check; a highlight set by a key is ringed.
    #
    # Rows are strings or hashes of value:, label:, description: (a second
    # line), icon: (a Lucide name, or markup such as a status dot or an
    # avatar; shown in the trigger too once chosen, unless value_icon:
    # false keeps it to the row), value_content: (what the trigger shows
    # in place of the icon and label once the row is chosen, text or
    # markup), row_content: (markup in place of the row's label,
    # description and end content), layout: (:stacked puts the
    # description under the label, :inline beside it), end_content: (text
    # at the row's end) and disabled:;
    # { type: :divider } draws a rule and { type: :section, title:,
    # options: [...] } a group under a heading. value_layout: :stacked or
    # :inline shows the chosen row's description in the trigger too, under
    # or beside its label. With search: true
    # the list opens under the trigger with a search field on top that
    # takes focus and filters by label; a printable key on the trigger
    # opens it with that key typed. clear: true adds a button that empties
    # the value, and Delete or Backspace on the shut trigger does too.
    # name: posts the value from a hidden field. A host sets the value from
    # outside with a button's command "--value" (commandfor the selector's
    # id:) or by writing the value attribute, with no change event.
    # live_status: true is the field's status seam: the field and this box
    # render their status parts in <template>s, and a host's script sets
    # or clears the status by writing the field's status and message
    # values; the glyph then takes the chevron's place in the browser too.
    #
    # The label, description, marks, label tooltip and status are the
    # astryx-component-field item's; the selection mark is the
    # astryx-component-check-indicator item, the busy mark the
    # astryx-component-spinner item.
    #
    # Adapted from Astryx's Selector and SelectorOption (MIT, Copyright (c)
    # 2026 Meta Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Selector/ (Selector.tsx, SelectorOption.tsx,
    # hooks.ts, types.ts, utils.ts) at v0.7.22, the trigger's surface from
    # Field/inputStyles.stylex.ts, the search row from
    # Field/PanelSearchInput.tsx and the states from
    # utils/interactionOverlay.stylex.ts and utils/focusOutline.stylex.ts.
    #
    # @example A fruit picker
    #   <%= astryx_component_selector(id: "fruit", name: "fruit", label: "Fruit", placeholder: "Select a fruit...",
    #                                 options: %w[Apple Banana Orange Mango Pineapple]) %>
    #
    # @example Offices in sections, searchable
    #   <%= astryx_component_selector(id: "office", label: "Office", search: true,
    #                                 options: [{ type: :section, title: "Europe", options: [{ value: "ldn", label: "London" }] }]) %>
    #
    # @example The chosen row's description in the trigger, under its label
    #   <%= astryx_component_selector(id: "visibility", label: "Visibility", value: "private", value_layout: :stacked,
    #                                 options: [{ value: "private", label: "Private", icon: :lock, description: "Members only." },
    #                                           { value: "public", label: "Public", icon: :globe, description: "Anyone can join." }]) %>
    #
    # @example Rows with the description beside the label, and a count at the end
    #   <%= astryx_component_selector(id: "folder", label: "Folder",
    #                                 options: [{ value: "inbox", label: "Inbox", description: "Mail", layout: :inline, end_content: "12" }]) %>
    #
    # @example Badges as the rows and as the trigger's value (a status dot or an
    #   avatar the host renders goes in icon: the same way)
    #   <% high = poetry_badge(variant: :destructive) { "High" } %>
    #   <% low = poetry_badge(variant: :secondary) { "Low" } %>
    #   <%= astryx_component_selector(id: "priority", label: "Priority", value: "high",
    #                                 options: [{ value: "high", label: "High", row_content: high, value_content: high },
    #                                           { value: "low", label: "Low", row_content: low, value_content: low }]) %>
    #
    # @example A filter chip whose trigger reads the whole clause once set
    #   <%= astryx_component_selector(id: "priority-filter", label: "Priority filter", label_hidden: true, placeholder: "Priority",
    #                                 size: :sm, clear: true,
    #                                 options: [{ value: "high", label: "High", value_content: "Priority is High" },
    #                                           { value: "low", label: "Low", value_content: "Priority is Low" }]) %>
    #
    # @example A button that chooses Mango from outside
    #   <%= astryx_component_selector(id: "fruit", name: "fruit", label: "Fruit", options: %w[Apple Mango]) %>
    #   <%= poetry_button(variant: :secondary, command: "--value", commandfor: "fruit", value: "Mango") { "Choose Mango" } %>
    class Component < Poetry::Core::Component
      helper :astryx_component_selector

      FIELD = Community::AstryxComponentField::Component::CONTROLLER
      SIZES = %i[sm md lg].freeze
      VARIANTS = %i[input secondary ghost].freeze
      STATUSES = %i[error warning success].freeze
      STATUS_VARIANTS = %i[attached detached tooltip].freeze
      PLACEMENTS = %i[below above].freeze
      INDICATOR_POSITIONS = %i[start end].freeze
      VALUE_LAYOUTS = %i[label stacked inline].freeze
      ROW_LAYOUTS = %i[stacked inline].freeze
      GLYPHS = { error: :"circle-x", warning: :"triangle-alert", success: :"circle-check" }.freeze

      # The original's English, the default of each lookup.
      ENGLISH = {
        placeholder: "Select…", search_placeholder: "Search…", search_label: "Search options",
        empty: "No options", empty_search: "No results found", clear: "Clear %{label}",
        result: "%{count} result", results: "%{count} results", read_only: "Read only",
        error: "Error details", warning: "Warning details", success: "Success details"
      }.freeze

      AGENT_RULES = [
        "options: are strings or hashes { value:, label:, description:, icon:, value_icon:, value_content:, row_content:, layout:, " \
        "end_content:, disabled: }, " \
        "with { type: :divider } and { type: :section, title:, options: [...] } between them; values are unique. " \
        "value_icon: false keeps a row's icon off the trigger when that option is chosen.",
        "icon: is a Lucide name or markup the host rendered (a status dot, an xsm avatar with tooltip: false, a badge); " \
        "markup is decorative: no ids, no tab stops.",
        "value_content: on an option is what the trigger shows once it is chosen (\"Priority is High\", or a badge), " \
        "in place of its icon and label; row_content: replaces the row's label, description and end content. " \
        "label: still drives search, type-to-select and the change event.",
        "value_layout: :stacked shows the chosen row's icon, label and description in the trigger (one line taller); " \
        ":inline puts the description beside the label; :label (the default) shows the icon and label only.",
        "value: is the chosen option's value and name: posts it from a hidden field; a disabled selector posts nothing.",
        "Listen for community--astryx-component-selector:change (detail { value, label }) to act on a choice; set the value from " \
        "outside with a button's command \"--value\" (commandfor the id:) or the value attribute, which dispatch nothing.",
        "variant: :ghost or :secondary is the borderless toolbar trigger; pass label_hidden: true beside other toolbar buttons."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--astryx-component-selector" do
            register
            value :disabled
            value :read_only, from: :read_only_state
            value :search
            value :clearable, from: :clear
            value :loading
            value :placement, from: :placement_mode
            value :default_open
            value :placeholder, from: :placeholder_text
            value :empty_text, from: :empty_text_value
            value :empty_search_text, from: :empty_search_text_value
            value :result_text, from: :result_text
            value :results_text, from: :results_text
            value :value, from: :chosen_value
            action :morphed, on: "turbo:morph-element"
          end
          controller(FIELD) { target :edge, if: :live_status }
        end
        on(:status) { controller(FIELD) { target :glyph, if: :live_status } }
        on(:chevron) { controller(FIELD) { target :rest, if: :live_status } }
        on(:glyph_template) { controller(FIELD) { target :glyph_template } }
        on :box do
          controller :"community--astryx-component-selector" do
            target :box
            action :press, on: :click
            action :reveal, on: :focusin, if: :disabled_message?
            action :conceal, on: :focusout, if: :disabled_message?
          end
        end
        on :trigger do
          controller :"community--astryx-component-selector" do
            target :trigger
            action :keydown, on: :keydown
            action :keyup, on: :keyup
            action :command, on: :command
          end
        end
        on :value_icon do
          controller(:"community--astryx-component-selector") { target :value_icon }
        end
        on :value_text do
          controller(:"community--astryx-component-selector") { target :value_text }
        end
        on :value_label do
          controller(:"community--astryx-component-selector") { target :value_label }
        end
        on :value_description do
          controller(:"community--astryx-component-selector") { target :value_description }
        end
        on :value_content do
          controller(:"community--astryx-component-selector") { target :value_content }
        end
        on :value do
          controller(:"community--astryx-component-selector") { target :value }
        end
        on :clear do
          controller :"community--astryx-component-selector" do
            target :clear
            action :hold, on: :pointerdown
            action :clear, on: :click
          end
        end
        on :panel do
          controller(:"community--astryx-component-selector") { target :panel }
        end
        on :search_field do
          controller(:"community--astryx-component-selector") { action :search_keydown, on: :keydown }
        end
        on :search do
          controller :"community--astryx-component-selector" do
            target :search
            action :filter, on: :input
          end
        end
        on :search_clear do
          controller :"community--astryx-component-selector" do
            target :search_clear
            action :hold, on: :pointerdown
            action :clear_search, on: :click
          end
        end
        on :list do
          controller :"community--astryx-component-selector" do
            target :list
            action :hold, on: :pointerdown
            action :point, on: :pointerover
            action :pick, on: :click
          end
        end
        on :empty do
          controller(:"community--astryx-component-selector") { target :empty }
        end
        on :live do
          controller(:"community--astryx-component-selector") { target :live }
        end
      end

      option :id, :string, required: true,
                           doc: "The trigger's DOM id: the label's for, and the start of every other id the selector renders."
      option :label, :string, required: true, doc: "The field's label, always rendered for assistive technology."
      option :label_hidden, :boolean, default: false, doc: "Keeps the label and the description for assistive technology only."
      option :description, :string, doc: "Help text under the label, above the trigger."
      option :required, :boolean, default: false, doc: "Shows the Required mark and sets aria-required."
      option :optional, :boolean, default: false, doc: "Shows the Optional mark; it wins over required:."
      option :label_tooltip, :string, doc: "Help shown by an info tip after the label."
      option :options, ActiveModel::Type::Value.new, default: [].freeze,
                       doc: "The rows: strings, or hashes of value:, label:, description:, icon: (a Lucide name, or markup " \
                            "such as a status dot or an avatar), value_icon: (false keeps the icon in the row only), " \
                            "value_content: (what the trigger shows once the row is chosen, text or markup), row_content: " \
                            "(markup in place of the row's label, description and end content), layout: " \
                            "(stacked or inline), end_content: (text at the row's end) and disabled:; { type: :divider } " \
                            "draws a rule, { type: :section, title:, options: [...] } a group under a heading."
      option :value, :string, doc: "The chosen option's value; the placeholder shows without it."
      option :value_layout, :symbol, default: :label,
                                     doc: "What the trigger shows of the chosen row: label (its icon and label), stacked (the " \
                                          "description under the label, one line taller) or inline (the description beside it)."
      option :name, :string, doc: "The form param the value posts under, from a hidden field."
      option :placeholder, :string, doc: "The trigger's text while nothing is chosen (\"Select…\")."
      option :size, :symbol, default: :md, doc: "The trigger's height: sm 28px, md 32px, lg 36px; the rows follow."
      option :variant, :symbol, default: :input,
                                doc: "input is the bordered field; secondary the neutral fill and ghost no fill, both borderless " \
                                     "and as wide as their content, for toolbars."
      option :start_icon, :symbol, format: :"icon-name",
                                   doc: "An icon at the trigger's start, by its Lucide name; it replaces the chosen option's icon."
      option :clear, :boolean, default: false, doc: "Shows a button that empties the value while one is chosen."
      option :search, :boolean, default: false,
                                doc: "A search field on top of the list filters the rows by label; the list opens under the trigger."
      option :search_placeholder, :string, doc: "The search field's placeholder (\"Search…\")."
      option :empty_text, :string, doc: "What the list says with no options (\"No options\")."
      option :empty_search_text, :string, doc: "What the list says when the search matches nothing (\"No results found\")."
      option :loading, :boolean, default: false, doc: "Shows a spinner in the trigger and holds back the empty text."
      option :placement, :symbol, doc: "below or above: opens the list beside the trigger instead of over it."
      option :indicator_position, :symbol, default: :end, doc: "Which end of the chosen row carries its check: start or end."
      option :default_open, :boolean, default: false, doc: "Opens the list when the page loads, without moving focus."
      option :disabled, :boolean, default: false,
                                  doc: "Dims the selector, which keeps its tab stop, opens nothing and posts no value."
      option :disabled_message, :string, doc: "With disabled:, why: a tooltip above the trigger and its description."
      option :read_only, :boolean, default: false,
                                   doc: "Shows the value undimmed with no chevron and no list; it still posts."
      option :status, :symbol, doc: "error, warning or success: the trigger's edge and the status message's tint."
      option :status_message, :string, doc: "The status's message."
      option :status_variant, :symbol, default: :attached,
                                       doc: "attached tucks the message under the trigger with a glyph inside it (detached for " \
                                            "secondary and ghost); detached floats it below; tooltip shows only the glyph, a " \
                                            "button that shows the message."
      option :live_status, :boolean, default: false,
                                     doc: "The status can change in the browser: a host's script writes the field's status and " \
                                          "message values (astryx-component-field's live_status:)."

      validates :size, inclusion: { in: SIZES }
      validates :variant, inclusion: { in: VARIANTS }
      validates :status, inclusion: { in: STATUSES }, allow_nil: true
      validates :status_variant, inclusion: { in: STATUS_VARIANTS }
      validates :placement, inclusion: { in: PLACEMENTS }, allow_nil: true
      validates :indicator_position, inclusion: { in: INDICATOR_POSITIONS }
      validates :value_layout, inclusion: { in: VALUE_LAYOUTS }

      part "astryx-component-selector", "The control: the trigger box, the hidden value and the list, inside the field's column",
           states: {
             "data-size" => { condition: "always - the trigger's height", values: SIZES.map(&:to_s) },
             "data-variant" => { condition: "always - the trigger's look", values: VARIANTS.map(&:to_s) },
             "data-value-layout" => { condition: "always - what the trigger shows of the chosen row",
                                      values: VALUE_LAYOUTS.map(&:to_s) },
             "data-status" => { condition: "set when status: is", values: STATUSES.map(&:to_s) },
             "data-disabled" => "set when disabled: is",
             "data-read-only" => "set when read_only: is (and disabled: is not)",
             "data-has-value" => "an option is chosen (the controller flips it)",
             "data-open" => "the list is open (the controller sets it)"
           }
      part "astryx-component-selector-box", "The trigger's box: the start icon, the trigger, the spinner, the clear button and the chevron"
      part "astryx-component-selector-start", "The start icon"
      part "astryx-component-selector-trigger", "The button showing the value: role=combobox, or a plain button with search:"
      part "astryx-component-selector-value-icon", "The chosen option's icon in the trigger: a copy of its row's icon, " \
                                                   "Lucide or markup"
      part "astryx-component-selector-value-text", "The chosen option's label, or the placeholder; with value_layout: stacked " \
                                                   "or inline, the label and description parts"
      part "astryx-component-selector-value-label", "With value_layout: stacked or inline, or when an option has value_content:, " \
                                                    "the chosen option's label, or the placeholder; hidden while a value_content: shows"
      part "astryx-component-selector-value-description", "With value_layout: stacked or inline, the chosen option's description, " \
                                                          "hidden while it has none"
      part "astryx-component-selector-value-content", "When an option has value_content:, the chosen option's value_content:, " \
                                                      "copied from its row's template on each choice; hidden while the label shows"
      part "astryx-component-selector-value", "The hidden field posting the value under name:"
      part "astryx-component-selector-clear", "The clear button, shown while an option is chosen"
      part "astryx-component-selector-status", "The status glyph, in the chevron's place (a button with the tooltip variant)"
      part "astryx-component-selector-chevron", "The chevron, turned while the list is open"
      part "astryx-component-selector-panel", "The popup, a manual popover the controller places",
           states: { "data-open" => "the list is open", "data-closed" => "the list is shut",
                     "data-side" => "below or above the trigger, without the overlay" }
      part "astryx-component-selector-search-row", "With search: the row holding the search field"
      part "astryx-component-selector-search-field", "The search field's box: the magnifier, the input and its clear button"
      part "astryx-component-selector-search-icon", "The search field's magnifier"
      part "astryx-component-selector-search", "The search input, role=combobox"
      part "astryx-component-selector-search-clear", "The button that empties the query, shown while there is one"
      part "astryx-component-selector-list", "The listbox"
      part "astryx-component-selector-empty", "The empty text, an option that cannot be chosen"
      part "astryx-component-selector-section", "A group of rows under its heading, hidden while none of its rows match"
      part "astryx-component-selector-heading", "A section's heading"
      part "astryx-component-selector-option", "One row, role=option; aria-selected marks the chosen one",
           states: {
             "data-value" => "always - the option's value",
             "data-label" => "always - the text that search and type-to-select match",
             "data-highlighted" => "the highlighted row (the controller moves it)",
             "data-keyboard" => "the highlight came from a key: the row is ringed",
             "data-disabled" => "disabled: - never highlighted or chosen",
             "data-value-icon" => "false when value_icon: false - the trigger shows no icon for this row"
           }
      part "astryx-component-selector-option-content",
           "A row's content: the icon, then the label over (or beside) the description, then the end content",
           states: { "data-layout" => { condition: "always - the row's layout:", values: ROW_LAYOUTS.map(&:to_s) } }
      part "astryx-component-selector-option-icon", "A row's icon: a Lucide icon, or the host's markup as given"
      part "astryx-component-selector-row-content", "A row's row_content:, in place of its label, description and end content"
      part "astryx-component-selector-option-value", "A <template> in a row with value_content:, holding what the trigger shows " \
                                                     "once the row is chosen"
      part "astryx-component-selector-option-text", "A row's label over its description, or beside it inline"
      part "astryx-component-selector-option-label", "A row's label"
      part "astryx-component-selector-option-description", "A row's second line, or its words after the label inline"
      part "astryx-component-selector-option-end", "A row's end_content:, at the row's end before the check"
      part "astryx-component-selector-mark", "The chosen row's check"
      part "astryx-component-selector-live", "The polite live region for result counts and a choice made with the list shut"
      part "astryx-component-selector-glyph-template", "With live_status: the status glyph of one status, which the field's " \
                                                       "controller stamps in the chevron's place",
           states: { "data-status" => { condition: "always - the status it holds", values: STATUSES.map(&:to_s) },
                     "data-plain" => "the tooltip variant's glyph for a status with no message" }

      # One selectable option.
      # @api private
      Entry = Struct.new(:value, :label, :description, :icon, :value_icon, :value_content, :row_content, :layout, :end_content,
                         :disabled, keyword_init: true)

      # A group of options under a title.
      # @api private
      Section = Struct.new(:title, :entries, keyword_init: true)

      # The field round the control.
      # @api private
      def call
        render(field) { control }
      end

      # The control's attributes: its size, look, status and states, beside the host's.
      def root_attributes
        attrs = { "data-size" => size.to_s, "data-variant" => variant.to_s, "data-value-layout" => value_layout.to_s,
                  "data-status" => status&.to_s }
        attrs["data-disabled"] = "" if disabled
        attrs["data-read-only"] = "" if read_only?
        attrs["data-has-value"] = "" if chosen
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

      # Where the list opens: over the trigger, or beside it.
      # @api private
      def placement_mode
        return placement.to_s if placement
        return "below" if search

        "overlay"
      end

      # The placeholder the trigger shows while nothing is chosen.
      # @api private
      def placeholder_text = placeholder.presence || say(:placeholder)

      # The text of an empty list.
      # @api private
      def empty_text_value = empty_text.presence || say(:empty)

      # The text of a search that matches nothing.
      # @api private
      def empty_search_text_value = empty_search_text.presence || say(:empty_search)

      # The count of one match, with %{count}.
      # @api private
      def result_text = say(:result, count: "%{count}")

      # The count of several matches, with %{count}.
      # @api private
      def results_text = say(:results, count: "%{count}")

      # The chosen option's value, "" with none: the value attribute a host
      # writes to choose another.
      # @api private
      def chosen_value = chosen&.value.to_s

      private

      def field
        @field ||= Community::AstryxComponentField::Component.new(
          id:, label:, label_hidden:, description:, required:, optional:, label_tooltip:, disabled:,
          status:, status_message:, status_variant: field_status_variant, live_status:
        )
      end

      # An attached message needs the bordered trigger: the borderless
      # looks float it.
      def field_status_variant
        return :detached if variant.to_sym != :input && status_variant.to_sym == :attached

        status_variant.to_sym
      end

      def control
        parts = [ disabled_message? ? tooltip_box : box, panel, live_region, names ]
        element_tag(:div, safe_join(parts.compact), **root_attributes)
      end

      # The rows, sections and dividers, in the order given.
      def tree
        @tree ||= Array(options).map { |raw| node(raw) }
      end

      def node(raw)
        return entry(raw) unless raw.respond_to?(:to_h)

        attrs = raw.to_h.symbolize_keys
        case attrs[:type]&.to_sym
        when :divider then :divider
        when :section then Section.new(title: attrs[:title].presence, entries: Array(attrs[:options]).map { entry(it) })
        else entry(attrs)
        end
      end

      def entry(raw)
        attrs = raw.respond_to?(:to_h) ? raw.to_h.symbolize_keys : { value: raw }
        value = attrs.fetch(:value).to_s
        Entry.new(value:, label: (attrs[:label].presence || value).to_s, description: attrs[:description].presence,
                  icon: attrs[:icon].presence, value_icon: value_icon_flag(attrs[:value_icon]),
                  value_content: attrs[:value_content].presence, row_content: attrs[:row_content].presence,
                  layout: row_layout(attrs[:layout]), end_content: attrs[:end_content].presence,
                  disabled: attrs[:disabled] ? true : false)
      end

      def value_icon_flag(raw)
        return true if raw.nil?
        raise ArgumentError, "astryx_component_selector option value_icon: is true or false" unless [ true, false ].include?(raw)

        raw
      end

      def row_layout(raw)
        layout = (raw.presence || :stacked).to_sym
        raise ArgumentError, "astryx_component_selector option layout: is stacked or inline" unless ROW_LAYOUTS.include?(layout)

        layout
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
          raise ArgumentError, "astryx_component_selector options need unique values" unless list.map(&:value).uniq.size == list.size

          list
        end
      end

      # Whether any option has value_content:: the trigger then holds a
      # seat for it beside the label.
      def custom_values?
        return @custom_values if defined?(@custom_values)

        @custom_values = entries.any?(&:value_content)
      end

      # A row's icon: markup the host rendered (html_safe) as given, else a
      # Lucide icon by its name.
      def icon_markup(icon)
        icon.html_safe? ? icon : render(Poetry::Ui::Icon::Component.new(name: icon))
      end

      def chosen
        return @chosen if defined?(@chosen)

        @chosen = value.present? ? entries.find { |item| item.value == value.to_s } : nil
      end

      # The box: the start icon, the trigger, the hidden value, the
      # spinner, the clear button and the chevron or status glyph.
      def box(extra = {})
        inner = safe_join([ start_icon_tag, trigger, value_field, spinner, clear_button, *end_marks ].compact)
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

      # The trigger: a combobox naming the highlighted row; with search:
      # a button named by the label and the value, the search field being
      # the combobox.
      def trigger
        attrs = field.control_attributes.merge("type" => "button", "aria-expanded" => "false")
        attrs["aria-describedby"] = described_by
        if read_only?
          attrs.merge!("role" => "combobox", "aria-readonly" => "true")
        else
          attrs.merge!("aria-haspopup" => "listbox", "aria-controls" => list_id)
          attrs["role"] = "combobox" unless search
        end
        if search && !read_only?
          attrs.delete("aria-required")
          attrs["aria-labelledby"] = "#{id}-name #{id}-value"
        end
        attrs["aria-disabled"] = "true" if disabled
        attrs["aria-busy"] = "true" if loading
        element_tag(:button, safe_join([ value_icon, value_text ].compact), **element_attributes(:trigger, attrs.compact))
      end

      def described_by
        [ field.control_attributes["aria-describedby"], ("#{id}-disabled-reason" if disabled_message?),
          ("#{id}-read-only" if read_only?) ].compact.join(" ").presence
      end

      # The chosen option's icon, unless the trigger has its own start icon
      # or the option its own value_content:.
      def value_icon
        return if start_icon

        icon = icon_markup(chosen.icon) if chosen&.icon && chosen.value_icon && !chosen.value_content
        element_tag(:span, icon || "", **element_attributes(:value_icon, { "aria-hidden" => "true", "hidden" => (true unless icon) }.compact))
      end

      # The chosen option's label (or the placeholder). With a stacked or
      # inline value it is the original's SelectorOption in the trigger:
      # the label, then the description under it or beside it, one string
      # for the trigger's name with a space between them. When an option
      # has value_content: (the original's renderValue), a seat for it
      # follows: it shows the chosen option's, and the label hides.
      def value_text
        attrs = element_attributes(:value_text, { "id" => "#{id}-value" })
        label_only = value_layout.to_sym == :label
        return element_tag(:span, chosen&.label || placeholder_text, **attrs) if label_only && !custom_values?

        own = chosen&.value_content
        words = own ? "" : (chosen&.label || placeholder_text)
        parts = [ element_tag(:span, words, **element_attributes(:value_label, { "hidden" => (true if own) }.compact)) ]
        unless label_only
          description = own ? "" : chosen&.description.to_s
          parts << " " << element_tag(:span, description,
                                      **element_attributes(:value_description, { "hidden" => (true if description.empty?) }.compact))
        end
        parts << element_tag(:span, own || "", **element_attributes(:value_content, { "hidden" => (true unless own) }.compact)) if custom_values?
        element_tag(:span, safe_join(parts), **attrs)
      end

      # A disabled selector posts nothing.
      def value_field
        return if name.blank? || disabled

        element_tag(:input, **element_attributes(:value, { "type" => "hidden", "name" => name, "value" => chosen&.value.to_s }))
      end

      def spinner
        return unless loading

        render(Community::AstryxComponentSpinner::Component.new(size: :sm, "aria-hidden" => "true"))
      end

      def clear_button
        return if disabled || read_only? || !clear

        attrs = element_attributes(:clear, { "type" => "button" }).symbolize_keys
        render(Poetry::Ui::Button::Component.new(variant: :ghost, size: :"icon-xs", label: say(:clear, label:), **attrs)) do
          render(Poetry::Ui::Icon::Component.new(name: :x))
        end
      end

      # The status glyph in the chevron's place, unless the message floats
      # below with its own; else the chevron, which a read-only selector
      # does not show. With live_status: the chevron stays, hidden while a
      # glyph shows, and each status's glyph waits in a template behind it.
      def end_marks
        glyph = status_glyph(status, status_message) if status && glyph_shown?
        return [ glyph || chevron ] unless live_status

        [ glyph, (chevron(hidden: glyph.present?) unless read_only?), *glyph_templates ]
      end

      # The message floats below with its own glyph: the trigger shows none.
      def glyph_shown? = field_status_variant != :detached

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

      # The popup: a manual popover the controller shows in the top layer
      # and places, holding the search row and the listbox. A read-only
      # selector has none.
      def panel
        return if read_only?

        attrs = { "id" => "#{id}-panel", "popover" => "manual", "data-closed" => "", "hidden" => true }
        element_tag(:div, safe_join([ search_row, list ].compact), **element_attributes(:panel, attrs))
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
        render(Poetry::Ui::Button::Component.new(variant: :ghost, size: :"icon-xs", label: say(:clear, label: say(:search_label)),
                                                 **attrs)) do
          render(Poetry::Ui::Icon::Component.new(name: :x))
        end
      end

      def list
        attrs = { "id" => list_id, "role" => "listbox", "aria-label" => label }
        element_tag(:div, safe_join([ empty_option, *rows ]), **element_attributes(:list, attrs))
      end

      # The empty text: an option that cannot be chosen, shown while no
      # row is, and never while loading.
      def empty_option
        attrs = { "role" => "option", "aria-disabled" => "true", "aria-selected" => "false",
                  "hidden" => (true unless entries.empty? && !loading) }
        element_tag(:div, empty_text_value, **element_attributes(:empty, attrs.compact))
      end

      def rows
        index = -1
        tree.filter_map do |item|
          case item
          when :divider then render(Poetry::Ui::Separator::Component.new)
          when Section then section(item) { |member| option(member, index += 1) }
          else option(item, index += 1)
          end
        end
      end

      # A group named by its title, the heading hidden from assistive
      # technology so the title is read once.
      def section(item, &)
        return if item.entries.empty?

        heading = element_tag(:div, item.title, **element_attributes(:heading, { "aria-hidden" => "true" })) if item.title
        members = item.entries.map(&)
        attrs = { "role" => "group", "aria-label" => item.title }.compact
        element_tag(:div, safe_join([ heading, *members ].compact), **element_attributes(:section, attrs))
      end

      def option(item, index)
        selected = chosen&.value == item.value
        attrs = {
          "id" => "#{id}-option-#{index}", "role" => "option", "aria-selected" => selected.to_s,
          "data-value" => item.value, "data-label" => item.label,
          "aria-disabled" => ("true" if item.disabled), "data-disabled" => ("" if item.disabled),
          "data-value-icon" => ("false" unless item.value_icon)
        }
        parts = [ option_content(item), mark(item) ]
        parts.reverse! if indicator_position.to_sym == :start
        element_tag(:div, safe_join([ *parts, option_value(item) ].compact), **element_attributes(:option, attrs.compact))
      end

      # What the trigger shows once this row is chosen, kept inert in a
      # template the controller copies from on each choice.
      def option_value(item)
        return unless item.value_content

        element_tag(:template, item.value_content, **element_attributes(:option_value))
      end

      # The check, drawn in every row and shown by the chosen one, so the
      # controller only moves aria-selected.
      def mark(item)
        check = render(Community::AstryxComponentCheckIndicator::Component.new(state: :checked, size: :sm, disabled: item.disabled))
        element_tag(:span, check, **element_attributes(:mark))
      end

      # The original's SelectorOption: the icon, then the label over the
      # description (beside it inline), then the end content at the row's
      # end. End content that is text is escaped; markup the host marks
      # safe (a badge) renders as it is. With row_content: (the original's
      # renderOption) the icon leads it and nothing else is drawn.
      def option_content(item)
        if item.icon
          icon = element_tag(:span, icon_markup(item.icon), **element_attributes(:option_icon, { "aria-hidden" => "true" }))
        end
        content_attrs = element_attributes(:option_content, { "data-layout" => item.layout.to_s })
        if item.row_content
          own = element_tag(:span, item.row_content, **element_attributes(:row_content))
          return element_tag(:span, safe_join([ icon, own ].compact), **content_attrs)
        end

        words = safe_join([
          element_tag(:span, item.label, **element_attributes(:option_label)),
          (element_tag(:span, item.description, **element_attributes(:option_description)) if item.description)
        ].compact)
        text = element_tag(:span, words, **element_attributes(:option_text))
        ending = element_tag(:span, item.end_content, **element_attributes(:option_end)) if item.end_content
        element_tag(:span, safe_join([ icon, text, ending ].compact), **content_attrs)
      end

      def live_region
        element_tag(:span, "", **element_attributes(:live, { "aria-live" => "polite", "aria-atomic" => "true" }))
      end

      # Hidden text the trigger and the list refer to: the label (the
      # searchable trigger's name), the disabled reason, the read-only note.
      def names
        safe_join([
          (content_tag(:span, label, id: "#{id}-name", hidden: true) if search),
          (content_tag(:span, disabled_message, id: "#{id}-disabled-reason", hidden: true) if disabled_message?),
          (content_tag(:span, say(:read_only), id: "#{id}-read-only", hidden: true) if read_only?)
        ].compact)
      end

      def say(key, **values)
        t("community.astryx_component_selector.#{key}", default: ENGLISH.fetch(key), **values)
      end
    end
  end
end
