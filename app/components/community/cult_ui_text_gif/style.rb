# frozen_string_literal: true

module Community
  module CultUiTextGif
    # Style dictionary for text over an image: an inline box, and the words
    # centred at line height 1 in the fallback colour, the image covering
    # them once loaded. The sizes, weights and fonts are the original's and
    # key on the text's data attributes so they can change at runtime.
    class Style < Poetry::Core::Style
      base "relative inline-block"

      element :text, [
        "block bg-cover bg-center bg-no-repeat pb-1.5 text-center leading-none md:pb-4",
        "text-[color:var(--community-cult-ui-text-gif-fallback,var(--foreground))]",
        "transition-[color,background-image] duration-300 ease-in-out",
        "data-[loaded=true]:bg-clip-text data-[loaded=true]:text-transparent",
        "data-[loaded=true]:[-webkit-text-fill-color:transparent]",
        "data-[size=default]:text-2xl sm:data-[size=default]:text-3xl lg:data-[size=default]:text-4xl",
        "data-[size=xxs]:text-base sm:data-[size=xxs]:text-lg lg:data-[size=xxs]:text-lg",
        "data-[size=xs]:text-lg sm:data-[size=xs]:text-xl lg:data-[size=xs]:text-2xl",
        "data-[size=sm]:text-xl sm:data-[size=sm]:text-2xl lg:data-[size=sm]:text-3xl",
        "data-[size=md]:text-2xl sm:data-[size=md]:text-3xl lg:data-[size=md]:text-4xl",
        "data-[size=lg]:text-3xl sm:data-[size=lg]:text-4xl lg:data-[size=lg]:text-5xl",
        "data-[size=xl]:text-4xl sm:data-[size=xl]:text-5xl lg:data-[size=xl]:text-6xl",
        "data-[size=xxl]:text-[2.5rem] sm:data-[size=xxl]:text-6xl lg:data-[size=xxl]:text-[6rem]",
        "data-[size=xll]:text-5xl sm:data-[size=xll]:text-6xl lg:data-[size=xll]:text-[7rem]",
        "data-[size=xxxl]:text-[6rem] sm:data-[size=xxxl]:text-6xl lg:data-[size=xxxl]:text-[8rem]",
        "data-[weight=default]:font-bold data-[weight=bold]:font-bold data-[weight=thin]:font-thin",
        "data-[weight=semi]:font-semibold data-[weight=black]:font-black",
        "data-[font=serif]:font-serif data-[font=mono]:font-mono"
      ].join(" ")
    end
  end
end
