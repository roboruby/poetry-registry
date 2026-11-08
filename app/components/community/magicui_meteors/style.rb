# frozen_string_literal: true

module Community
  module MagicuiMeteors
    # Style dictionary: a click-through overlay, a round head, a gradient tail.
    class Style < Poetry::Core::Style
      base "pointer-events-none absolute inset-0 overflow-hidden"

      element :meteor, "pointer-events-none absolute size-0.5 rotate-(--angle) rounded-full bg-muted-foreground shadow-[0_0_0_1px_color-mix(in_oklab,var(--foreground)_6%,transparent)] animate-[community-magicui-meteors-fall_5s_linear_infinite] motion-reduce:hidden"

      element :tail, "pointer-events-none absolute top-1/2 -z-10 h-px w-12.5 -translate-y-1/2 bg-linear-to-r from-muted-foreground to-transparent"
    end
  end
end
