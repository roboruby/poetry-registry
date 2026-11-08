# frozen_string_literal: true

module Community
  module MagicuiLightRays
    # Style dictionary: a clipped, inert layer filling its container; two
    # glows; and rays that hang from above the top edge, blurred and
    # blended with screen. Each ray's sway is a keyframe from item.yml.
    class Style < Poetry::Core::Style
      base "pointer-events-none absolute inset-0 isolate overflow-hidden rounded-[inherit]"

      element :inner, "absolute inset-0 overflow-hidden"

      element :glow, "absolute inset-0 opacity-60"

      element :ray, "pointer-events-none absolute -top-[12%] left-[var(--ray-left)] h-[var(--light-rays-length)] w-[var(--ray-width)] origin-top -translate-x-1/2 rounded-full bg-linear-to-b from-[color-mix(in_srgb,var(--light-rays-color)_70%,transparent)] to-transparent opacity-0 mix-blend-screen blur-[var(--light-rays-blur)] animate-[community-magicui-light-rays-sway_14s_ease-in-out_infinite] motion-reduce:animate-none motion-reduce:opacity-40"
    end
  end
end
