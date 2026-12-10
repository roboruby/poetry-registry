# frozen_string_literal: true

module Community
  module CultUiCosmicButton
    # Style dictionary for the button: the rounded frame; two clipped rim
    # layers that grow on hover, each holding an oversized spinning conic
    # gradient; and the face with its stacked inset and drop shadows, one
    # set for light and a darker one for dark. The lime palette is fixed,
    # the same in every theme; the face and label follow the theme.
    class Style < Poetry::Core::Style
      base "group/cosmic relative inline-flex min-h-11 min-w-11 items-center justify-center gap-3 rounded-[15px] p-[3px] transition-transform " \
           "focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#adfa1b] focus-visible:ring-offset-2 focus-visible:ring-offset-background"

      element :rim, "absolute inset-0 overflow-hidden rounded-[15px] transition-all duration-300 ease-out group-hover/cosmic:inset-[-3px]"
      element :rim_soft, "absolute inset-0 overflow-hidden rounded-[15px] opacity-45 mix-blend-soft-light transition-all duration-300 ease-out " \
                         "group-hover/cosmic:inset-[-3px] dark:opacity-60 dark:mix-blend-overlay"

      element :spin_base, "absolute inset-[-200%] bg-[conic-gradient(from_0deg,#adfa1b,#c9ff63,#efffb7,#8cd413,#6f9f19,#92d61b,#adfa1b)] opacity-95 " \
                          "animate-[community-cult-ui-cosmic-button-spin_3s_linear_infinite]"
      element :spin_soft, "absolute inset-[-200%] bg-[conic-gradient(from_180deg,#efffb7_0%,transparent_30%,#adfa1b_50%,transparent_70%,#7fbf17_100%)] " \
                          "animate-[community-cult-ui-cosmic-button-spin-reverse_5s_linear_infinite]"

      element :face, "relative z-10 flex items-center gap-3 rounded-[12px] bg-muted px-5 py-2.5 transition-all duration-300 active:scale-[0.98] " \
                     "shadow-[inset_0_1px_0_rgba(255,255,255,0.72),inset_0_-1px_0_rgba(15,23,42,0.08),0_1px_1px_rgba(15,23,42,0.08),0_8px_24px_rgba(15,23,42,0.14)] " \
                     "group-hover/cosmic:shadow-[inset_0_1px_0_rgba(255,255,255,0.82),inset_0_-1px_0_rgba(15,23,42,0.12),0_2px_6px_rgba(15,23,42,0.14),0_12px_34px_rgba(15,23,42,0.2)] " \
                     "dark:shadow-[inset_0_1px_0_rgba(255,255,255,0.12),inset_0_-1px_0_rgba(0,0,0,0.5),0_1px_1px_rgba(0,0,0,0.45),0_10px_28px_rgba(0,0,0,0.35)] " \
                     "dark:group-hover/cosmic:shadow-[inset_0_1px_0_rgba(255,255,255,0.16),inset_0_-1px_0_rgba(0,0,0,0.6),0_2px_6px_rgba(0,0,0,0.55),0_14px_34px_rgba(0,0,0,0.42)]"

      element :label, "text-base font-medium tracking-wide text-foreground"
    end
  end
end
