# frozen_string_literal: true

module Community
  module MagicuiShimmerButton
    # Style dictionary: the pill, the spark layers, the highlight and the
    # backdrop. The spark's conic gradient is built from the --shimmer-color
    # and --spread variables the root sets.
    class Style < Poetry::Core::Style
      base "group relative z-0 flex cursor-pointer items-center justify-center overflow-hidden [border-radius:var(--radius)] border border-background/10 px-6 py-3 whitespace-nowrap text-background [background:var(--bg)] transform-gpu transition-transform duration-300 ease-in-out active:translate-y-px"

      element :spark, "-z-30 blur-[2px] absolute inset-0 overflow-visible [container-type:size]"
      element :slide, "absolute inset-0 aspect-[1] h-[100cqh] rounded-none [mask:none] animate-[community-magicui-shimmer-button-slide_var(--speed)_ease-in-out_infinite_alternate] motion-reduce:animate-none"
      element :spin, "absolute -inset-full w-auto [translate:0_0] rotate-0 [background:conic-gradient(from_calc(270deg-(var(--spread)*0.5)),transparent_0,var(--shimmer-color)_var(--spread),transparent_var(--spread))] animate-[community-magicui-shimmer-button-spin_calc(var(--speed)*2)_linear_infinite] motion-reduce:animate-none"
      element :highlight, "absolute inset-0 size-full rounded-2xl px-4 py-1.5 text-sm font-medium shadow-[inset_0_-8px_10px_color-mix(in_oklab,var(--background)_12%,transparent)] transform-gpu transition-all duration-300 ease-in-out group-hover:shadow-[inset_0_-6px_10px_color-mix(in_oklab,var(--background)_25%,transparent)] group-active:shadow-[inset_0_-10px_10px_color-mix(in_oklab,var(--background)_25%,transparent)]"
      element :backdrop, "absolute inset-(--cut) -z-20 [border-radius:var(--radius)] [background:var(--bg)]"
    end
  end
end
