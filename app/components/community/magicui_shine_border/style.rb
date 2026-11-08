# frozen_string_literal: true

module Community
  module MagicuiShineBorder
    # Style dictionary for the shine: an absolute, click-through overlay
    # that copies its container's radius and runs the sweep keyframe.
    class Style < Poetry::Core::Style
      base "pointer-events-none absolute inset-0 size-full rounded-[inherit] will-change-[background-position] animate-[community-magicui-shine-border-shine_var(--duration)_linear_infinite] motion-reduce:animate-none"
    end
  end
end
