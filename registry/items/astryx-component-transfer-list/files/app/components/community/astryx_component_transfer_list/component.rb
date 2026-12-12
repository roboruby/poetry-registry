# frozen_string_literal: true

module Community
  module AstryxComponentTransferList
    # Two lists for choosing and ordering values: Selected first, then
    # Available, beside one divider, stacked in a narrow container. Each
    # row ends in a ghost square that moves it: a plus adds it to the end of
    # Selected, an X removes it back to its place in the catalog.
    #
    # options: is the whole catalog, hashes of value:, label:,
    # description:, group:, transfer_disabled: and disabled_message:;
    # value: is the selected values in order. A transfer-disabled option
    # stays in its panel and its button says why in a tooltip. search: adds
    # one field that filters both panels by label, description and group;
    # select_all: adds Add all and clear: adds Clear, both skipping
    # transfer-disabled options. Available rows sit under their group's
    # heading, ungrouped first under Other. Every move is announced
    # politely and dispatches community--astryx-component-transfer-list:change
    # with { value }. With name: the value posts as name[], after a blank
    # name[], in its order. disabled: moves nothing; every control keeps
    # its tab stop.
    #
    # A block draws a row's content in place of its label (the original's
    # renderOption): it takes the option hash. row_attributes: is a proc
    # given the option and the side (:selected or :available) whose hash
    # lands on that row's <li>.
    #
    # Inside astryx_component_complex_selector the value is a draft: a
    # footer control carrying selector.apply_attributes commits it (the
    # selector's choose event, so its hidden field and change event follow),
    # and the panel closing any other way puts the list back on the
    # committed value. Any choose in that panel carrying the list's value
    # joined by commas commits it too: a host's script that answers each
    # move with { value, label, close: false } commits it with the panel
    # left open, and a close then keeps it.
    #
    # Adapted from Astryx's TransferList (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/TransferList/TransferList.tsx, moveValue.ts and
    # tokens.stylex.ts at v0.7.22, the focus move from
    # utils/useFocusLeavingChange.ts and the groups from
    # utils/groupItems.ts. Its reorderable rows are not ported.
    #
    # @example Table columns with search, Add all and Clear
    #   <%= astryx_component_transfer_list(id: "columns", name: "columns", label: "Table columns", search: true,
    #                                      select_all: true, clear: true, value: %w[name status],
    #                                      options: [ { value: "name", label: "Name", transfer_disabled: true,
    #                                                   disabled_message: "Name is always shown" },
    #                                                 { value: "status", label: "Status" },
    #                                                 { value: "owner", label: "Owner", group: "People" } ]) %>
    # @example Saved views in a complex selector, committed by Apply
    #   <%= astryx_component_complex_selector(id: "view", label: "View options", label_hidden: true, trigger_label: "View options") do |selector| %>
    #     <%= astryx_component_transfer_list(label: "Visible fields", label_hidden: true, options: fields, value: visible,
    #                                        selected_label: "Visible fields", available_label: "Available fields") %>
    #     <%= poetry_button(variant: :ghost, **selector.close_attributes) { "Cancel" } %>
    #     <%= poetry_button(**selector.apply_attributes) { "Apply" } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_transfer_list

      IDENTIFIER = "community--astryx-component-transfer-list"
      ROW = "data-astryx-component-transfer-list-row"
      SIDE = "data-astryx-component-transfer-list-side"
      ACTION = "data-astryx-component-transfer-list-action"
      BULK = "data-astryx-component-transfer-list-bulk"
      GROUP = "data-astryx-component-transfer-list-group"
      EMPTY = "data-astryx-component-transfer-list-empty"
      # The key of the ungrouped options' heading; named groups are g1, g2...
      UNGROUPED = "g0"
      SIDES = %i[selected available].freeze

      # The original's English, the default of each lookup. The
      # announcements are one string per count: _one for 1, _other else.
      ENGLISH = {
        selected_label: "Selected", available_label: "Available", ungrouped: "Other",
        search_placeholder: "Search…", search_label: "Search %{label}",
        selected_empty: "No selected options", available_empty: "No available options", no_results: "No results",
        clear: "Clear", add_all: "Add all", add: "Add %{label}", remove: "Remove %{label}",
        transfer_disabled: "%{label} cannot be moved",
        added_one: "%{label} added. %{count} item selected.", added_other: "%{label} added. %{count} items selected.",
        removed_one: "%{label} removed. %{count} item selected.", removed_other: "%{label} removed. %{count} items selected.",
        bulk_added_one: "%{count} item added.", bulk_added_other: "%{count} items added.",
        bulk_removed_one: "%{count} item removed.", bulk_removed_other: "%{count} items removed.",
        found_one: "%{count} item found.", found_other: "%{count} items found."
      }.freeze
      # The words the controller fills in the browser.
      ANNOUNCED = %i[added_one added_other removed_one removed_other bulk_added_one bulk_added_other
                     bulk_removed_one bulk_removed_other found_one found_other].freeze

      AGENT_RULES = [
        "options: is the whole catalog, hashes of value:, label:, description:, group:, transfer_disabled:, " \
        "disabled_message:; value: is the selected values in order, and values are unique.",
        "Listen for community--astryx-component-transfer-list:change (detail { value }) to act on a move; " \
        "set the value with a button's command \"--value\" (value: the JSON array) or the value attribute.",
        "Give it name: to post the value as name[], in its order; a blank name[] comes first.",
        "Inside astryx_component_complex_selector, a footer control with **selector.apply_attributes commits the value; " \
        "never wire your own Apply."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER do
            register
            value :value, from: :value_list
            value :options, from: :option_list
            value :words, from: :words
            value :name, from: :post_name
            value :disabled
            value :trigger_label, if: -> { trigger_label.present? }
            action :press, on: :click
            action :search, on: "community--astryx-component-text-input:change"
            action :command, on: :command
          end
        end
        on(:controls) { controller(IDENTIFIER) { target :controls } }
        on(:panel) { controller(IDENTIFIER) { target :panel } }
        on(:rows) { controller(IDENTIFIER) { target :rows } }
        on(:empty) { controller(IDENTIFIER) { target :empty } }
        on(:values) { controller(IDENTIFIER) { target :values } }
        on(:live) { controller(IDENTIFIER) { target :live } }
      end

      option :label, :string, required: true, doc: "Names the whole control; always rendered for assistive technology."
      option :id, :string, doc: "The root's DOM id (a command button's commandfor); every other id starts with it."
      option :label_hidden, :boolean, default: false, doc: "Keeps the label for assistive technology only."
      option :description, :string, doc: "Supporting text under the label, which also describes the control."
      option :options, ActiveModel::Type::Value.new,
             doc: "The catalog: hashes of value:, label:, description: (searched, not shown), group:, " \
                  "transfer_disabled: and disabled_message:."
      option :value, ActiveModel::Type::Value.new, doc: "The selected values, in their order (an array)."
      option :name, :string, doc: "The form name: the value posts as name[], after a blank name[], in its order."
      option :disabled, :boolean, default: false,
                                  doc: "Moves nothing: every button, Clear, Add all and the search hold, and keep their tab stops."
      option :selected_label, :string, doc: "The Selected panel's heading and name (\"Selected\")."
      option :available_label, :string, doc: "The Available panel's heading and name (\"Available\")."
      option :search, :boolean, default: false, doc: "One search field that filters both panels by label, description and group."
      option :search_label, :string, doc: "The search field's name (\"Search <label>\")."
      option :search_placeholder, :string, doc: "The search field's placeholder (\"Search…\")."
      option :select_all, :boolean, default: false, doc: "Shows Add all, which adds every option that can move."
      option :clear, :boolean, default: false, doc: "Shows Clear, which removes every selected option that can move."
      option :selected_empty_text, :string, doc: "Shown in an empty Selected panel (\"No selected options\")."
      option :available_empty_text, :string, doc: "Shown in an empty Available panel (\"No available options\")."
      option :empty_search_text, ActiveModel::Type::Value.new,
             doc: "Shown in a panel the search empties (\"No results\"); markup the host marks safe renders as it is."
      option :trigger_label, :string,
             doc: "Inside a complex selector: what its trigger shows after Apply, %{count} the number selected; " \
                  "without it the trigger keeps its label."
      option :row_attributes, ActiveModel::Type::Value.new,
             doc: "A proc given (option, side) whose hash of attributes lands on that row's <li>."

      part "astryx-component-transfer-list", "The role=group named by the label: heading, search, the two panels, " \
                                             "the posted values and the live region",
           states: { "data-disabled" => "set when disabled: is" }
      part "astryx-component-transfer-list-heading", "The label and the description, 12px in"
      part "astryx-component-transfer-list-controls", "The search row, 12px of inset round the text input item"
      part "astryx-component-transfer-list-panels", "The two panels side by side, stacked under 40rem"
      part "astryx-component-transfer-list-panel", "A panel: a role=group named by its heading, focusable from script",
           states: { "data-side" => { condition: "always", values: SIDES.map(&:to_s) } }
      part "astryx-component-transfer-list-panel-header", "A panel's heading with its Clear or Add all, ruled under"
      part "astryx-component-transfer-list-panel-body", "A panel's rows or its empty text, between the min and max block " \
                                                        "sizes (--transfer-list-panel-min-block-size, -max-)"
      part "astryx-component-transfer-list-rows", "Around a panel's list item list, hidden while no row shows",
           states: { "data-side" => { condition: "always", values: SIDES.map(&:to_s) } }
      part "astryx-component-transfer-list-group", "An Available group's heading, a role=presentation row of the list"
      part "astryx-component-transfer-list-empty", "A panel's empty text, shown while no row shows",
           states: { "data-side" => { condition: "always", values: SIDES.map(&:to_s) } }
      part "astryx-component-transfer-list-values", "With name:, the hidden name[] fields, a blank one first"
      part "astryx-component-transfer-list-live", "The polite region that says each move and the search count"

      # Keeps the block, which draws a row's content and takes the option.
      # @api private
      def render_in(view_context, &block)
        @option_block = block
        super
      end

      # Refuses an option without a value or a label, and a value twice.
      # @api private
      def before_render
        catalog.each do |option|
          raise ArgumentError, "astryx_component_transfer_list options need value: and label: (#{option.inspect})" if option[:value].blank? || option[:label].blank?
        end
        values = catalog.map { it[:value] }
        raise ArgumentError, "astryx_component_transfer_list option values must be unique" if values.uniq.size != values.size
      end

      # The heading, the search, the panels, the posted values and the live
      # region.
      # @api private
      def call
        element_tag(:div, safe_join([ heading, controls, panels, values_tag, live_tag ].compact), **root_attributes)
      end

      # The root's attributes: the group, named by the label and described
      # by the description.
      def root_attributes
        attrs = { "id" => root_id, "role" => "group", "aria-labelledby" => label_id,
                  "aria-describedby" => (description_id if description.present?),
                  "data-disabled" => ("true" if disabled) }
        super(attrs.compact)
      end

      # The root's id, which every other id starts with.
      def root_id = @root_id ||= id.presence || poetry_instance_id("astryx-component-transfer-list")

      # The selected values, in order, as strings.
      # @api private
      def value_list = @value_list ||= Array(value).map(&:to_s).uniq

      # The catalog for the controller: each value, label, searchable text,
      # group key and whether it can move.
      # @api private
      def option_list
        catalog.map do |option|
          { value: option[:value], label: option[:label], text: searchable(option), group: group_key(option[:group]),
            fixed: fixed?(option) }
        end
      end

      # The name the value posts under; none while disabled.
      # @api private
      def post_name = disabled ? "" : name.to_s

      # The announcements, their slots left for the controller.
      # @api private
      def words
        ANNOUNCED.to_h { [ it, say(it, label: "%{label}", count: "%{count}") ] }
      end

      private

      # The catalog, each option a hash with symbol keys and a string value.
      def catalog
        @catalog ||= Array(options).map do |option|
          hash = option.to_h.symbolize_keys
          hash.merge(value: hash[:value].to_s)
        end
      end

      def label_id = "#{root_id}-label"
      def description_id = "#{root_id}-description"
      def heading_id(side) = "#{root_id}-#{side}-heading"

      def chosen = @chosen ||= value_list.to_set

      def fixed?(option) = disabled || ActiveModel::Type::Boolean.new.cast(option[:transfer_disabled]) || false

      # The original matches the label, a string description and the group.
      def searchable(option)
        description = option[:description].is_a?(String) ? option[:description] : ""
        [ option[:label].to_s, description, option[:group].to_s ].join("\n")
      end

      # The groups in the original's order: ungrouped first, then each
      # group where its first option sits in the catalog.
      def groups
        @groups ||= begin
          loose, named = catalog.group_by { it[:group].presence&.to_s }.partition { |name, _| name.nil? }
          loose + named
        end
      end

      def group_key(name)
        name = name.presence&.to_s
        return UNGROUPED unless name

        "g#{groups.map(&:first).compact.index(name) + 1}"
      end

      def grouped? = catalog.any? { it[:group].present? }

      # A row shows on its side, as the original renders it.
      def shown?(option, side) = side == :selected ? chosen.include?(option[:value]) : !chosen.include?(option[:value])

      def side_label(side)
        side == :selected ? selected_label.presence || say(:selected_label) : available_label.presence || say(:available_label)
      end

      def heading
        title = if label_hidden
                  render(Community::AstryxComponentVisuallyHidden::Component.new(id: label_id)) { label }
        else
                  render(Community::AstryxComponentText::Component.new(type: :label, display: :block, id: label_id)) { label }
        end
        if description.present?
          about = render(Community::AstryxComponentText::Component.new(type: :supporting, display: :block, id: description_id)) do
            description
          end
        end
        element_tag(:div, safe_join([ title, about ].compact), **element_attributes(:heading))
      end

      # The search: the text input item, its label hidden, a search icon at
      # its start and a clear button while text is set.
      def controls
        return unless search

        input = render(Community::AstryxComponentTextInput::Component.new(
                         id: "#{root_id}-search", label: search_label.presence || say(:search_label, label:), label_hidden: true,
                         placeholder: search_placeholder.presence || say(:search_placeholder), type: :search,
                         start_icon: :search, clear: true, disabled:
                       ))
        element_tag(:div, input, **element_attributes(:controls))
      end

      def panels
        element_tag(:div, safe_join(SIDES.map { panel(it) }), **element_attributes(:panels))
      end

      # A panel: its heading and bulk action over its rows or its empty text.
      def panel(side)
        header = element_tag(:div, safe_join([ panel_heading(side), bulk(side) ].compact), **element_attributes(:panel_header))
        body = element_tag(:div, safe_join([ rows(side), empty(side) ]), **element_attributes(:panel_body))
        attrs = { "data-side" => side.to_s, "role" => "group", "aria-labelledby" => heading_id(side), "tabindex" => "-1" }
        element_tag(:div, safe_join([ header, body ]), **element_attributes(:panel, attrs))
      end

      def panel_heading(side)
        render(Community::AstryxComponentText::Component.new(type: :label, color: :secondary, id: heading_id(side))) { side_label(side) }
      end

      # Clear over Selected, Add all over Available: the link item as a
      # button, aria-disabled while it has nothing to move.
      def bulk(side)
        kind = side == :selected ? :clear : :add_all
        return unless side == :selected ? clear : select_all

        able = side == :selected ? can_clear? : can_add_all?
        attrs = { BULK => kind.to_s.dasherize, "aria-disabled" => ("true" unless able) }.compact
        render(Community::AstryxComponentLink::Component.new(**attrs)) { say(kind) }
      end

      def can_clear? = value_list.any? { |item| (option = by_value[item]) && !fixed?(option) }
      def can_add_all? = catalog.any? { !fixed?(it) && !chosen.include?(it[:value]) }
      def by_value = @by_value ||= catalog.index_by { it[:value] }

      # A panel's rows in the list item's compact list, named by the panel's
      # heading through a hidden header, as the original's. Selected holds a
      # row for every option, the chosen ones first in the value's order;
      # Available holds them in their groups.
      def rows(side)
        shown = catalog.any? { shown?(it, side) }
        list = render(Community::AstryxComponentList::Component.new(density: :compact)) do |rows_list|
          rows_list.with_heading { render(Community::AstryxComponentVisuallyHidden::Component.new) { side_label(side) } }
          side == :selected ? selected_rows(rows_list) : available_rows(rows_list)
        end
        element_tag(:div, list, **element_attributes(:rows, { "data-side" => side.to_s, "hidden" => !shown }))
      end

      def selected_rows(list)
        chosen_options = value_list.filter_map { by_value[it] }
        safe_join((chosen_options + (catalog - chosen_options)).map { row(list, it, :selected) })
      end

      def available_rows(list)
        shown_groups = groups.select { |_, members| members.any? { shown?(it, :available) } }
        parts = groups.flat_map do |name, members|
          heading = group_heading(name, shown_groups.any? { |shown_name, _| shown_name == name } && (name || shown_groups.size > 1)) if grouped?
          [ heading, *members.map { row(list, it, :available) } ].compact
        end
        safe_join(parts)
      end

      def group_heading(name, visible)
        text = render(Community::AstryxComponentText::Component.new(weight: :bold, color: :primary)) { name || say(:ungrouped) }
        attrs = { "role" => "presentation", GROUP => group_key(name), "hidden" => !visible }
        element_tag(:li, text, **element_attributes(:group, attrs))
      end

      # One row: the list item's <li>, its label (or the block's content)
      # and its Add or Remove button at the end. A disabled list's selected
      # rows are disabled rows, as the original's.
      def row(list, option, side)
        own = { ROW => option[:value], SIDE => side.to_s, "hidden" => !shown?(option, side) }
        extra = row_attributes.respond_to?(:call) ? row_attributes.call(option, side) : nil
        attrs = Poetry::Core::HTML::Attributes.merged(extra, own)
        rich = rich_label(option)
        list.item(label: option[:label], disabled: side == :selected && disabled, **attrs) do |item|
          item.with_end_content { action(option, side) }
          rich
        end
      end

      def rich_label(option)
        return unless @option_block

        helpers.capture(option, &@option_block).presence
      end

      # The row's ghost square: Add or Remove, named for the option. One
      # that cannot move is aria-disabled and keeps its tab stop, with the
      # reason in Poetry's tooltip on hover and focus.
      def action(option, side)
        add = side == :available
        attrs = { ACTION => side.to_s, "aria-disabled" => ("true" if fixed?(option)) }.compact
        name = say(add ? :add : :remove, label: option[:label])
        icon = render(Poetry::Ui::Icon::Component.new(name: add ? :plus : :x))
        unless fixed?(option)
          return render(Poetry::Ui::Button::Component.new(variant: :ghost, size: :"icon-sm", label: name, **attrs)) { icon }
        end

        render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, delay_duration: 200, class: "contents",
                                                  content_class: "astryx-component-tooltip")) do |tip|
          tip.with_trigger(variant: :ghost, size: :"icon-sm", label: name, **attrs) { icon }
          reason(option)
        end
      end

      # The option's own message names its constraint; a disabled list's
      # rows say only that they cannot move.
      def reason(option)
        message = option[:disabled_message].presence unless disabled
        message || say(:transfer_disabled, label: option[:label])
      end

      # A panel's empty text: its own words, or the search's while a query
      # is set.
      def empty(side)
        own = side == :selected ? selected_empty_text.presence || say(:selected_empty) : available_empty_text.presence || say(:available_empty)
        texts = [ [ "none", own, false ], [ "search", empty_search_text.presence || say(:no_results), true ] ].map do |kind, words, hidden|
          text = render(Community::AstryxComponentText::Component.new(type: :supporting, color: :secondary)) { words }
          element_tag(:span, text, EMPTY => kind, hidden:)
        end
        attrs = { "data-side" => side.to_s, "hidden" => catalog.any? { shown?(it, side) } }
        element_tag(:div, safe_join(texts), **element_attributes(:empty, attrs))
      end

      # The blank name[] and one name[] per value, in order.
      def values_tag
        return if post_name.blank?

        fields = [ "", *value_list ].map do |item|
          element_tag(:input, type: "hidden", name: "#{post_name}[]", value: item, autocomplete: "off")
        end
        element_tag(:span, safe_join(fields), **element_attributes(:values))
      end

      def live_tag
        element_tag(:span, "", **element_attributes(:live, { "aria-live" => "polite", "aria-atomic" => "true" }))
      end

      def say(key, **values)
        t("community.astryx_component_transfer_list.#{key}", default: ENGLISH.fetch(key), **values)
      end
    end
  end
end
