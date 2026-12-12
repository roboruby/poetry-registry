# frozen_string_literal: true

module Community
  module AstryxComponentChatLayout
    # The shell's classes: a size container the transcript fills, with the
    # empty state and the dock laid over it. The sizes that follow the two
    # densities, the dock's height and the rows' spacing are in the item's
    # stylesheet.
    class Style < Poetry::Core::Style
      base "@container relative flex h-full min-h-0 w-full min-w-0 flex-1 flex-col overflow-hidden"

      variant :density, compact: "", balanced: "", spacious: ""
      variant :list_density, compact: "", balanced: "", spacious: ""

      element :empty, "absolute inset-x-0 top-0 flex min-h-50 items-center justify-center"
      element :dock, "pointer-events-none absolute bottom-0 start-0 isolate z-0 flex flex-col"
      element :blur, "pointer-events-none absolute inset-x-0 bottom-0 backdrop-blur-md"
      element :composer, "pointer-events-auto relative z-1"
      element :composer_inner, "mx-auto w-full"
    end
  end
end
