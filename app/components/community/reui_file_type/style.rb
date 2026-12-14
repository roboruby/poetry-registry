# frozen_string_literal: true

module Community
  module ReuiFileType
    # The original's classes, all whole. The root is an inline-size container
    # and everything inside is measured in cqw against it, so a size class
    # resizes the label and the stroke with the box. Custom properties on
    # the root carry the look: --file-type-size (set by size:),
    # --file-type-stroke, --file-type-border (the page outline),
    # --file-type-fill (the solid page), --file-type-glyph (glyph and label
    # in solid), --file-type-foreground (label text) and --file-type-radius
    # (the label's corners). The type's colour is the root's text colour.
    # Up to 20px the label band grows, its text turns semibold and the
    # outline darkens, so a row icon does not read as a smudge.
    class Style < Poetry::Core::Style
      base "@container relative inline-block shrink-0 align-middle leading-none select-none " \
           "size-(--file-type-size) [--file-type-foreground:white]"

      variant :size, {
        mini: "[--file-type-size:--spacing(4.5)]",
        xs: "[--file-type-size:--spacing(6)]",
        sm: "[--file-type-size:--spacing(8)]",
        default: "[--file-type-size:--spacing(10)]",
        lg: "[--file-type-size:--spacing(12)]",
        xl: "[--file-type-size:--spacing(14)]"
      }

      # The colour of the type, one text class per tone (the page's own
      # colours; a host passes color: to recolour a type).
      variant :color, Community::ReuiFileType::Types::TONES

      element :icon, "absolute inset-0 size-full overflow-visible [stroke-width:var(--file-type-stroke,max(1px,2.5cqw))] " \
                     "[--file-type-outline:var(--file-type-border,color-mix(in_oklab,var(--muted-foreground)_40%,transparent))] " \
                     "@max-[21px]:[--file-type-outline:var(--file-type-border,color-mix(in_oklab,var(--muted-foreground)_65%,transparent))]"

      # The page, by variant.
      element :page_outline, "fill-transparent stroke-(color:--file-type-outline)"
      element :page_light, "fill-muted stroke-(color:--file-type-outline)"
      element :page_solid, "fill-[var(--file-type-fill,currentColor)] stroke-[var(--file-type-fill,currentColor)]"
      element :page_mono, "fill-transparent stroke-(color:--file-type-outline)"

      # The folded corner, by variant.
      element :fold_outline, "stroke-(color:--file-type-outline)"
      element :fold_light, "stroke-(color:--file-type-outline)"
      element :fold_solid, "stroke-white/45"
      element :fold_mono, "stroke-(color:--file-type-outline)"

      # The lit corner flap of a solid page.
      element :flap, "fill-white/30 stroke-none"

      # The family glyph. Solid paints it in the foreground and mono in its
      # grey; the others use the type colour, lifted toward white in dark
      # mode so a 1px line holds contrast on a near-black page.
      element :glyph, "origin-[12px_15px] scale-75 @max-[21px]:scale-100"
      element :glyph_outline, "dark:text-[color-mix(in_oklab,currentColor_70%,white)]"
      element :glyph_light, "dark:text-[color-mix(in_oklab,currentColor_70%,white)]"
      element :glyph_solid, "text-[color:var(--file-type-glyph,var(--file-type-foreground))]"
      element :glyph_mono, ""

      element :custom_icon, "absolute top-[62.5%] left-1/2 flex size-[37.5cqw] -translate-1/2 items-center " \
                            "justify-center @max-[21px]:size-[50cqw] [&>svg]:size-full"

      # The label overhangs the page's left edge, a band in front of the
      # sheet (solid has no band: the text sits on the filled page). Up to
      # four characters take one size, a longer label shrinks to fit, and
      # its margin puts the capitals on a whole-pixel baseline.
      element :label, "absolute top-(--file-type-label-y) left-[5%] flex h-(--file-type-label-h) max-w-[95%] items-center " \
                      "justify-center overflow-hidden rounded-[var(--file-type-radius,var(--file-type-label-radius,10cqw))] " \
                      "px-[var(--file-type-label-px,7cqw)] font-medium whitespace-nowrap " \
                      "text-[length:min(24cqw,calc((95cqw-2*var(--file-type-label-px,7cqw))/(var(--file-type-chars)*0.72)))] " \
                      "[--file-type-label-h:35%] [--file-type-label-y:45%] " \
                      "supports-[margin:round(1cap,1px)]:mt-[calc(round(nearest,calc(var(--file-type-label-y)+(var(--file-type-label-h)+1cap)/2),1px)-var(--file-type-label-y)-(var(--file-type-label-h)+1cap)/2)] " \
                      "@max-[21px]:px-[4cqw] " \
                      "@max-[21px]:text-[length:min(32.5cqw,5.8px,calc(87cqw/(var(--file-type-chars)*0.88)))] " \
                      "@max-[21px]:font-semibold @max-[21px]:[--file-type-label-h:45%] @max-[21px]:[--file-type-label-y:40%] " \
                      "[--file-type-label-radius:10cqw] [--file-type-label-px:7cqw]"
      element :label_outline, "bg-current"
      element :label_light, "bg-current"
      element :label_solid, "left-1/6 w-2/3 px-[3cqw] " \
                            "text-[length:min(20.5cqw,calc(65.6cqw/(var(--file-type-chars)*0.8)))] @max-[21px]:px-0 " \
                            "@max-[21px]:text-[length:min(32.5cqw,5.8px,calc(66cqw/(var(--file-type-chars)*0.9)))]"
      element :label_mono, "bg-current"

      # The text inside the band, trimmed to its capitals.
      element :label_text, "max-w-[min(95cqw,calc(100%+2*max(0px,var(--file-type-label-px,7cqw)-7cqw)))] shrink-0 " \
                           "truncate py-[0.25em] [text-box:trim-both_cap_alphabetic] @max-[21px]:max-w-full"
      element :label_text_outline, "text-(color:--file-type-foreground)"
      element :label_text_light, "text-(color:--file-type-foreground)"
      element :label_text_solid, "max-w-[calc(200cqw/3)] text-[color:var(--file-type-glyph,var(--file-type-foreground))]"
      element :label_text_mono, "text-(color:--file-type-foreground)"

      # The label's length, a whole class per count (a longer one counts 16).
      element :chars_1, "[--file-type-chars:1]"
      element :chars_2, "[--file-type-chars:2]"
      element :chars_3, "[--file-type-chars:3]"
      element :chars_4, "[--file-type-chars:4]"
      element :chars_5, "[--file-type-chars:5]"
      element :chars_6, "[--file-type-chars:6]"
      element :chars_7, "[--file-type-chars:7]"
      element :chars_8, "[--file-type-chars:8]"
      element :chars_9, "[--file-type-chars:9]"
      element :chars_10, "[--file-type-chars:10]"
      element :chars_11, "[--file-type-chars:11]"
      element :chars_12, "[--file-type-chars:12]"
      element :chars_13, "[--file-type-chars:13]"
      element :chars_14, "[--file-type-chars:14]"
      element :chars_15, "[--file-type-chars:15]"
      element :chars_16, "[--file-type-chars:16]"
    end
  end
end
