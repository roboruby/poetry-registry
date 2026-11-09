# frozen_string_literal: true

module Community
  module ReactAriaTailwindListbox
    # React Aria's Tailwind ListBox look over the merged
    # react-aria-css-listbox: a 200px bordered list whose selected items are
    # a solid fill (adjacent selected items join, with a hairline between
    # them), and a dropdown variant with the menu-style row (filled while
    # focused, a check and a semibold label on the selected item) and
    # sticky, blurred section headers. Markup, selection, keyboard,
    # typeahead, hidden fields and the change event are the css listbox's,
    # composed here; this component only scopes the stylesheet.
    #
    # Adapted from React Aria's tailwind-listbox (Apache-2.0, Copyright
    # Adobe), https://github.com/adobe/react-spectrum. ListBox, ListBoxItem,
    # DropdownItem and DropdownSection become one server-rendered list from
    # data; tailwind-utils' focus ring is Poetry's outline-ring, inline.
    #
    # @example A multiple-select list
    #   <%= react_aria_tailwind_listbox(label: "Animals", selection_mode: :multiple, selected: ["cat", "dog"],
    #         items: [{ value: "cat", label: "Cat" }, { value: "dog", label: "Dog" }]) %>
    class Component < Poetry::Core::Component
      helper :react_aria_tailwind_listbox

      VARIANTS = %i[default dropdown].freeze

      AGENT_RULES = [
        "Takes react_aria_css_listbox's options: items: ({ value:, label:, description:, disabled: } or { section:, items: [...] }), selection_mode:, selected:, label:, name:, loading:, empty_text:.",
        "Always pass label: so the listbox has an accessible name.",
        "variant: :dropdown is the menu-style list for a popover; class: (e.g. max-h-64) on the root caps the height and the list scrolls.",
        "Listen for community--react-aria-css-listbox:change (detail.values) or pass name: to submit the selection in a form."
      ].freeze

      style :variant, default: :default, required: true, variants: VARIANTS,
                      doc: ":default is the 200px bordered list; :dropdown the menu-style list with check marks for a popover."

      option :items, ActiveModel::Type::Value.new, default: [].freeze,
                     doc: "The options: { value:, label:, description:, disabled: } hashes, or { section:, items: [...] } hashes for a group under a header."
      option :selection_mode, :symbol, default: :none, doc: "none, single or multiple."
      option :selected, :list, default: -> { [] }, doc: "The selected values."
      option :label, :string, doc: "The listbox's accessible name."
      option :name, :string, doc: "A form field name; the selection is submitted as hidden fields (name[] when multiple)."
      option :loading, :boolean, default: false, doc: "Shows the load-more spinner after the last item."
      option :empty_text, :string, default: "No results.", doc: "What an empty list says."

      part "react-aria-tailwind-listbox", "The scope wrapper: carries the look and any height cap (class:)",
           states: { "data-variant" => { condition: "always", values: VARIANTS.map(&:to_s) } }

      def root_attributes
        super({ "data-variant" => variant })
      end

      private

      def listbox
        Community::ReactAriaCssListbox::Component.new(
          items:, selection_mode:, selected:, label:, name:, loading:, empty_text:, variant:
        )
      end
    end
  end
end
