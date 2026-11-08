# frozen_string_literal: true

module Community
  module ReactAriaCssColorfield
    # A text field for a hex colour: a label, Poetry's input, an optional
    # description and error, in React Aria's form measure. The server
    # renders the value normalised to #RRGGBB. In the browser the input
    # takes hex characters only, and on blur or Enter it parses what was
    # typed (#rgb or #rrggbb, the # optional) and writes it back as
    # #RRGGBB; text that is not a colour reverts to the last value, and an
    # empty field clears it. Arrow Up and Page Up add one to the colour's
    # hex number, Arrow Down and Page Down take one away, Home goes to
    # #000000 and End to #FFFFFF.
    #
    # Adapted from React Aria's css-colorfield (Apache-2.0, Copyright Adobe),
    # https://github.com/adobe/react-spectrum. The label, description and
    # error take the react-aria-css-form look.
    #
    # @example A brand colour field
    #   <%= react_aria_css_colorfield(label: "Brand colour", name: "brand[color]", value: "#7c3aed") %>
    class Component < Poetry::Core::Component
      helper :react_aria_css_colorfield

      HEX = /\A\s*#?(\h{3}|\h{6})\s*\z/

      AGENT_RULES = [
        "value: is a hex colour (#rgb or #rrggbb, the # optional); it renders as #RRGGBB.",
        "Listen for community--react-aria-css-colorfield:change; detail.value is the committed #RRGGBB, or an empty string when cleared."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--react-aria-css-colorfield" do
            register
            value :value, from: :hex
          end
        end
        on :input do
          controller :"community--react-aria-css-colorfield" do
            target :input
            action :key, on: :keydown
            action :type, on: :input
            action :commit, on: :blur
          end
        end
      end

      option :label, :string, doc: "The visible label."
      option :name, :string, doc: "The form name the #RRGGBB text submits under."
      option :value, :string, doc: "The colour, #rgb or #rrggbb; empty renders an empty field."
      option :description, :string, doc: "Help text under the input."
      option :error, :string, doc: "The error line; marks the field invalid."
      option :placeholder, :string, doc: "Placeholder text for the empty input."
      option :disabled, :boolean, default: false, doc: "Disables the input."
      option :required, :boolean, default: false, doc: "Marks the input aria-required."
      option :field_id, :string, doc: "The input's DOM id; one is generated when absent."

      validate :value_must_parse

      part "react-aria-css-colorfield", "The field: label, input, description and error"

      private

      def input_id = @input_id ||= field_id.presence || "#{poetry_instance_id("react-aria-css-colorfield")}-input"

      # The value as #RRGGBB, or "" when there is none.
      def hex
        match = value.to_s.match(HEX)
        return "" unless match

        digits = match[1].size == 3 ? match[1].chars.map { _1 * 2 }.join : match[1]
        "##{digits.upcase}"
      end

      def field
        Poetry::Ui::Field::Component.new(id: input_id, label_text: label, hint: description,
                                         error:, required:, class: css(:field))
      end

      def input_options(field_component)
        {
          name:, value: hex, placeholder:, disabled:, invalid: error.present?,
          autocomplete: "off", spellcheck: "false", autocorrect: "off",
          class: css(:input), **field_component.control_attributes.transform_keys(&:to_sym),
          **stimulus_attributes_for(:input)
        }
      end

      def value_must_parse
        return if value.blank? || value.to_s.match?(HEX)

        errors.add(:value, "must be #rgb or #rrggbb")
      end
    end
  end
end
