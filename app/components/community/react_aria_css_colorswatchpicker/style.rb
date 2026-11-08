# frozen_string_literal: true

module Community
  module ReactAriaCssColorswatchpicker
    # Style dictionary: a wrapping row of 8px gaps, a column when stacked;
    # each item is a positioned round label around a visually hidden radio.
    class Style < Poetry::Core::Style
      base "flex flex-wrap gap-2 data-[layout=stack]:flex-col data-[layout=stack]:items-start"

      element :item, "community-react-aria-css-colorswatchpicker-item relative flex w-fit cursor-pointer rounded-full has-disabled:cursor-not-allowed"
      element :input, "sr-only"
    end
  end
end
