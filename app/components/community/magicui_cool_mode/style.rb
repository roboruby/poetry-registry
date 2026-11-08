# frozen_string_literal: true

module Community
  module MagicuiCoolMode
    # Style dictionary: the wrapper adds no box of its own and keeps a
    # press from selecting the text under it.
    class Style < Poetry::Core::Style
      base "inline select-none"
    end
  end
end
