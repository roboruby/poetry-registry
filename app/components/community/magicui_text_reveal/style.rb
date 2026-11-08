# frozen_string_literal: true

module Community
  module MagicuiTextReveal
    # The section twice the viewport tall, the sentence stuck to the top
    # of it, faint words under the solid ones; the fill's opacity lives in
    # the item's stylesheet, from the scroll progress.
    class Style < Poetry::Core::Style
      base "relative z-0 h-[200vh] w-full"

      element :sticky, "sticky top-0 mx-auto flex h-[50%] max-w-4xl items-center bg-transparent px-4 py-20"
      element :sentence, "flex flex-wrap p-5 text-2xl font-bold text-foreground/20 md:p-8 md:text-3xl lg:p-10 lg:text-4xl xl:text-5xl"
      element :word, "relative mx-1 lg:mx-1.5"
      element :ghost, "absolute opacity-30"
      element :fill, "text-foreground"
    end
  end
end
