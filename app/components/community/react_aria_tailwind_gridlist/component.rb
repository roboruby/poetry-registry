# frozen_string_literal: true

module Community
  module ReactAriaTailwindGridlist
    # A list of rows (role=grid) in React Aria's Tailwind look: a 200px
    # bordered column, or a 500px row when orientation: :horizontal, with
    # optional sections under translucent headers. Rows can be selected one
    # at a time or several at once; either way each row carries a checkbox
    # before its text, and a selected row takes a tinted fill and edge. The
    # list is one Tab stop: the arrows along its axis, Home and End move
    # focus, typing jumps to a matching row, Space, Enter or a click
    # toggles, Escape clears and Ctrl or Cmd+A selects everything in
    # multiple mode. Selection shows at once and is dispatched as
    # community--react-aria-css-gridlist:change; with name: it is also
    # submitted through hidden fields. A row shows its label, or any
    # content: given (a second line, a button); controls in a row keep
    # their own clicks and keys, and in a vertical list Right and Left move
    # into and through them. With actions: true a click or Enter on a row
    # performs its action while nothing is selected, dispatched as
    # community--react-aria-tailwind-gridlist:action.
    #
    # Selection, typeahead and hidden fields are the merged
    # react-aria-css-gridlist controller, attached to these rows; row
    # actions and controls in rows are this item's own controller, which
    # takes a press before it.
    #
    # Adapted from React Aria's tailwind-gridlist (Apache-2.0, Copyright
    # Adobe), https://github.com/adobe/react-spectrum. GridList,
    # GridListItem and GridListHeader become one server-rendered list from
    # data. The selection checkbox is Poetry's checkbox under the merged
    # react-aria-tailwind-checkbox restyle; tailwind-utils' focus ring is
    # Poetry's outline-ring, inline.
    #
    # @example A multiple-select list
    #   <%= react_aria_tailwind_gridlist(label: "Flavors", selection_mode: :multiple, selected: ["mint"],
    #         items: [{ value: "chocolate", label: "Chocolate" }, { value: "mint", label: "Mint" }]) %>
    class Component < Poetry::Core::Component
      helper :react_aria_tailwind_gridlist

      SELECTION_MODES = %i[none single multiple].freeze
      ORIENTATIONS = %i[vertical horizontal].freeze

      AGENT_RULES = [
        "items: is an array of { value:, label:, disabled: } hashes; a { section:, items: [...] } hash groups rows under a header.",
        "A row's content: (HTML, from capture or render) is shown in place of its label; label: still names the row and drives typeahead.",
        "actions: true makes a click or Enter on a row dispatch community--react-aria-tailwind-gridlist:action (detail.value) while nothing is selected; once a row is selected a click toggles and Enter does nothing, and Space and the checkbox always toggle.",
        "Always pass label: so the grid has an accessible name.",
        "selection_mode: :single or :multiple makes rows selectable, each with a checkbox; selected: lists the selected values.",
        "Listen for community--react-aria-css-gridlist:change (detail.values) or pass name: to submit the selection in a form."
      ].freeze

      use_stimulus do
        on :root do
          # First, so it can keep a press that is its own (a row's action, a
          # control inside a row) from the selection controller after it.
          controller :"community--react-aria-tailwind-gridlist" do
            register
            value :actions
            value :selection_mode
            value :orientation
            action :press, on: :click
            action :keydown, on: :keydown
          end
          controller :"community--react-aria-css-gridlist" do
            register
            value :selection_mode
            value :layout
            value :name
            action :keydown, on: :keydown
            action :press, on: :click
          end
          behavior :roving_focus, orientation: :option, loop: false
        end
      end

      option :items, ActiveModel::Type::Value.new, default: [].freeze,
                     doc: "The rows: { value:, label:, disabled:, content: } hashes (content: is HTML shown in place of the label), " \
                          "or { section:, items: [...] } hashes for a group under a header."
      option :actions, :boolean, default: false,
                       doc: "Rows have an action: a click or Enter on a row dispatches community--react-aria-tailwind-gridlist:action while nothing is selected."
      option :selection_mode, :symbol, default: :none, doc: "none, single or multiple."
      option :selected, :list, default: -> { [] }, doc: "The selected values."
      option :orientation, :string, default: "vertical", doc: "vertical (a 200px column) or horizontal (a scrolling row)."
      option :label, :string, doc: "The grid's accessible name."
      option :name, :string, doc: "A form field name; the selection is submitted as hidden fields (name[] when multiple)."
      option :empty_text, :string, default: "No results.", doc: "What an empty grid says."

      # The merged css grid list controller drives the rows: "list" makes Up
      # and Down step to the neighbour (vertical); "grid" finds no row above
      # or below a single row, so Up and Down stay put (horizontal).
      def layout = orientation == "horizontal" ? "grid" : "list"

      validates :selection_mode, inclusion: { in: SELECTION_MODES }
      validates :orientation, inclusion: { in: ORIENTATIONS.map(&:to_s) }

      part "react-aria-tailwind-gridlist", "The role=grid root - selection, typeahead and roving focus ride here",
           states: { "data-orientation" => { condition: "always", values: ORIENTATIONS.map(&:to_s) },
                     "data-empty" => "the grid has no rows" }
      part "react-aria-tailwind-gridlist-section", "A role=rowgroup of rows under a header"
      part "react-aria-tailwind-gridlist-header", "A section's translucent header: a row holding the rowheader that names the section"
      part "react-aria-tailwind-gridlist-item", "One row (role=row); it wears data-slot react-aria-css-gridlist-item, the merged controller's item seam",
           states: { "data-selected" => "the row is selected (controller-written with aria-selected)",
                     "data-disabled" => "the row cannot be focused or selected",
                     "data-value" => "always - the row's value" }
      part "react-aria-tailwind-gridlist-selection", "The checkbox holder before the text"
      part "react-aria-tailwind-gridlist-fields", "The hidden fields under name: (data-slot react-aria-css-gridlist-fields, the merged controller's seam)"

      def root_attributes
        attrs = { "role" => "grid", "data-orientation" => orientation }
        attrs["aria-label"] = label if label.present?
        attrs["aria-multiselectable"] = "true" if selection_mode == :multiple
        if entries.empty?
          attrs["data-empty"] = "true"
          attrs["tabindex"] = "0"
        end
        super(attrs)
      end

      private

      def entries = Array(items).map { |entry| entry.to_h.symbolize_keys }

      def section?(entry) = entry.key?(:section)

      def section_items(entry) = Array(entry[:items]).map { |item| item.to_h.symbolize_keys }

      def flat_items = entries.flat_map { |entry| section?(entry) ? section_items(entry) : [ entry ] }

      def selected_values
        @selected_values ||= begin
          values = Array(selected).map(&:to_s)
          case selection_mode
          when :none then []
          when :single then values.first(1)
          else values
          end
        end
      end

      def selected?(item) = selected_values.include?(item[:value].to_s)

      def tab_stop
        @tab_stop ||= begin
          enabled = flat_items.reject { _1[:disabled] }
          (enabled.find { selected?(_1) } || enabled.first)&.dig(:value).to_s
        end
      end

      def header_id(index) = "#{@base_id ||= poetry_instance_id("react-aria-tailwind-gridlist")}-section-#{index}"

      def item_attributes(item)
        value = item[:value].to_s
        attrs = { "role" => "row", "data-slot" => "react-aria-css-gridlist-item",
                  "class" => css(orientation == "horizontal" ? :item_horizontal : :item_vertical),
                  "data-value" => value, "data-text-value" => item[:label],
                  "data-poetry-collection-item" => "" }
        # Named by its text alone, as the original's row (its aria-label is
        # the text value); the checkbox's label would otherwise join it.
        attrs["aria-label"] = item[:label].to_s if item[:label].present?
        attrs["aria-selected"] = selected?(item).to_s unless selection_mode == :none
        attrs["data-selected"] = "" if selected?(item)
        if item[:disabled]
          attrs["aria-disabled"] = "true"
          attrs["data-disabled"] = ""
        else
          attrs["tabindex"] = value == tab_stop ? "0" : "-1"
        end
        attrs
      end

      # One row: the checkbox (when selectable) and the text, or the row's
      # content: in its place, in the row's one gridcell (display: contents,
      # as React Aria renders it).
      def item_tag(item)
        parts = []
        unless selection_mode == :none
          box = Poetry::Ui::Checkbox::Component.new(checked: selected?(item), disabled: item[:disabled] || false,
                                                    label: "Select #{item[:label]}", tabindex: "-1")
          parts << tag.span(render(box), data: { slot: "react-aria-tailwind-gridlist-selection" },
                                         class: "react-aria-tailwind-checkbox #{css(:selection)}")
        end
        parts << (item[:content].presence || item[:label].to_s)
        tag.div(tag.div(safe_join(parts), role: "gridcell", class: css(:cell)), **item_attributes(item))
      end

      def field_name = selection_mode == :multiple ? "#{name}[]" : name

      private :entries, :section?, :section_items, :flat_items, :selected_values, :selected?, :tab_stop,
              :header_id, :item_attributes, :item_tag, :field_name
    end
  end
end
