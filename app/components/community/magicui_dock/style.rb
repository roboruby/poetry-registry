# frozen_string_literal: true

module Community
  module MagicuiDock
    # Style dictionary for the dock: a centered wrapper around a frosted
    # bar, 58px tall, with its items aligned top, middle or bottom. The
    # wrapper keeps the original bar's mt-8 above it.
    class Style < Poetry::Core::Style
      base "mx-auto mt-8 w-max"

      element :bar, "h-[58px] items-center justify-center bg-background/10 backdrop-blur-md"
      element :top, "items-start"
      element :middle, "items-center"
      element :bottom, "items-end"
    end
  end
end
