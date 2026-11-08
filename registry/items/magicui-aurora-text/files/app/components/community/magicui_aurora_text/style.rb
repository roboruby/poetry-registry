# frozen_string_literal: true

module Community
  module MagicuiAuroraText
    # Style dictionary: an inline-block root and a clipped gradient fill.
    class Style < Poetry::Core::Style
      base "relative inline-block"

      element :fill, "relative bg-size-[200%_auto] bg-clip-text text-transparent [-webkit-text-fill-color:transparent] animate-[community-magicui-aurora-text-aurora_8s_ease-in-out_infinite_alternate] motion-reduce:animate-none"
    end
  end
end
