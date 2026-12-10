# frozen_string_literal: true

module Community
  module CultUiDistortedGlass
    # Style dictionary for the band: a 50 px box, hidden until 1280 px, with
    # a rounded bottom; the glass layer sits above the content it covers.
    class Style < Poetry::Core::Style
      base "relative hidden h-[50px] w-[360px] overflow-hidden rounded-b-2xl lg:w-[600px] xl:block xl:w-full"

      element :layer, "pointer-events-none absolute bottom-0 z-10 size-full overflow-hidden rounded-b-2xl border border-[#f5f5f51a]"
      element :glass, "size-full"
      element :filter, "pointer-events-none absolute size-0"
    end
  end
end
