# frozen_string_literal: true

module Community
  module AstryxComponentBanner
    # The banner's classes: a column of the tinted header and the content
    # area. The header's fill and words read the status colours the item's
    # stylesheet sets on the root; its corners, the shadows and the
    # controls' look are there too. The root carries the icon restyle's
    # scope, so the glyphs draw at its size and stroke.
    class Style < Poetry::Core::Style
      base "astryx-component-icon flex min-w-0 flex-col"

      variant :status, info: "", success: "", warning: "", error: ""
      variant :container, card: "", section: ""
      variant :elevation, none: "", low: "", med: "", high: ""

      element :header, "flex flex-wrap items-start gap-x-2 gap-y-3 bg-card px-4 py-3 " \
                       "text-(--astryx-component-banner-ink) data-centered:items-center"
      element :glyph, "astryx-component-icon-md shrink-0"
      element :icon, "flex shrink-0 items-center"
      element :message, "flex min-w-0 flex-1 flex-col data-wraps:basis-32"
      element :title, "text-sm font-semibold wrap-anywhere"
      element :description, "text-xs/5 wrap-anywhere"
      element :end, "-my-1 ms-auto flex max-w-full shrink-0 flex-wrap items-center justify-end gap-2 text-foreground"
      element :control, "astryx-component-banner-control"
      element :tip, ""
      element :content, "border-x border-b bg-card px-4 py-3 text-card-foreground"
    end
  end
end
