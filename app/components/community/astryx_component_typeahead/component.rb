# frozen_string_literal: true

module Community
  module AstryxComponentTypeahead
    # A field for choosing one item from a list by typing: the person
    # types into the field itself, the matches open in a menu under it,
    # and the chosen item shows in the field as a token. The value is the
    # chosen item or nothing, never the typed text.
    #
    # The list is a static source the server renders and the browser
    # filters: each item has an id and a label, and may carry a
    # description, an icon or other start content (an avatar), a group
    # heading, keywords that also match, and a disabled flag. Typing
    # filters by label (and keywords) as a case-blind substring; the first
    # match is highlighted, the arrows move the highlight, Enter or a
    # click chooses, Escape closes. The chosen row carries a check.
    #
    # The chosen item shows as a token in the field, with a clear button
    # at the field's end. A click on the token (or Enter on it) edits:
    # the label is put back in the input, selected, and the menu opens
    # with its matches; leaving without choosing puts the token back, and
    # so does Escape once the menu is shut. Backspace or Delete on the
    # token clears it (or edits it, with clear: false).
    #
    # live_status: true is the field's status seam: the field and this box
    # render their status parts in <template>s (the box's glyph for each
    # status), and a host's script sets or clears the status by writing the
    # field's status and message values.
    #
    # The label, description, marks, label tooltip and status are the
    # astryx-component-field item's. The typing, filtering, highlight and
    # the menu's opening and placement are Poetry's autocomplete
    # controller and popper over this component's own markup; the
    # component's controller keeps the chosen item, the token, the clear
    # button, edit mode, the menu's limit and minimum query, and the
    # first row's highlight.
    #
    # Adapted from Astryx's Typeahead, BaseTypeahead and TypeaheadItem
    # (MIT, Copyright (c) 2026 Meta Platforms, Inc.),
    # https://github.com/meta/astryx, packages/core/src/Typeahead/
    # (Typeahead.tsx, BaseTypeahead.tsx, TypeaheadItem.tsx, types.ts,
    # createStaticSource.ts) at v0.7.22, the field surface from
    # Field/inputStyles.stylex.ts, Field/inputDisabledFocus.ts and
    # Field/InputClearButton.tsx, the status glyph from
    # hooks/useInputStatusIcon.tsx and the popup surface from
    # Popover/usePopover.tsx.
    #
    # @example A fruit picker
    #   <%= astryx_component_typeahead(id: "fruit", name: "fruit", label: "Fruit", placeholder: "Search fruits...",
    #                                  items: [{ id: "apple", label: "Apple" }, { id: "banana", label: "Banana" }]) %>
    #
    # @example A status a host's script sets on the field's root
    #   <%= astryx_component_typeahead(id: "office", name: "office", label: "Office", live_status: true,
    #                                  items: [{ id: "ny", label: "New York" }]) %>
    #
    # @example People with a role under each name, shown on focus
    #   <%= astryx_component_typeahead(id: "assignee", name: "assignee_id", label: "Assignee", entries_on_focus: true,
    #                                  items: [{ id: "1", label: "Alice Johnson", description: "Engineer", icon: :user }]) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_typeahead

      SIZES = %i[sm md lg].freeze
      STATUSES = %i[error warning success].freeze
      STATUS_VARIANTS = %i[attached detached tooltip].freeze
      GLYPHS = { error: :"circle-x", warning: :"triangle-alert", success: :"circle-check" }.freeze
      IDENTIFIER = "community--astryx-component-typeahead"
      FIELD = Community::AstryxComponentField::Component::CONTROLLER

      # The original's English, the default of each lookup.
      ENGLISH = {
        empty: "No results found", clear: "Clear selection", cleared: "Cleared %{label}",
        error: "Error details", warning: "Warning details", success: "Success details"
      }.freeze

      AGENT_RULES = [
        "items: is the whole source: [{ id:, label:, description:, icon:, start:, group:, keywords:, disabled: }]; " \
        "the browser filters it, so render fewer items from the server for a large list.",
        "value: is the chosen item's id, and name: posts it from a hidden field; the typed text is never the value.",
        "Listen for community--astryx-component-typeahead:change (detail { value, label }) to act on a choice.",
        "start: takes rendered HTML for a row's start (an avatar with its tooltip off); icon: takes a Lucide name."
      ].freeze

      use_stimulus do
        on :root do
          controller :autocomplete, unless: :disabled do
            register
            value :open_on_focus, from: :entries_on_focus
          end
          behavior :popper, side: "bottom", align: "start", side_offset: 4, unless: :disabled
          controller :"community--astryx-component-typeahead" do
            register
            value :max_menu_items
            value :min_query_length
            value :entries_on_focus
            value :clearable, from: :clear
            value :disabled
            value :cleared_text, from: :cleared_text
            action :committed, on: "poetry:autocomplete:commit"
            action :opened, on: "poetry:autocomplete:open"
            action :closed, on: "poetry:autocomplete:closed"
            action :typed, on: :input
            action :keydown, on: :keydown
            action :left, on: :focusout
          end
          controller(FIELD) { target :edge, if: :live_status }
        end
        on(:status) { controller(FIELD) { target :glyph, if: :live_status } }
        on(:glyph_template) { controller(FIELD) { target :glyph_template } }
        on :box do
          controller(:popper, unless: :disabled) { target :anchor }
          controller :"community--astryx-component-typeahead" do
            target :box
            action :press, on: :click
            action :reveal, on: :focusin, if: :disabled_message?
            action :conceal, on: :focusout, if: :disabled_message?
          end
        end
        on :input do
          controller :autocomplete, unless: :disabled do
            target :input
            action :input, on: :input
            action :focus, on: :focus
            action :blurred, on: :focusout
            action :keydown, on: :keydown
          end
          controller(:"community--astryx-component-typeahead") { target :input }
        end
        on :value_name do
          controller(:"community--astryx-component-typeahead") { target :value_name }
        end
        on :clear do
          controller :"community--astryx-component-typeahead" do
            target :clear
            action :hold, on: :pointerdown
            action :clear, on: :click
          end
        end
        on :value do
          controller(:"community--astryx-component-typeahead") { target :value }
        end
        on :menu do
          controller(:autocomplete, unless: :disabled) { target :content }
          controller(:popper, unless: :disabled) { target :content }
          controller(:"community--astryx-component-typeahead") { target :menu }
        end
        on :list do
          controller(:autocomplete, unless: :disabled) { target :list }
          controller(:"community--astryx-component-typeahead") { target :list }
        end
        on :empty do
          controller(:autocomplete, unless: :disabled) { target :empty }
          controller(:"community--astryx-component-typeahead") { target :empty }
        end
        on :option do
          controller :autocomplete, unless: :disabled do
            action :item_press, on: :pointerdown
            action :item_enter, on: :pointerenter
          end
        end
        on :live do
          controller(:"community--astryx-component-typeahead") { target :live }
        end
      end

      option :id, :string, required: true,
                           doc: "The input's DOM id: the label's for, and the start of every other id the typeahead renders."
      option :label, :string, required: true, doc: "The field's label, always rendered for assistive technology."
      option :label_hidden, :boolean, default: false, doc: "Keeps the label and the description for assistive technology only."
      option :description, :string, doc: "Help text under the label, above the field."
      option :required, :boolean, default: false, doc: "Shows the Required mark and sets aria-required on the input."
      option :optional, :boolean, default: false, doc: "Shows the Optional mark; it wins over required:."
      option :label_tooltip, :string, doc: "Help shown by an info tip after the label."
      option :items, ActiveModel::Type::Value.new, default: [].freeze,
                     doc: "The source: hashes of id:, label: and optionally description:, icon: (a Lucide name), start: " \
                          "(rendered HTML), group:, keywords: and disabled:."
      option :value, :string, doc: "The chosen item's id; nothing is chosen without it."
      option :name, :string, doc: "The form param the chosen item's id posts under, from a hidden field."
      option :placeholder, :string, doc: "The input's placeholder while nothing is chosen."
      option :entries_on_focus, :boolean, default: false, doc: "Opens the menu on focus, before anything is typed."
      option :max_menu_items, :integer, default: 10, doc: "The most rows the menu shows."
      option :min_query_length, :integer, default: 1, doc: "The shortest query that opens the menu."
      option :empty_text, :string, doc: "What the menu says when nothing matches (\"No results found\")."
      option :clear, :boolean, default: true, doc: "Shows the clear button while an item is chosen."
      option :disabled, :boolean, default: false,
                                  doc: "Dims the field, which keeps its tab stop, reads only and opens nothing."
      option :disabled_message, :string, doc: "With disabled:, why: a tooltip above the field and the input's description."
      option :size, :symbol, default: :md, doc: "The field's height: sm 28px, md 32px, lg 36px; the menu's rows follow."
      option :start_icon, :symbol, format: :"icon-name", doc: "An icon at the field's start, by its Lucide name."
      option :autofocus, :boolean, default: false, doc: "Focuses the input when the page loads."
      option :status, :symbol, doc: "error, warning or success: the field's edge and the status message's tint."
      option :status_message, :string, doc: "The status's message."
      option :status_variant, :symbol, default: :attached,
                                       doc: "attached tucks the message under the field with a glyph inside it; detached " \
                                            "floats it below; tooltip shows only the glyph, a button that shows the message."

      option :live_status, :boolean, default: false,
                           doc: "The status can change in the browser: a host's script writes the field's status and " \
                                "message values (astryx-component-field's live_status:)."

      validates :size, inclusion: { in: SIZES }
      validates :status, inclusion: { in: STATUSES }, allow_nil: true
      validates :status_variant, inclusion: { in: STATUS_VARIANTS }
      validates :max_menu_items, numericality: { greater_than: 0 }
      validates :min_query_length, numericality: { greater_than_or_equal_to: 0 }

      part "astryx-component-typeahead", "The control: the field box, the hidden value and the menu, inside the field's column",
           states: {
             "data-size" => { condition: "always - the field's height", values: SIZES.map(&:to_s) },
             "data-status" => { condition: "set when status: is", values: STATUSES.map(&:to_s) },
             "data-disabled" => "set when disabled: is",
             "data-has-value" => "an item is chosen (the controller flips it)",
             "data-editing" => "the chosen item's label is back in the input for editing (the controller sets it)"
           }
      part "astryx-component-typeahead-box", "The bordered field holding the start icon, the input, the token and the end controls"
      part "astryx-component-typeahead-start", "The start icon"
      part "astryx-component-typeahead-lane", "The input's lane, the token painted over it"
      part "astryx-component-typeahead-input", "The text input, role=combobox"
      part "astryx-component-typeahead-end", "The clear button and the status glyph"
      part "astryx-component-typeahead-clear", "The clear button, shown while an item is chosen"
      part "astryx-component-typeahead-status", "The status glyph (a button with the tooltip variant)"
      part "astryx-component-typeahead-value", "The hidden field posting the chosen item's id under name:"
      part "astryx-component-typeahead-value-name", "The chosen label, read after the field's label as the token's name"
      part "astryx-component-typeahead-menu", "The popup, a manual popover placed under the field",
           states: { "data-open" => "the menu is open", "data-closed" => "the menu is shut", "data-empty" => "nothing matches" }
      part "astryx-component-typeahead-list", "The listbox"
      part "astryx-component-typeahead-empty", "The no-matches message, an option that cannot be chosen"
      part "astryx-component-typeahead-group", "A group of rows under a heading, hidden while none of its rows match"
      part "astryx-component-typeahead-heading", "A group's heading"
      part "autocomplete-item", "One row, role=option: Poetry's autocomplete finds its rows by this slot",
           states: {
             "data-value" => "always - the item's id",
             "data-label" => "always - the text the filter matches",
             "data-highlighted" => "the keyboard or pointer highlight",
             "data-selected" => "the chosen item (aria-selected rides along)",
             "data-disabled" => "disabled: - never highlighted or chosen"
           }
      part "astryx-component-typeahead-item", "A row's content: the start, then the label over the description"
      part "astryx-component-typeahead-check", "The chosen row's trailing check"
      part "astryx-component-typeahead-live", "The polite live region that says a cleared value"
      part "astryx-component-typeahead-glyph-template", "With live_status: the status glyph of one status, which the field's " \
                                                        "controller stamps in the glyph's place",
           states: { "data-status" => { condition: "always - the status it holds", values: STATUSES.map(&:to_s) },
                     "data-plain" => "the tooltip variant's glyph for a status with no message" }

      # One item of the source.
      # @api private
      Entry = Struct.new(:id, :label, :description, :icon, :start, :group, :keywords, :disabled, keyword_init: true)

      # The field round the control.
      # @api private
      def call
        render(field) { control }
      end

      # The control's attributes: its size, status, chosen and disabled
      # states, beside the host's.
      def root_attributes
        attrs = { "data-size" => size.to_s, "data-status" => status&.to_s }
        attrs["data-disabled"] = "" if disabled
        attrs["data-has-value"] = "" if chosen
        super(attrs.compact)
      end

      # The input's id.
      def input_id = id

      # The listbox's id.
      def list_id = "#{id}-listbox"

      # The original's English for the cleared value, with %{label}.
      # @api private
      def cleared_text = say(:cleared, label: "%{label}")

      # Whether the disabled field explains itself in a tooltip.
      # @api private
      def disabled_message? = disabled && disabled_message.present?

      private

      def field
        @field ||= Community::AstryxComponentField::Component.new(
          id:, label:, label_hidden:, description:, required:, optional:, label_tooltip:, disabled:,
          status:, status_message:, status_variant:, live_status:
        )
      end

      def control
        parts = [ disabled_message? ? tooltip_box : box, value_field, menu, live_region, token_names, disabled_reason ]
        element_tag(:div, safe_join(parts.compact), **root_attributes)
      end

      # The source, in the order the menu shows it: rows with no group
      # first, then each group in the order it first appears.
      def entries
        @entries ||= begin
          list = Array(items).map { |raw| entry(raw.to_h.symbolize_keys) }
          ids = list.map(&:id)
          raise ArgumentError, "astryx_component_typeahead items need unique ids" unless ids.uniq.size == ids.size

          list
        end
      end

      def entry(raw)
        Entry.new(id: raw.fetch(:id).to_s, label: raw.fetch(:label).to_s, description: raw[:description].presence,
                  icon: raw[:icon].presence, start: raw[:start].presence, group: raw[:group].presence,
                  keywords: Array(raw[:keywords]).map(&:to_s), disabled: raw[:disabled] ? true : false)
      end

      def sections
        @sections ||= [ [ nil, entries.reject(&:group) ], *entries.select(&:group).group_by(&:group).to_a ]
      end

      def chosen
        return @chosen if defined?(@chosen)

        @chosen = value.present? ? entries.find { |item| item.id == value.to_s } : nil
      end

      # The box: the start icon, the lane with the input and the token, and the end controls.
      def box(extra = {})
        inner = safe_join([ start_icon_tag, lane, end_lane ].compact)
        element_tag(:div, inner, **Poetry::Core::HTML::Attributes.merged(element_attributes(:box), extra).symbolize_keys)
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

      def lane
        element_tag(:div, safe_join([ token, input_tag ]), **element_attributes(:lane))
      end

      # The chosen item as a token, its button the field's tab stop while
      # it shows: named by the field's label and the value, described as
      # the input is. Rendered always and shown by the root's state; with
      # nothing chosen it holds the field's label until a choice writes
      # the chosen one.
      def token
        attrs = {
          label: chosen&.label || label, size:, disabled:,
          "aria-labelledby" => "#{id}-token-field #{id}-token-value", "aria-describedby" => described_by,
          data: { action: "keydown->#{IDENTIFIER}#tokenKeydown" }
        }
        render(Community::AstryxComponentToken::Component.new(**attrs))
      end

      def input_tag
        attrs = {
          "type" => "text", "role" => "combobox", "autocomplete" => "off", "autocorrect" => "off", "spellcheck" => "false",
          "enterkeyhint" => "search", "aria-autocomplete" => "list", "aria-expanded" => "false", "aria-controls" => list_id,
          "placeholder" => placeholder, "tabindex" => ("-1" if chosen), "autofocus" => (true if autofocus)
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
        parts = [ clear_button, (status_glyph(status, status_message) if status), *glyph_templates ].compact
        return if parts.empty?

        element_tag(:div, safe_join(parts), **element_attributes(:end))
      end

      def clear_button
        return if disabled || !clear

        attrs = element_attributes(:clear, { "type" => "button" }).symbolize_keys
        render(Poetry::Ui::Button::Component.new(variant: :ghost, size: :"icon-xs", label: say(:clear), **attrs)) do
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

      def value_field
        return if name.blank?

        element_tag(:input, **element_attributes(:value, { "type" => "hidden", "name" => name, "value" => chosen&.id.to_s }))
      end

      # The menu: a manual popover the controller shows in the top layer,
      # placed under the field by Poetry's popper, holding the listbox.
      def menu
        attrs = { "id" => "#{id}-menu", "popover" => "manual", "data-closed" => "", "hidden" => true }
        element_tag(:div, list, **element_attributes(:menu, attrs))
      end

      def list
        attrs = { "id" => list_id, "role" => "listbox", "aria-label" => label }
        element_tag(:div, safe_join([ empty_option, *rows ]), **element_attributes(:list, attrs))
      end

      def empty_option
        attrs = { "role" => "option", "aria-disabled" => "true", "aria-selected" => "false", "hidden" => true }
        element_tag(:div, empty_text.presence || say(:empty), **element_attributes(:empty, attrs))
      end

      def rows
        index = -1
        sections.flat_map do |heading, members|
          next [] if members.empty?

          options = members.map { |item| option(item, index += 1) }
          next options unless heading

          title = element_tag(:div, heading, **element_attributes(:heading, { "aria-hidden" => "true" }))
          [ element_tag(:div, safe_join([ title, *options ]), **element_attributes(:group, { "role" => "group", "aria-label" => heading })) ]
        end
      end

      def option(item, index)
        selected = chosen&.id == item.id
        attrs = {
          "data-slot" => "autocomplete-item", "id" => "#{id}-option-#{index}", "role" => "option",
          "aria-selected" => selected.to_s, "data-value" => item.id, "data-label" => [ item.label, *item.keywords ].join("\n"),
          "data-selected" => ("" if selected), "data-disabled" => ("" if item.disabled),
          "aria-disabled" => ("true" if item.disabled)
        }
        check = element_tag(:span, render(Poetry::Ui::Icon::Component.new(name: :check)), **element_attributes(:check, { "aria-hidden" => "true" }))
        element_tag(:div, safe_join([ item_content(item), check ]), **element_attributes(:option, attrs.compact))
      end

      # The original's TypeaheadItem: the start (an icon or the host's
      # content), then the label over the description.
      def item_content(item)
        start = if item.start then item.start
        elsif item.icon then render(Poetry::Ui::Icon::Component.new(name: item.icon))
        end
        start_tag = element_tag(:span, start, **element_attributes(:item_start, { "aria-hidden" => "true" })) if start
        words = safe_join([
          element_tag(:span, item.label, **element_attributes(:item_label)),
          (element_tag(:span, item.description, **element_attributes(:item_description)) if item.description)
        ].compact)
        text = element_tag(:span, words, **element_attributes(:item_text))
        element_tag(:span, safe_join([ start_tag, text ].compact), **element_attributes(:item))
      end

      def live_region
        element_tag(:span, "", **element_attributes(:live, { "aria-live" => "polite", "aria-atomic" => "true" }))
      end

      # The token's name: the field's label, then the chosen label.
      def token_names
        safe_join([
          content_tag(:span, label, id: "#{id}-token-field", hidden: true),
          element_tag(:span, chosen&.label.to_s, **element_attributes(:value_name, { "id" => "#{id}-token-value", "hidden" => true }))
        ])
      end

      def disabled_reason
        return unless disabled_message?

        content_tag(:span, disabled_message, id: "#{id}-disabled-reason", hidden: true)
      end

      def say(key, **values)
        t("community.astryx_component_typeahead.#{key}", default: ENGLISH.fetch(key), **values)
      end
    end
  end
end
