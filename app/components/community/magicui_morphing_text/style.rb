# frozen_string_literal: true

module Community
  module MagicuiMorphingText
    # Style dictionary for morphing text: a centered, bold, tall-enough line
    # with two absolutely stacked phrases and a hidden SVG for the filter.
    class Style < Poetry::Core::Style
      base "relative mx-auto h-16 w-full max-w-3xl text-center font-sans text-[40pt] leading-none font-bold md:h-24 lg:text-[6rem]"

      element :first, "absolute inset-x-0 top-0 m-auto inline-block w-full"
      element :second, "absolute inset-x-0 top-0 m-auto inline-block w-full"
      element :filters, "fixed h-0 w-0"
    end
  end
end
