# frozen_string_literal: true

module Community
  module CultUiBgMedia
    # Style dictionary for the media box: the clipped box, the media
    # filling it, a veil over the media and the button at the corner.
    class Style < Poetry::Core::Style
      base "relative h-screen max-h-[1000px] min-h-[500px] w-full overflow-hidden lg:min-h-[600px]"

      element :image, "absolute inset-0 size-full rounded-br-[88px] object-cover"
      element :video, "pointer-events-none absolute inset-0 size-full object-cover"
      element :veil_light, "pointer-events-none absolute inset-0 bg-white/30"
      element :veil_dark, "pointer-events-none absolute inset-0 bg-black/30"
      element :toggle, "absolute right-4 bottom-4 z-50 cursor-pointer bg-foreground px-4 py-2 text-background hover:bg-foreground/80 " \
                       "focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background " \
                       "focus-visible:outline-none"
    end
  end
end
