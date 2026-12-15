# frozen_string_literal: true

module Community
  module AstryxComponentTokenizer
    # A field for choosing several items by typing: each chosen item shows
    # as a removable token inside the field, before the input, and the
    # matches open in a list under the field.
    #
    # The list is a static source the server renders and the browser
    # filters: each item has an id and a label, and may carry a
    # description, an icon and keywords that also match. Typing filters by
    # label (and keywords) as a case-blind substring and leaves out the
    # chosen items; the first match is highlighted, the arrows move the
    # highlight, Enter or a click adds the item as a token and empties the
    # query while the input keeps focus, Escape closes. Backspace in an
    # empty input removes the last token, and each token's X removes it.
    # Every change posts name[] (a blank one first), dispatches
    # community--astryx-component-tokenizer:change and is said politely
    # ("Added Design", "Removed Design").
    #
    # max_entries: stops adding at a count, create: offers a Create "query"
    # row for text no item matches, clear: adds a Clear all button,
    # token_overflow: :unfocused_inline keeps an unfocused field to one
    # line with "+N more", and end_content holds the host's controls at the
    # field's end.
    #
    # An item's color: (one of the token's colours) colours its token, the
    # original's renderToken with a Token of the item's colour. The server
    # draws it, and a token the browser adds takes the colour of the row it
    # came from.
    #
    # A host's script sets the whole value by writing the value attribute
    # (data-community--astryx-component-tokenizer-value-value, a JSON array
    # of ids or { id, label, color } objects) or with a button's command
    # "--value" (commandfor the input's id, its value the same JSON): the
    # tokens, the posted fields and the count follow, and nothing is
    # dispatched or said. The attribute follows every change a person makes.
    #
    # live_status: true is the field's status seam: the field and this box
    # render their status parts in <template>s (the box's glyph for each
    # status), and a host's script sets or clears the status by writing the
    # field's status and message values.
    #
    # The label, description, marks, label tooltip and status are the
    # astryx-component-field item's; the tokens are astryx-component-token
    # items. The list's placement is Poetry's popper; the component's
    # controller keeps the tokens, the filtering, the highlight, the posted
    # fields and the "+N more" fit.
    #
    # Adapted from Astryx's Tokenizer (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Tokenizer/ (Tokenizer.tsx, useEndLaneReserve.ts) at
    # v0.7.22, the list from Typeahead/BaseTypeahead.tsx, the field surface
    # from Field/inputStyles.stylex.ts and Field/InputClearButton.tsx, the
    # status glyph from hooks/useInputStatusIcon.tsx.
    #
    # @example Tags, two chosen
    #   <%= astryx_component_tokenizer(id: "tags", name: "tags", label: "Tags", placeholder: "Search...",
    #                                  items: %w[Design Engineering Marketing].map { { id: it.downcase, label: it } },
    #                                  value: %w[design engineering]) %>
    #
    # @example A status a host's script sets on the field's root
    #   <%= astryx_component_tokenizer(id: "reviewers", name: "reviewers", label: "Reviewers", live_status: true,
    #                                  items: [{ id: "ana", label: "Ana" }]) %>
    #
    # @example Labels in their own colours, and a button that sets them
    #   <%= astryx_component_tokenizer(id: "labels", name: "labels", label: "Labels",
    #                                  items: [{ id: "bug", label: "Bug", color: :red }, { id: "docs", label: "Docs", color: :blue }],
    #                                  value: %w[bug]) %>
    #   <%= poetry_button(variant: :secondary, command: "--value", commandfor: "labels", value: %w[docs].to_json) { "Docs only" } %>
    #
    # @example Up to three skills, with a Clear all button
    #   <%= astryx_component_tokenizer(id: "skills", name: "skills", label: "Top Skills", max_entries: 3, clear: true,
    #                                  items: [{ id: "ruby", label: "Ruby" }, { id: "go", label: "Go" }]) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_tokenizer

      SIZES = %i[sm md lg].freeze
      STATUSES = %i[error warning success].freeze
      STATUS_VARIANTS = %i[attached detached tooltip].freeze
      OVERFLOWS = %i[none unfocused_inline].freeze
      GLYPHS = { error: :"circle-x", warning: :"triangle-alert", success: :"circle-check" }.freeze
      IDENTIFIER = "community--astryx-component-tokenizer"
      FIELD = Community::AstryxComponentField::Component::CONTROLLER

      # The original's English, the default of each lookup.
      ENGLISH = {
        empty: "No results found", results_label: "Search results", clear_all: "Clear all",
        added: "Added %{label}", removed: "Removed %{label}", all_removed: "All items removed",
        create: "Create \"%{value}\"", result: "%{count} result", results: "%{count} results", more: "+%{count} more",
        error: "Error details", warning: "Warning details", success: "Success details"
      }.freeze

      AGENT_RULES = [
        "items: is the whole source: [{ id:, label:, description:, icon:, keywords:, color: }]; the browser filters it, " \
        "so render fewer items from the server for a large list. color: is a token colour; most sets keep the default.",
        "value: is an array of chosen ids (or { id:, label:, color: } hashes for values outside items:); name: posts them " \
        "as name[] after a blank name[], so an empty choice posts [\"\"].",
        "A host's script sets the value by writing data-community--astryx-component-tokenizer-value-value (a JSON array " \
        "of ids or { id, label, color }) or a button's command \"--value\" (commandfor the id:); neither dispatches.",
        "Listen for community--astryx-component-tokenizer:change (detail { value, change: { type, item, query } }) " \
        "to act on a change; type is add, create or remove.",
        "Put an action button in with_end_content; use max_entries: rather than refusing values on the server."
      ].freeze

      renders_one :end_content, doc: "Content at the field's end, before the clear button: an action button, a count."

      use_stimulus do
        on :root do
          behavior :popper, side: "bottom", align: "start", side_offset: 4, unless: :disabled
          controller :"community--astryx-component-tokenizer" do
            register
            value :name, from: :post_name
            value :disabled
            value :max_entries, from: :entry_limit
            value :max_menu_items
            value :min_query_length
            value :entries_on_focus
            value :creatable, from: :create
            value :overflow, from: :overflow_mode
            value :placeholder, from: :placeholder_text
            value :words
            action :entered, on: :focusin
            action :left, on: :focusout
            action :removed, on: "community--astryx-component-token:remove"
            action :morphed, on: "turbo:morph-element"
          end
          controller(FIELD) { target :edge, if: :live_status }
        end
        on(:status) { controller(FIELD) { target :glyph, if: :live_status } }
        on(:glyph_template) { controller(FIELD) { target :glyph_template } }
        on :box do
          controller(:popper, unless: :disabled) { target :anchor }
          controller :"community--astryx-component-tokenizer" do
            target :box
            action :hold, on: :mousedown
            action :press, on: :click
            action :reveal, on: :focusin, if: :disabled_message?
            action :conceal, on: :focusout, if: :disabled_message?
          end
        end
        on :input do
          controller :"community--astryx-component-tokenizer" do
            target :input
            action :command, on: :command
            action :typed, on: :input
            action :keydown, on: :keydown
            action :focused, on: :focus
          end
        end
        on :more do
          controller(:"community--astryx-component-tokenizer") { target :more }
        end
        on :end do
          controller(:"community--astryx-component-tokenizer") { target :end }
        end
        on :clear do
          controller :"community--astryx-component-tokenizer" do
            target :clear
            action :clear_all, on: :click
          end
        end
        on :values do
          controller(:"community--astryx-component-tokenizer") { target :values }
        end
        on :template do
          controller(:"community--astryx-component-tokenizer") { target :template }
        end
        on :menu do
          controller(:popper, unless: :disabled) { target :content }
          controller(:"community--astryx-component-tokenizer") { target :menu }
        end
        on :list do
          controller :"community--astryx-component-tokenizer" do
            target :list
            action :hold_row, on: :mousedown
            action :point, on: :pointermove
            action :pick, on: :click
          end
        end
        on :empty do
          controller(:"community--astryx-component-tokenizer") { target :empty }
        end
        on :create do
          controller(:"community--astryx-component-tokenizer") { target :create }
        end
      end

      option :id, :string, required: true,
                           doc: "The input's DOM id: the label's for, and the start of every other id the tokenizer renders."
      option :label, :string, required: true, doc: "The field's label, always rendered for assistive technology; it also names the token group."
      option :label_hidden, :boolean, default: false, doc: "Keeps the label and the description for assistive technology only."
      option :description, :string, doc: "Help text under the label, above the field."
      option :required, :boolean, default: false, doc: "Shows the Required mark and sets aria-required on the input."
      option :optional, :boolean, default: false, doc: "Shows the Optional mark; it wins over required:."
      option :label_tooltip, :string, doc: "Help shown by an info tip after the label."
      option :items, ActiveModel::Type::Value.new, default: [].freeze,
                     doc: "The source: hashes of id:, label: and optionally description:, icon: (a Lucide name), " \
                          "keywords: and color: (its token's colour)."
      option :value, ActiveModel::Type::Value.new, default: [].freeze,
                     doc: "The chosen ids in order; a { id:, label:, color: } hash stands for a value items: does not hold."
      option :name, :string, doc: "The form param: name[] after a blank name[], one per chosen id."
      option :placeholder, :string, doc: "The input's placeholder while no token shows."
      option :entries_on_focus, :boolean, default: false, doc: "Opens the list on focus, before anything is typed, and keeps it open after each pick."
      option :max_entries, :integer, doc: "The most tokens: at the limit the input hides and the list shuts."
      option :max_menu_items, :integer, default: 10, doc: "The most rows the list shows."
      option :min_query_length, :integer, default: 1, doc: "The shortest query that searches."
      option :empty_text, :string, doc: "What the list says when nothing matches (\"No results found\")."
      option :create, :boolean, default: false, doc: "Offers a Create \"query\" row, after the matches, for text no item or token holds."
      option :clear, :boolean, default: false, doc: "Shows a Clear all button at the field's end while a token shows."
      option :start_icon, :symbol, format: :"icon-name", doc: "An icon at the field's start, by its Lucide name."
      option :size, :symbol, default: :md, doc: "The field's height: sm 28px, md 32px, lg 36px; the tokens and rows follow."
      option :disabled, :boolean, default: false,
                                  doc: "Dims the field, which keeps its tab stop, reads only, posts nothing and removes nothing."
      option :disabled_message, :string, doc: "With disabled:, why: a tooltip above the field and the input's description."
      option :loading, :boolean, default: false, doc: "Shows a spinner named Loading at the field's end and marks the input busy."
      option :status, :symbol, doc: "error, warning or success: the field's edge and the status message's tint."
      option :status_message, :string, doc: "The status's message."
      option :status_variant, :symbol, default: :attached,
                                       doc: "attached tucks the message under the field with a glyph inside it; detached " \
                                            "floats it below; tooltip shows only the glyph, a button that shows the message."
      option :token_overflow, :symbol, default: :none,
                                       doc: "none lets the tokens wrap; unfocused_inline keeps an unfocused field to one " \
                                            "line with \"+N more\", and focus shows every token."
      option :autofocus, :boolean, default: false, doc: "Focuses the input when the page loads."

      option :live_status, :boolean, default: false,
                           doc: "The status can change in the browser: a host's script writes the field's status and " \
                                "message values (astryx-component-field's live_status:)."

      validates :size, inclusion: { in: SIZES }
      validates :status, inclusion: { in: STATUSES }, allow_nil: true
      validates :status_variant, inclusion: { in: STATUS_VARIANTS }
      validates :token_overflow, inclusion: { in: OVERFLOWS }
      validates :max_menu_items, numericality: { greater_than: 0 }
      validates :min_query_length, numericality: { greater_than_or_equal_to: 0 }
      validates :max_entries, numericality: { greater_than: 0 }, allow_nil: true

      part "astryx-component-tokenizer", "The control: the field box, the posted fields and the list, inside the field's column",
           states: {
             "data-size" => { condition: "always - the field's height", values: SIZES.map(&:to_s) },
             "data-status" => { condition: "set when status: is", values: STATUSES.map(&:to_s) },
             "data-disabled" => "set when disabled: is",
             "data-has-value" => "a token shows (the controller flips it)",
             "data-at-max" => "the tokens reach max_entries: (the controller flips it)",
             "data-overflow" => { condition: "set when token_overflow: is unfocused_inline", values: %w[unfocused-inline] },
             "data-focused" => "focus is inside the field (the controller sets it)",
             "data-truncated" => "an unfocused unfocused_inline field held to one line (the controller sets it)",
             "data-open" => "the list is open"
           }
      part "astryx-component-tokenizer-box", "The bordered field, role=group named by the label: the start icon, the tokens, the input and the end lane"
      part "astryx-component-tokenizer-start", "The start icon"
      part "astryx-component-tokenizer-more", "The \"+N more\" text of a truncated field"
      part "astryx-component-tokenizer-input", "The text input, role=combobox"
      part "astryx-component-tokenizer-end", "The end lane at the first row's end: the spinner, the end content, Clear all and the status glyph"
      part "astryx-component-tokenizer-end-content", "The host's end content"
      part "astryx-component-tokenizer-clear", "The Clear all button, shown while a token shows"
      part "astryx-component-tokenizer-status", "The status glyph (a button with the tooltip variant)"
      part "astryx-component-tokenizer-values", "The hidden fields posting name[]"
      part "astryx-component-tokenizer-template", "The <template> of a token the browser adds, or a host's script writes"
      part "astryx-component-tokenizer-menu", "The popup, a manual popover placed under the field",
           states: { "data-open" => "the list is open", "data-closed" => "the list is shut" }
      part "astryx-component-tokenizer-list", "The listbox, named Search results"
      part "astryx-component-tokenizer-empty", "The no-matches message, an option that cannot be chosen"
      part "astryx-component-tokenizer-option", "One row, role=option",
           states: {
             "data-value" => "always - the item's id",
             "data-label" => "always - the text the filter matches: the label, then the keywords",
             "data-color" => "set when the item has color: - the colour its token takes",
             "data-highlighted" => "the keyboard or pointer highlight",
             "data-create" => "the Create \"query\" row"
           }
      part "astryx-component-tokenizer-item", "A row's content: the icon, then the label over the description"
      part "astryx-component-tokenizer-glyph-template", "With live_status: the status glyph of one status, which the field's " \
                                                        "controller stamps in the glyph's place",
           states: { "data-status" => { condition: "always - the status it holds", values: STATUSES.map(&:to_s) },
                     "data-plain" => "the tooltip variant's glyph for a status with no message" }

      # One item of the source.
      # @api private
      Entry = Struct.new(:id, :label, :description, :icon, :keywords, :color, keyword_init: true)

      # The colours a token takes.
      # @api private
      COLORS = Community::AstryxComponentToken::Component::COLORS

      # The field round the control.
      # @api private
      def call
        render(field) { control }
      end

      # The control's attributes: its size, status, overflow and token
      # states, beside the host's.
      def root_attributes
        attrs = { "data-size" => size.to_s, "data-status" => status&.to_s }
        attrs["data-disabled"] = "" if disabled
        attrs["data-has-value"] = "" if chosen.any?
        attrs["data-at-max"] = "" if at_max?
        if overflow?
          attrs["data-overflow"] = "unfocused-inline"
          attrs["data-truncated"] = "" if chosen.any?
        end
        super(attrs.compact)
      end

      # The input's id.
      def input_id = id

      # The listbox's id.
      def list_id = "#{id}-listbox"

      # The param each id posts under, or none when disabled.
      # @api private
      def post_name = name.present? && !disabled ? "#{name}[]" : ""

      # max_entries: for the controller, 0 for none.
      # @api private
      def entry_limit = max_entries.to_i

      # The overflow behaviour as the controller reads it.
      # @api private
      def overflow_mode = token_overflow.to_s.dasherize

      # The placeholder the input shows while no token does.
      # @api private
      def placeholder_text = placeholder.to_s

      # The phrases the controller fills in, with their %{} slots.
      # @api private
      def words
        {
          added: say(:added, label: "%{label}"), removed: say(:removed, label: "%{label}"), all_removed: say(:all_removed),
          create: say(:create, value: "%{value}"), result: say(:result, count: "%{count}"),
          results: say(:results, count: "%{count}"), more: say(:more, count: "%{count}")
        }
      end

      # Whether the disabled field explains itself in a tooltip.
      # @api private
      def disabled_message? = disabled && disabled_message.present?

      private

      def overflow? = token_overflow.to_sym == :unfocused_inline

      def at_max? = max_entries.present? && chosen.size >= max_entries

      def field
        @field ||= Community::AstryxComponentField::Component.new(
          id:, label:, label_hidden:, description:, required:, optional:, label_tooltip:, disabled:,
          status:, status_message:, status_variant:, live_status:
        )
      end

      def control
        parts = [ disabled_message? ? tooltip_box : box, values, template, menu, disabled_reason ]
        element_tag(:div, safe_join(parts.compact), **root_attributes)
      end

      def entries
        @entries ||= begin
          list = Array(items).map { |raw| entry(raw.to_h.symbolize_keys) }
          ids = list.map(&:id)
          raise ArgumentError, "astryx_component_tokenizer items need unique ids" unless ids.uniq.size == ids.size

          list
        end
      end

      def entry(raw)
        Entry.new(id: raw.fetch(:id).to_s, label: raw.fetch(:label).to_s, description: raw[:description].presence,
                  icon: raw[:icon].presence, keywords: Array(raw[:keywords]).map(&:to_s), color: color_of(raw[:color]))
      end

      # A token colour, or none for the default.
      def color_of(color)
        return if color.blank?
        raise ArgumentError, "astryx_component_tokenizer color: is one of #{COLORS.join(", ")}" unless COLORS.include?(color.to_sym)

        color.to_sym
      end

      # The chosen items in order: an id finds its item, a hash or an id
      # items: does not hold stands for itself (a hash with no label or
      # colour takes its item's).
      def chosen
        @chosen ||= Array(value).filter_map do |raw|
          if raw.is_a?(Hash)
            raw = raw.symbolize_keys
            known = entries.find { |item| item.id == raw.fetch(:id).to_s }
            Entry.new(id: raw.fetch(:id).to_s, label: (raw[:label] || known&.label || raw[:id]).to_s,
                      color: color_of(raw[:color]) || known&.color)
          elsif raw.present?
            entries.find { |item| item.id == raw.to_s } || Entry.new(id: raw.to_s, label: raw.to_s)
          end
        end.uniq(&:id)
      end

      # The box: the start icon, the tokens, the overflow text, the input
      # and the end lane.
      def box(extra = {})
        inner = safe_join([ start_icon_tag, *chosen.map { token(it) }, more_tag, input_tag, end_lane ].compact)
        attrs = { "role" => "group", "aria-label" => label }
        element_tag(:div, inner, **Poetry::Core::HTML::Attributes.merged(element_attributes(:box, attrs), extra).symbolize_keys)
      end

      # A disabled field with a reason: the box is the trigger of Poetry's
      # tooltip, above it, and the controller hands it the focus of the
      # input inside.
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

      # A chosen item: a token of the field's size in the item's colour, its
      # X removing it, disabled with the field.
      def token(item)
        render(Community::AstryxComponentToken::Component.new(label: item.label, size:, color: item.color || :default,
                                                              removable: !disabled, disabled:, data: { value: item.id }))
      end

      def more_tag
        return unless overflow?

        element_tag(:span, "", **element_attributes(:more, { "hidden" => true }))
      end

      def input_tag
        attrs = {
          "type" => "text", "role" => "combobox", "autocomplete" => "off", "autocorrect" => "off", "spellcheck" => "false",
          "enterkeyhint" => "search", "aria-autocomplete" => "list", "aria-expanded" => "false", "aria-controls" => list_id,
          "placeholder" => (chosen.empty? ? placeholder : " "), "autofocus" => (true if autofocus),
          "aria-busy" => ("true" if loading)
        }
        attrs.merge!("readonly" => true, "aria-disabled" => "true") if disabled
        attrs.merge!(field.control_attributes)
        attrs["aria-describedby"] = described_by
        element_tag(:input, **element_attributes(:input, attrs.compact))
      end

      def described_by
        [ field.control_attributes["aria-describedby"], ("#{id}-disabled-reason" if disabled_message?) ].compact.join(" ").presence
      end

      def end_lane
        parts = [ spinner, end_content_tag, clear_button, (status_glyph(status, status_message) if status), *glyph_templates ].compact
        element_tag(:div, safe_join(parts), **element_attributes(:end))
      end

      def spinner
        return unless loading

        render(Community::AstryxComponentSpinner::Component.new(size: :sm))
      end

      def end_content_tag
        return unless end_content?

        element_tag(:span, end_content, **element_attributes(:end_content))
      end

      def clear_button
        return if disabled || !clear

        attrs = element_attributes(:clear, { "type" => "button" }).symbolize_keys
        render(Poetry::Ui::Button::Component.new(variant: :ghost, size: :"icon-xs", label: say(:clear_all), **attrs)) do
          render(Poetry::Ui::Icon::Component.new(name: :x))
        end
      end

      # The status glyph inside the field: plain beside an attached
      # message, a button that shows the message for the tooltip variant,
      # none for a detached one.
      def status_glyph(type, message)
        return if status_variant.to_sym == :detached

        glyph = render(Poetry::Ui::Icon::Component.new(name: GLYPHS.fetch(type.to_sym)))
        if status_variant.to_sym == :tooltip && message.present?
          return element_tag(:span, status_tip(type, glyph, message), **element_attributes(:status, { "data-status" => type.to_s }))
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
        return [] unless live_status && status_variant.to_sym != :detached

        STATUSES.flat_map do |type|
          if status_variant.to_sym == :tooltip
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

      # The posted ids: a blank name[] first, so an empty choice still
      # posts, then one per token. A disabled field posts nothing.
      def values
        return if post_name.blank?

        fields = [ "", *chosen.map(&:id) ].map { tag.input(type: "hidden", name: post_name, value: it, autocomplete: "off") }
        element_tag(:span, safe_join(fields), **element_attributes(:values, { "hidden" => true }))
      end

      # The token the browser copies for an added item or for a value a
      # host's script writes, its label, colour and remove button's name
      # filled in there. A disabled field's has no X.
      def template
        sample = render(Community::AstryxComponentToken::Component.new(label: "%{label}", size:, removable: !disabled, disabled:))
        element_tag(:template, sample, **element_attributes(:template))
      end

      # The list: a manual popover the controller shows in the top layer,
      # placed under the field by Poetry's popper.
      def menu
        return if disabled

        attrs = { "id" => "#{id}-menu", "popover" => "manual", "data-closed" => "", "hidden" => true }
        element_tag(:div, list, **element_attributes(:menu, attrs))
      end

      def list
        attrs = { "id" => list_id, "role" => "listbox", "aria-label" => say(:results_label) }
        rows = entries.each_with_index.map { |item, index| option(item, index) }
        element_tag(:div, safe_join([ empty_option, *rows, create_option ].compact), **element_attributes(:list, attrs))
      end

      def empty_option
        attrs = { "role" => "option", "aria-disabled" => "true", "aria-selected" => "false", "hidden" => true }
        element_tag(:div, empty_text.presence || say(:empty), **element_attributes(:empty, attrs))
      end

      # A row, hidden until a query shows it.
      def option(item, index)
        attrs = {
          "id" => "#{id}-option-#{index}", "role" => "option", "aria-selected" => "false", "hidden" => true,
          "data-value" => item.id, "data-label" => [ item.label, *item.keywords ].join("\n"), "data-color" => item.color&.to_s
        }.compact
        element_tag(:div, item_content(item), **element_attributes(:option, attrs))
      end

      # The Create "query" row, its words written by the controller.
      def create_option
        return unless create

        attrs = { "id" => "#{id}-option-create", "role" => "option", "aria-selected" => "false", "hidden" => true,
                  "data-create" => "", "data-slot" => "astryx-component-tokenizer-option" }
        element_tag(:div, item_content(Entry.new(label: "")), **element_attributes(:create, attrs))
      end

      # The original's TypeaheadItem: the icon, then the label over the
      # description.
      def item_content(item)
        if item.icon
          glyph = render(Poetry::Ui::Icon::Component.new(name: item.icon))
          icon = element_tag(:span, glyph, **element_attributes(:item_start, { "aria-hidden" => "true" }))
        end
        words = safe_join([
          element_tag(:span, item.label, **element_attributes(:item_label)),
          (element_tag(:span, item.description, **element_attributes(:item_description)) if item.description)
        ].compact)
        text = element_tag(:span, words, **element_attributes(:item_text))
        element_tag(:span, safe_join([ icon, text ].compact), **element_attributes(:item))
      end

      def disabled_reason
        return unless disabled_message?

        content_tag(:span, disabled_message, id: "#{id}-disabled-reason", hidden: true)
      end

      def say(key, **values)
        t("community.astryx_component_tokenizer.#{key}", default: ENGLISH.fetch(key), **values)
      end
    end
  end
end
