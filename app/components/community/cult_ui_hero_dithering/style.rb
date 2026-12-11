# frozen_string_literal: true

module Community
  module CultUiHeroDithering
    # Style dictionary for the hero: the original's classes, part by part.
    # The section isolates its layers, so the phone's visual (-z-10) draws
    # behind the copy and over the page. The container is the original
    # site's: the width of the viewport's breakpoint, centred, 2rem a side.
    # Each visual is a group whose data-drawn hides its fallback; the
    # fallback's colours are in the item's stylesheet. The canvas is centred
    # on its visual, which clips it: the controller gives the pill's canvas
    # the shader's box. font-pixel-circle and font-pixel-square are the
    # original's pixel faces, drawn where the host's theme defines them.
    class Style < Poetry::Core::Style
      base "relative isolate h-full w-full min-w-0 overflow-hidden"

      element :container, "relative z-10 mx-auto grid w-full gap-6 px-8 pb-16 sm:max-w-[40rem] sm:gap-8 sm:pb-20 " \
                          "md:max-w-[48rem] lg:max-w-[64rem] lg:grid-cols-[1fr_minmax(300px,500px)] lg:items-center " \
                          "lg:gap-12 lg:pb-24 xl:max-w-[80rem] xl:grid-cols-[1fr_1fr] 2xl:max-w-[96rem]"
      element :content, "flex flex-col justify-center gap-4 text-balance sm:gap-5 sm:px-4 md:px-8 lg:gap-6 lg:pr-0 " \
                        "lg:pl-4 xl:pl-8 2xl:pl-0"
      element :heading_wrap, "pt-4 text-center sm:pt-6 lg:pt-0 lg:text-left"
      element :heading, "relative mb-0 font-pixel-circle text-3xl font-medium tracking-[-0.04em] text-balance " \
                        "sm:text-4xl md:text-5xl lg:tracking-[-0.06em] xl:text-6xl 2xl:text-7xl"
      element :title, "font-pixel-square"
      element :description_wrap, "mx-auto max-w-xl pb-2 text-center sm:pb-4 lg:mx-0 lg:max-w-none lg:pb-0 lg:text-left"
      element :description, "mt-0 mb-0 font-sans text-sm text-foreground/70 sm:text-base md:text-foreground/80 " \
                            "lg:text-lg xl:text-xl"
      element :cta_wrap, "flex justify-center lg:justify-start"
      element :cta, "flex items-center justify-center gap-4 pb-4 md:pb-0"
      element :cta_button, "font-pixel-square"
      element :badges_wrap, "flex justify-center lg:justify-start"
      element :badges, "flex flex-wrap items-center justify-center gap-2.5"
      # gap-0: the original's badge sets its name against its version.
      element :badge, "group relative gap-0 border border-border/50 bg-card px-3.5 py-1.5 font-medium text-card-foreground " \
                      "shadow-[0_1px_3px_rgba(0,0,0,0.08)] transition-all duration-150 hover:-translate-y-px " \
                      "hover:shadow-[0_2px_8px_rgba(0,0,0,0.12)] dark:shadow-[0_1px_3px_rgba(0,0,0,0.3)] " \
                      "dark:hover:shadow-[0_2px_8px_rgba(0,0,0,0.4)]"
      element :badge_icon, "mr-1 opacity-80"
      element :visual, "relative hidden h-[350px] lg:block lg:h-[400px] xl:h-[500px]"
      element :desktop, "group/cult-ui-hero-dithering-visual absolute inset-0 overflow-hidden rounded-full"
      element :mobile, "group/cult-ui-hero-dithering-visual pointer-events-none absolute inset-x-0 -bottom-24 -z-10 " \
                       "h-[360px] overflow-hidden lg:hidden"
      element :fade, "absolute inset-x-0 top-0 z-10 h-56 bg-gradient-to-b from-background via-background/95 to-transparent"
      element :fallback, "pointer-events-none absolute inset-0 group-data-drawn/cult-ui-hero-dithering-visual:opacity-0"
      element :canvas, "pointer-events-none absolute top-1/2 left-1/2 block size-full -translate-x-1/2 -translate-y-1/2"
    end
  end
end
