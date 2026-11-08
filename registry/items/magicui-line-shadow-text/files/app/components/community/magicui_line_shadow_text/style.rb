# frozen_string_literal: true

module Community
  module MagicuiLineShadowText
    # Style dictionary: the relative inline-flex text, with an after
    # element that repeats it as a clipped, drifting stripe pattern.
    class Style < Poetry::Core::Style
      base [
        "relative z-0 inline-flex",
        "after:absolute after:top-[0.04em] after:left-[0.04em] after:content-[attr(data-text)]",
        "after:bg-[linear-gradient(45deg,transparent_45%,var(--shadow-color)_45%,var(--shadow-color)_55%,transparent_0)]",
        "after:-z-10 after:bg-size-[0.06em_0.06em] after:bg-clip-text after:text-transparent",
        "after:animate-[community-magicui-line-shadow-text-drift_15s_linear_infinite] motion-reduce:after:animate-none"
      ].join(" ")
    end
  end
end
