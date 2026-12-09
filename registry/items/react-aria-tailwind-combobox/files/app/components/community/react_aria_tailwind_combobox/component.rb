# frozen_string_literal: true

module Community
  module ReactAriaTailwindCombobox
    # React Aria's Tailwind ComboBox look over the merged
    # react-aria-css-combobox: a 36px rounded-lg field group holding the
    # borderless input and a quiet chevron FieldButton, the field's small
    # label, description and error (react-aria-tailwind-field), the popup in
    # react-aria-tailwind-popover's large rounded, deep-shadowed panel as wide
    # as the field, and DropdownItem rows (filled while highlighted, a check
    # and a semibold label on the selected item), sections under sticky,
    # blurred headers. In multiple mode a small
    # line under the field names the selection. Markup, filtering, keyboard,
    # selection, hidden fields and the change event are the css combo box's,
    # composed here; this component only scopes the stylesheet.
    #
    # Adapted from React Aria's tailwind-combobox (Apache-2.0, Copyright
    # Adobe), https://github.com/adobe/react-spectrum. ComboBox, FieldGroup,
    # Input, FieldButton, ComboBoxValue, Popover, ListBox and ComboBoxItem
    # become one server-rendered field from data; tailwind-utils' focus ring
    # is Poetry's outline-ring, inline.
    #
    # @example A single-select combo box
    #   <%= react_aria_tailwind_combobox(label: "Favorite animal", placeholder: "Select an animal",
    #         items: [{ value: "cat", label: "Cat" }, { value: "dog", label: "Dog" }]) %>
    class Component < Poetry::Core::Component
      helper :react_aria_tailwind_combobox

      AGENT_RULES = [
        "Takes react_aria_css_combobox's options: items: ({ value:, label:, disabled: }, or { section:, items: [...] } for a group under a header), selection_mode: (:single, :multiple), selected:, label:, placeholder:, description:, error_message:, name:, open:, disabled:, value_placeholder:, allows_custom_value:, src:, query_param:.",
        "Always pass label: (the visible field label) so the input has an accessible name.",
        "Listen for community--react-aria-css-combobox:change (detail.values) or pass name: to submit the selection in a form."
      ].freeze

      option :label, :string, doc: "The visible field label, the input's accessible name."
      option :items, ActiveModel::Type::Value.new, default: [].freeze,
                     doc: "The options: { value:, label:, disabled: } hashes, or { section:, items: [...] } hashes for a group under a header."
      option :selection_mode, :symbol, default: :single, doc: "single or multiple."
      option :selected, :list, default: -> { [] }, doc: "The selected values."
      option :placeholder, :string, doc: "The input's placeholder."
      option :description, :string, doc: "Help text under the field."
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

      validates :selection_mode, inclusion: { in: Community::ReactAriaCssCombobox::Component::SELECTION_MODES }

      part "react-aria-tailwind-combobox", "The scope wrapper: carries the Tailwind look over the composed css combo box",
           states: { "data-disabled" => "the field is disabled" }

      def root_attributes
        super({ "data-disabled" => (disabled ? "" : nil) }.compact)
      end

      private

      def combobox
        Community::ReactAriaCssCombobox::Component.new(
          label:, items:, selection_mode:, selected:, placeholder:, description:, error_message:,
          name:, open:, disabled:, value_placeholder:, allows_custom_value:, src:, query_param:
        )
      end
    end
  end
end
