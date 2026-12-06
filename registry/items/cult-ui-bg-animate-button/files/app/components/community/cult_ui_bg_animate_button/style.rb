# frozen_string_literal: true

module Community
  module CultUiBgAnimateButton
    # Style dictionary for the button: a clipping root in one of seven
    # corner radii; the gradient layer, ten times the button's size on every
    # side and centred on it, so the gradient's centre is the button's
    # whatever its shape; and the face above it. The component picks one
    # entry from each group below, the way the original's variants did, so
    # a button carries only the classes it uses. The item's stylesheet
    # stops the animations under reduced motion; the bevels have a darker
    # set in dark mode; each fixed gradient has a fixed text colour that
    # reads on it.
    class Style < Poetry::Core::Style
      # A disabled button is drawn at full strength, as the original's page
      # draws it (its fade asks for a disabled state its inner face never
      # has); it only stops taking the pointer.
      base "relative inline-block overflow-hidden focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-ring " \
           "disabled:pointer-events-none aria-disabled:pointer-events-none"

      variant :rounded, {
        full: "rounded-full",
        xl: "rounded-xl",
        "2xl": "rounded-2xl",
        "3xl": "rounded-3xl",
        sm: "rounded-sm",
        xs: "rounded-xs",
        base: "rounded"
      }

      element :gradient, "absolute inset-[-1000%] m-auto block"

      # gradient: (sunrise paints none)
      element :gradient_ocean, "bg-[conic-gradient(from_90deg_at_50%_50%,#a1c4fd_0%,#c2e9fb_50%,#a1c4fd_100%)]"
      element :gradient_candy, "bg-[conic-gradient(from_90deg_at_50%_50%,#ff9a9e_0%,#fad0c4_50%,#fad0c4_90%,#ff9a9e_100%)]"
      element :gradient_forest, "bg-[conic-gradient(from_90deg_at_50%_50%,#85d797_0%,#1a806b_50%,#85d797_100%)]"
      element :gradient_sunset, "bg-[conic-gradient(from_90deg_at_50%_50%,#fe5d75_0%,#f5af19_50%,#fe5d75_100%)]"
      element :gradient_nebula, "bg-[conic-gradient(from_90deg_at_50%_50%,#a77bfe_0%,#8860d0_50%,#a77bfe_100%)]"
      element :gradient_default, "bg-[conic-gradient(from_90deg_at_50%_50%,#e2cbff_0%,#393bb2_50%,#e2cbff_100%)]"

      # animation:
      element :animation_pulse, "animate-pulse"
      element :animation_spin, "animate-[community-cult-ui-bg-animate-button-spin_4s_linear_infinite]"
      element :animation_spin_slow, "animate-[community-cult-ui-bg-animate-button-spin_8s_linear_infinite]"
      element :animation_spin_fast, "animate-[community-cult-ui-bg-animate-button-spin_2s_linear_infinite]"

      element :face, "relative block overflow-hidden rounded-[inherit]"

      # size:
      element :face_sm, "px-4 py-1 text-xs"
      element :face_default, "px-6 py-2 text-sm"
      element :face_lg, "px-8 py-3 text-base"

      # shadow: (flat has none)
      element :shadow_soft, "shadow-[0_2px_4px_rgba(0,0,0,0.15),inset_0_1px_1px_rgba(255,255,255,0.15),inset_0_-1px_2px_rgba(0,0,0,0.3)] " \
                            "dark:shadow-[0_2px_4px_rgba(0,0,0,0.25),inset_0_1px_1px_rgba(0,0,0,0.2),inset_0_-1px_2px_rgba(0,0,0,0.5)]"
      element :shadow_base, "shadow-[0_3px_5px_rgba(0,0,0,0.2),inset_0_0.5px_1px_rgba(255,255,255,0.1),inset_0_-2px_3px_rgba(0,0,0,0.4)] " \
                            "dark:shadow-[0_3px_5px_rgba(0,0,0,0.3),inset_0_0.5px_1px_rgba(0,0,0,0.2),inset_0_-2px_3px_rgba(0,0,0,0.6)]"
      element :shadow_deep, "shadow-[0_4px_6px_rgba(0,0,0,0.25),inset_0_1px_2px_rgba(255,255,255,0.2),inset_0_-2px_4px_rgba(0,0,0,0.5)] " \
                            "dark:shadow-[0_4px_6px_rgba(0,0,0,0.35),inset_0_1px_2px_rgba(0,0,0,0.3),inset_0_-2px_4px_rgba(0,0,0,0.7)]"
      element :shadow_deeper, "shadow-[0_6px_8px_rgba(0,0,0,0.3),inset_0_2px_3px_rgba(255,255,255,0.25),inset_0_-3px_6px_rgba(0,0,0,0.6)] " \
                              "dark:shadow-[0_6px_8px_rgba(0,0,0,0.4),inset_0_2px_3px_rgba(0,0,0,0.35),inset_0_-3px_6px_rgba(0,0,0,0.8)]"

      # The face text on each gradient: sunrise sits on the page, so it
      # takes the theme's foreground; the others sit on fixed colours.
      element :text_sunrise, "font-bold text-foreground"
      element :text_ocean, "font-bold text-black"
      element :text_candy, "font-bold text-black"
      element :text_forest, "font-bold text-black"
      element :text_sunset, "font-bold text-black"
      element :text_nebula, "font-bold text-white"
      element :text_default, "font-bold text-white"
    end
  end
end
