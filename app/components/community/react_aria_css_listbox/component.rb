# frozen_string_literal: true

module Community
  module ReactAriaCssListbox
    # An always-visible list of options (role=listbox): items with a label
    # and an optional description, optional sections under sticky headers,
    # single, multiple or no selection, disabled items, an empty state and a
    # load-more spinner. The list is one Tab stop; arrows, Home and End move
    # focus (Poetry's roving focus), typing jumps to a matching label, and
    # Space, Enter or a click toggles the focused item. Selection shows at
    # once and is dispatched as community--react-aria-css-listbox:change;
    # with name: it is also submitted through hidden fields. The dropdown
    # variant is the borderless list that sits in a popover, highlighting
    # the item under the pointer and marking selected items with a check.
    #
    # layout: :grid and orientation: :horizontal lay the default list out as
    # the original's stack and grid layouts do: a row, two columns, or two
    # rows of 160px columns; the arrow keys follow the layout. An item with
    # href: is a link (it navigates and is never selected); actions: true
    # makes every item act; both dispatch community--react-aria-css-listbox:action.
    # load_more: true ends the list with a sentinel: when it scrolls near
    # view the list dispatches community--react-aria-css-listbox:load-more
    # and shows the spinner until options arrive before the sentinel.
    #
    # Adapted from React Aria's css-listbox (Apache-2.0, Copyright Adobe),
    # https://github.com/adobe/react-spectrum. The React version is
    # composed from ListBox, ListBoxItem, ListBoxSection, Header and Text;
    # this one renders the whole list on the server from data. The
    # load-more spinner composes react-aria-css-progresscircle.
    #
    # @example A single-select list
    #   <%= react_aria_css_listbox(label: "Animals", selection_mode: :single, selected: ["cat"],
    #         items: [{ value: "cat", label: "Cat" }, { value: "dog", label: "Dog", description: "Loyal" }]) %>
    class Component < Poetry::Core::Component
      helper :react_aria_css_listbox

      SELECTION_MODES = %i[none single multiple].freeze
      VARIANTS = %i[default dropdown].freeze
      LAYOUTS = %i[stack grid].freeze
      ORIENTATIONS = %i[vertical horizontal].freeze

      AGENT_RULES = [
        "items: is an array of { value:, label:, description:, disabled: } hashes; a { section:, items: [...] } hash groups items under a header.",
        "Always pass label: so the listbox has an accessible name.",
        "selection_mode: :single or :multiple makes items selectable; selected: lists the selected values.",
        "Listen for community--react-aria-css-listbox:change (detail.values) or pass name: to submit the selection in a form.",
        "layout: :grid and orientation: :horizontal change the default variant's layout; the dropdown variant is always a vertical stack.",
        "href: on an item makes it a link; actions: true makes every item act: listen for community--react-aria-css-listbox:action (detail.value, detail.href).",
        "load_more: true dispatches community--react-aria-css-listbox:load-more as the end of the list nears view; insert the next options before its " \
        "[data-slot=\"react-aria-css-listbox-sentinel\"] element, and remove that element when nothing is left."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--react-aria-css-listbox" do
            register
            value :selection_mode
            value :variant
            value :name
            value :layout, from: :layout_value
            value :orientation, from: :orientation_value
            value :actions
            action :keydown, on: :keydown
            action :press, on: :click
            action :hover, on: :pointermove
          end
          behavior :roving_focus, orientation: { from: :roving_orientation }, loop: false
        end
      end

      style :variant, default: :default, required: true, variants: VARIANTS,
                      doc: ":default is the bordered stand-alone list; :dropdown the borderless list with check marks for a popover."

      option :items, ActiveModel::Type::Value.new, default: [].freeze,
                     doc: "The options: { value:, label:, description:, disabled: } hashes, or { section:, items: [...] } hashes for a group under a header."
      option :selection_mode, :symbol, default: :none, doc: "none, single or multiple."
      option :selected, :list, default: -> { [] }, doc: "The selected values."
      option :label, :string, doc: "The listbox's accessible name."
      option :name, :string, doc: "A form field name; the selection is submitted as hidden fields (name[] when multiple)."
      option :loading, :boolean, default: false, doc: "Shows the load-more spinner after the last item."
      option :empty_text, :string, default: "No results.", doc: "What an empty list says."
      option :layout, :symbol, default: :stack, doc: "stack (one item after another) or grid (two columns, or two rows when horizontal). Default variant only."
      option :orientation, :symbol, default: :vertical, doc: "vertical or horizontal: the stack's direction, or the grid's flow. Default variant only."
      option :actions, :boolean, default: false,
                       doc: "Every item acts: Enter, or a press while nothing is selected, dispatches the action event."
      option :load_more, :boolean, default: false,
                         doc: "Ends the list with a sentinel that dispatches the load-more event as it nears view, showing the spinner until options arrive."

      validates :selection_mode, inclusion: { in: SELECTION_MODES }
      validates :layout, inclusion: { in: LAYOUTS }
      validates :orientation, inclusion: { in: ORIENTATIONS }

      part "react-aria-css-listbox", "The role=listbox root - selection, typeahead and roving focus ride here",
           states: { "data-variant" => { condition: "always", values: VARIANTS.map(&:to_s) },
                     "data-layout" => { condition: "always", values: LAYOUTS.map(&:to_s) },
                     "data-empty" => "the list has no items" }
      part "react-aria-css-listbox-section", "A role=group of items under a header"
      part "react-aria-css-listbox-header", "A section's sticky header"
      part "react-aria-css-listbox-item", "One role=option (an a element when it has href:)",
           states: { "data-selected" => "the item is selected (controller-written with aria-selected)",
                     "data-disabled" => "the item cannot be focused or selected",
                     "data-value" => "always - the item's value" }
      part "react-aria-css-listbox-label", "An item's label"
      part "react-aria-css-listbox-description", "An item's description"
      part "react-aria-css-listbox-check", "The dropdown variant's check mark, shown on selected items"
      part "react-aria-css-listbox-loader", "The load-more row holding the progress circle; hidden while load_more: waits for nothing"
      part "react-aria-css-listbox-sentinel", "load_more: only - the mark whose nearing view asks for more options"
      part "react-aria-css-listbox-fields", "The hidden fields that submit the selection under name:"

      def root_attributes
        attrs = { "role" => "listbox", "data-variant" => variant, "data-layout" => layout_value }
        attrs["aria-orientation"] = "horizontal" if orientation_value == "horizontal"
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

      # The dropdown variant is always a vertical stack.
      def layout_value = variant == :dropdown ? "stack" : layout.to_s

      def orientation_value = variant == :dropdown ? "vertical" : orientation.to_s

      # The axis Poetry's roving focus moves along; the controller moves the
      # other one by position in a grid. A horizontal stack moves on all four
      # arrows, as the original's does.
      def roving_orientation
        horizontal = orientation_value == "horizontal"
        if layout_value == "grid" then horizontal ? "vertical" : "horizontal"
        else horizontal ? "both" : "vertical"
        end
      end

      def link?(item) = item[:href].present?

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

      # The item that holds the Tab stop: the first selected enabled item,
      # else the first enabled one.
      def tab_stop
        @tab_stop ||= begin
          enabled = flat_items.reject { _1[:disabled] }
          (enabled.find { selected?(_1) } || enabled.first)&.dig(:value).to_s
        end
      end

      def base_id = @base_id ||= poetry_instance_id("react-aria-css-listbox")

      def header_id(index) = "#{base_id}-section-#{index}"

      def item_attributes(item)
        value = item[:value].to_s
        attrs = { "role" => "option", "data-slot" => "react-aria-css-listbox-item", "class" => css(:"#{prefix}item"),
                  "data-value" => value, "data-text-value" => item[:text_value] || item[:label],
                  "data-poetry-collection-item" => "" }
        attrs["aria-selected"] = selected?(item).to_s unless selection_mode == :none || link?(item)
        attrs["data-selected"] = "" if selected?(item) && !link?(item)
        if item[:disabled]
          attrs["aria-disabled"] = "true"
          attrs["data-disabled"] = ""
        else
          attrs["tabindex"] = value == tab_stop ? "0" : "-1"
        end
        attrs
      end

      # One option: the check (dropdown), the label and the description. With
      # a description, the option is named by its label alone and described
      # by the description, as the original's label and description slots do.
      def item_tag(item)
        key = "#{base_id}-item-#{@item_index = (@item_index || 0) + 1}"
        described = item[:description].present?
        parts = []
        if variant == :dropdown
          parts << tag.span(render(Poetry::Ui::Icon::Component.new(name: :check)), data: { slot: "react-aria-css-listbox-check" }, class: css(:check), "aria-hidden": "true")
        end
        parts << tag.span(item[:label], id: ("#{key}-label" if described), data: { slot: "react-aria-css-listbox-label" }, class: css(:label))
        parts << tag.span(item[:description], id: "#{key}-description", data: { slot: "react-aria-css-listbox-description" }, class: css(:description)) if described
        attrs = item_attributes(item)
        attrs.merge!("aria-labelledby" => "#{key}-label", "aria-describedby" => "#{key}-description") if described
        if link?(item)
          attrs["href"] = item[:href] unless item[:disabled]
          return tag.a(safe_join(parts), **attrs)
        end
        tag.div(safe_join(parts), **attrs)
      end

      def prefix = variant == :dropdown ? "dropdown_" : ""

      def field_name = selection_mode == :multiple ? "#{name}[]" : name

      private :entries, :layout_value, :orientation_value, :roving_orientation, :link?,
              :section?, :section_items, :flat_items, :selected_values, :selected?, :tab_stop,
              :base_id, :header_id, :item_attributes, :item_tag, :prefix, :field_name
    end
  end
end
