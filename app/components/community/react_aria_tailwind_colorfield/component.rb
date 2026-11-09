# frozen_string_literal: true

module Community
  module ReactAriaTailwindColorfield
    # The Tailwind colour field: a label, a 36px rounded-lg bordered input
    # for a hex colour, an optional description and error. The server
    # renders the value normalised to #RRGGBB; in the browser the input takes
    # hex characters only, blur or Enter writes it back as #RRGGBB (text that
    # is not a colour reverts, an empty field clears), Arrow Up/Down and Page
    # Up/Down step the hex number by one, Home and End jump to #000000 and
    # #FFFFFF. The border darkens on hover and focus, turns destructive when
    # invalid and pales when disabled (disabled wins over invalid).
    #
    # Adapted from React Aria's tailwind-colorfield (Apache-2.0, Copyright
    # Adobe), https://github.com/adobe/react-spectrum. It subclasses the
    # merged react-aria-css-colorfield port (its options, parsing and
    # Stimulus controller) and wears the react-aria-tailwind-field restyle in
    # place of the css form look; only the look differs.
    #
    # @example A brand colour field
    #   <%= react_aria_tailwind_colorfield(label: "Brand colour", name: "brand[color]", value: "#7c3aed") %>
    class Component < Community::ReactAriaCssColorfield::Component
      helper :react_aria_tailwind_colorfield

      AGENT_RULES = [
        "value: is a hex colour (#rgb or #rrggbb, the # optional); it renders as #RRGGBB.",
        "It runs the community--react-aria-css-colorfield controller: listen for community--react-aria-css-colorfield:change; detail.value is the committed #RRGGBB, or an empty string when cleared."
      ].freeze

      part "react-aria-tailwind-colorfield", "The field: label, input, description and error"
    end
  end
end
