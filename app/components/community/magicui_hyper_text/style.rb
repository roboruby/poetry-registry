# frozen_string_literal: true

module Community
  module MagicuiHyperText
    # Style dictionary for hyper text: a bold four-extra-large line that
    # clips its overflow, with each letter in the monospace face.
    class Style < Poetry::Core::Style
      base "overflow-hidden py-2 text-4xl font-bold"

      element :letter, "font-mono"
    end
  end
end
