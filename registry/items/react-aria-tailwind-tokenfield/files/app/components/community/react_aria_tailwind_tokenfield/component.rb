# frozen_string_literal: true

module Community
  module ReactAriaTailwindTokenfield
    # The Tailwind token field: the react-aria-css-tokenfield component (its
    # tokenizing, hidden input and Stimulus controller) in the Tailwind frame.
    # A rounded-lg bordered surface that darkens on hover and focus, with a
    # 2px ring on keyboard focus and a 100px floor when multiline, carries
    # small round pills tinted from the ring colour; a selected pill takes
    # the primary fill. Disabled, the text, the border and the pills grey out
    # and the surface stops editing. Label and description wear the
    # react-aria-tailwind-field restyle.
    #
    # Adapted from React Aria's tailwind-tokenfield (Apache-2.0, copyright
    # notice that is included in or attached to the work, Adobe),
    # https://github.com/adobe/react-spectrum. It subclasses the merged css
    # port rather than copying it, so the same controller runs.
    #
    # @example Hashtags and mentions in a message
    #   <%= react_aria_tailwind_tokenfield(label: "Message", allows_newlines: true, name: "post[body]",
    #                                      value: "Shipping @poetry today #rails ") %>
    class Component < Community::ReactAriaCssTokenfield::Component
      helper :react_aria_tailwind_tokenfield

      AGENT_RULES = [
        "The same options as react_aria_css_tokenfield: value:, pattern:, label:/aria_label:, description:, " \
        "placeholder:, allows_newlines:, disabled:, name:.",
        "It runs the community--react-aria-css-tokenfield controller: listen for " \
        "community--react-aria-css-tokenfield:change and :submit."
      ].freeze

      part "react-aria-tailwind-tokenfield", "The root: the Tailwind frame around the css port's field"
    end
  end
end
