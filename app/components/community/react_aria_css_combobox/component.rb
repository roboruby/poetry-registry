# frozen_string_literal: true

module Community
  module ReactAriaCssCombobox
    # A combo box: a text input with a chevron button and a list of options
    # in a popover below it. Typing filters the list; the button or the
    # arrow keys open the whole list; arrows move the highlight while focus
    # stays in the input, and Enter or a click picks. In single mode the
    # input shows the picked label and reverts to it on blur; in multiple
    # mode each pick toggles, the list stays open and a line under the field
    # names the selection. With name: the selection is submitted through
    # hidden fields (name[] when multiple). Options may be grouped into
    # sections under headers; allows_custom_value: keeps typed text that
    # matches no option as the value; src: loads the options from the host
    # as the visitor types. The popup opens in the browser's top layer, so
    # no ancestor's overflow clips it. The label, description and error are
    # Poetry's field in React Aria's form look (react-aria-css-form); the
    # popup wears react-aria-css-popover and the options react-aria-css-listbox's
    # dropdown items and section headers.
    #
    # Adapted from React Aria's css-combobox (Apache-2.0, Copyright Adobe),
    # https://github.com/adobe/react-spectrum. The React version is
    # ComboBox, Input, FieldButton, ComboBoxValue, Popover and DropdownListBox;
    # this one renders the whole field and list on the server from data.
    #
    # @example A single-select combo box
    #   <%= react_aria_css_combobox(label: "Favorite animal", placeholder: "Select an animal",
    #         items: [{ value: "cat", label: "Cat" }, { value: "dog", label: "Dog" }]) %>
    class Component < Poetry::Core::Component
      helper :react_aria_css_combobox

      SELECTION_MODES = %i[single multiple].freeze

      AGENT_RULES = [
        "items: is an array of { value:, label:, disabled: } hashes; a { section:, items: [...] } hash groups options under a header.",
        "allows_custom_value: true (single mode) keeps typed text that matches no option; the text is the value.",
        "src: is a URL answering JSON [{ value:, label:, disabled: }] for ?q=<typed text>; the options then come from the host.",
        "Always pass label: (the visible field label) so the input has an accessible name.",
        "selection_mode: :multiple toggles picks and shows the selection under the field; selected: lists the selected values.",
        "Listen for community--react-aria-css-combobox:change (detail.values) or pass name: to submit the selection in a form."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--react-aria-css-combobox" do
            register
            value :multiple
            value :custom, from: :custom_value?
            value :src
            value :query_param
          end
          behavior :popper, side: "bottom", align: "start", side_offset: 0
        end
        on :field do
          controller(:popper) { target :anchor }
        end
        on :input do
          controller :"community--react-aria-css-combobox" do
            target :input
            action :typed, on: :input
            action :keydown, on: :keydown
            action :blurred, on: :focusout
          end
        end
        on :button do
          controller :"community--react-aria-css-combobox" do
            target :button
            action :hold, on: :mousedown
            action :toggle, on: :click
          end
        end
        on :popover do
          controller :"community--react-aria-css-combobox" do
            target :popover
            action :hold, on: :mousedown
          end
          controller(:popper) { target :content }
        end
        on :item do
          controller :"community--react-aria-css-combobox" do
            action :press, on: :click
            action :hover, on: :pointermove
          end
        end
        on :announcer do
          controller(:"community--react-aria-css-combobox") { target :announcer }
        end
      end

      option :label, :string, doc: "The visible field label, the input's accessible name."
      option :items, ActiveModel::Type::Value.new, default: [].freeze,
                     doc: "The options: { value:, label:, disabled: } hashes, or { section:, items: [...] } hashes for a group under a header."
      option :selection_mode, :symbol, default: :single, doc: "single or multiple."
      option :selected, :list, default: -> { [] }, doc: "The selected values."
      option :placeholder, :string, doc: "The input's placeholder."
      option :description, :string, doc: "Help text under the field (hidden while an error shows)."
      option :error_message, :string, doc: "An error under the field; marks the field invalid."
      option :name, :string, doc: "A form field name; the selection is submitted as hidden fields (name[] when multiple)."
      option :open, :boolean, default: false, doc: "Server-renders the list open."
      option :disabled, :boolean, default: false, doc: "Disables the input and the button."
      option :value_placeholder, :string, default: "No items selected",
                                 doc: "Multiple only: what the selection line says while nothing is selected."
      option :allows_custom_value, :boolean, default: false,
                                   doc: "Single only: typed text that matches no option is kept as the value (selected: may hold it)."
      option :src, :string, doc: "A URL answering JSON options for the typed text; the list then comes from the host, not items:."
      option :query_param, :string, default: "q", doc: "The parameter src: receives the typed text in."

      validates :selection_mode, inclusion: { in: SELECTION_MODES }

      part "react-aria-css-combobox", "The root: the controller and the popper pair"
      part "react-aria-css-combobox-field", "The row holding the input and the button; the popup's anchor"
      part "react-aria-css-combobox-input", "The role=combobox text input; focus stays here while the highlight moves"
      part "react-aria-css-combobox-button", "The chevron FieldButton that opens the whole list"
      part "react-aria-css-combobox-value", "Multiple only: the line naming the selection",
           states: { "data-placeholder" => "nothing is selected" }
      part "react-aria-css-combobox-popover", "The popup (data-slot popover-content, so react-aria-css-popover styles it)",
           states: { "data-open" => "the popup is open", "data-closed" => "the popup is closed or closing" }
      part "react-aria-css-combobox-list", "The role=listbox; aria-busy while src: options load"
      part "react-aria-css-combobox-section", "A role=group of options under a header"
      part "react-aria-css-combobox-header", "A section's header"
      part "react-aria-css-combobox-template", "src: only - the option the controller copies for each loaded option"
      part "react-aria-css-combobox-item", "One role=option",
           states: { "data-selected" => "the option is selected", "data-focused" => "the option holds the highlight",
                     "data-disabled" => "the option cannot be picked", "data-value" => "always - the option's value" }
      part "react-aria-css-combobox-fields", "The hidden fields that submit the selection under name:"
      part "react-aria-css-combobox-announcer",
           "A visually hidden polite log: how many options the open list shows as it filters, and the pick"

      def multiple = selection_mode == :multiple

      private

      def base_id = @base_id ||= poetry_instance_id("react-aria-css-combobox")
      def input_id = "#{base_id}-input"
      def list_id = "#{base_id}-list"

      def entries = Array(items).map { |entry| entry.to_h.symbolize_keys }

      def section?(entry) = entry.key?(:section)

      def section_items(entry) = Array(entry[:items]).map { |item| item.to_h.symbolize_keys }

      def flat_items = entries.flat_map { |entry| section?(entry) ? section_items(entry) : [ entry ] }

      def custom_value? = allows_custom_value && !multiple

      def selected_values
        @selected_values ||= begin
          values = Array(selected).map(&:to_s)
          multiple ? values : values.first(1)
        end
      end

      def selected?(item) = selected_values.include?(item[:value].to_s)

      def selected_labels = flat_items.select { selected?(_1) }.map { _1[:label] }

      # A custom value shows as typed; a picked option shows its label.
      def input_value
        return if multiple
        return selected_labels.first if selected_labels.any? || !custom_value?

        selected_values.first
      end

      def input_attributes(field)
        attrs = { "type" => "text", "role" => "combobox", "autocomplete" => "off", "spellcheck" => "false",
                  "aria-autocomplete" => "list", "aria-controls" => list_id, "aria-expanded" => open.to_s,
                  "value" => input_value, "placeholder" => placeholder, "disabled" => disabled || nil,
                  "class" => class_names(Poetry::Ui::Input::Style.css, css(:input)) }
        element_attributes(:input, attrs.merge(field.control_attributes).compact)
      end

      def button_attributes
        { key: :button, variant: :secondary, size: :"icon-xs", label: button_label, disabled:,
          class: css(:button), tabindex: "-1", "aria-haspopup": "listbox", "aria-expanded": open.to_s,
          data: { slot: "react-aria-css-combobox-button" }, **stimulus_attributes_for(:button) }
      end

      # The original names the button by itself and its field's label
      # (aria-labelledby on both): "Show suggestions Favorite animal".
      def button_label = [ "Show suggestions", label.presence ].compact.join(" ")

      # popover="manual": the controller shows it in the top layer while open.
      def popover_attributes
        attrs = { "data-slot" => "popover-content", "class" => class_names(Poetry::Ui::Popover::Style.css(:content), css(:popover), "react-aria-css-popover"),
                  "data-side" => "bottom", "data-align" => "start", "popover" => "manual" }
        if open
          attrs["data-open"] = ""
        else
          attrs["data-closed"] = ""
          attrs["hidden"] = true
        end
        element_attributes(attrs, stimulus: :popover)
      end

      def list_attributes
        attrs = { "id" => list_id, "role" => "listbox", "data-slot" => "react-aria-css-combobox-list",
                  "class" => class_names(Community::ReactAriaCssListbox::Style.css(variant: :dropdown), css(:list)) }
        attrs["aria-label"] = label if label.present?
        attrs["aria-multiselectable"] = "true" if multiple
        attrs
      end

      def item_attributes(item, index)
        attrs = { "id" => "#{list_id}-#{index}", "role" => "option", "data-value" => item[:value].to_s,
                  "data-label" => item[:label], "aria-selected" => selected?(item).to_s,
                  "class" => Community::ReactAriaCssListbox::Style.css(:dropdown_item) }
        attrs["data-selected"] = "" if selected?(item)
        if item[:disabled]
          attrs["aria-disabled"] = "true"
          attrs["data-disabled"] = ""
        end
        element_attributes(:item, attrs)
      end

      def item_tag(item, index)
        check = tag.span(render(Poetry::Ui::Icon::Component.new(name: :check)), class: Community::ReactAriaCssListbox::Style.css(:check), "aria-hidden": "true")
        text = tag.span(item[:label], class: Community::ReactAriaCssListbox::Style.css(:label))
        element_tag(:div, safe_join([ check, text ]), **item_attributes(item, index))
      end

      # The options in order, sections as a group under their header; ids
      # number the options across sections.
      def list_entries
        index = -1
        parts = entries.each_with_index.map do |entry, position|
          next item_tag(entry, index += 1) unless section?(entry)

          header_id = "#{list_id}-section-#{position}"
          header = tag.header(entry[:section], id: header_id, data: { slot: "react-aria-css-combobox-header" },
                                               class: Community::ReactAriaCssListbox::Style.css(:dropdown_header))
          options = section_items(entry).map { |item| item_tag(item, index += 1) }
          tag.section(safe_join([ header, *options ]), role: "group", "aria-labelledby": header_id,
                                                       data: { slot: "react-aria-css-combobox-section" },
                                                       class: Community::ReactAriaCssListbox::Style.css(:section))
        end
        safe_join(parts)
      end

      # The option the controller copies for each option src: loads.
      def option_template = tag.template(item_tag({ value: "", label: "" }, "template"), data: { slot: "react-aria-css-combobox-template" })

      def value_text = selected_labels.any? ? selected_labels.to_sentence : value_placeholder

      def field_name = multiple ? "#{name}[]" : name

      private :base_id, :input_id, :list_id, :entries, :section?, :section_items, :flat_items, :custom_value?,
              :selected_values, :selected?, :selected_labels, :input_value,
              :input_attributes, :button_label, :button_attributes, :popover_attributes, :list_attributes, :item_attributes,
              :item_tag, :list_entries, :option_template, :value_text, :field_name
    end
  end
end
