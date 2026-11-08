# frozen_string_literal: true

module Community
  module MagicuiWarpBackground
    # Style dictionary: a bordered padded root; a clipped 3D stage; four
    # walls folded into a box around the viewer, each a grid; beams that
    # run along a wall; the content above it all.
    class Style < Poetry::Core::Style
      base "relative rounded border p-20"

      element :stage, "community-magicui-warp-background-stage pointer-events-none absolute top-0 left-0 size-full overflow-hidden perspective-(--perspective) transform-3d"

      element :side_top, "community-magicui-warp-background-side absolute z-20 h-[100cqmax] w-[100cqi] origin-[50%_0%] transform-[rotateX(-90deg)] transform-3d"
      element :side_bottom, "community-magicui-warp-background-side absolute top-full h-[100cqmax] w-[100cqi] origin-[50%_0%] transform-[rotateX(-90deg)] transform-3d"
      element :side_left, "community-magicui-warp-background-side absolute top-0 left-0 h-[100cqmax] w-[100cqh] origin-[0%_0%] transform-[rotate(90deg)_rotateX(-90deg)] transform-3d"
      element :side_right, "community-magicui-warp-background-side absolute top-0 right-0 h-[100cqmax] w-[100cqh] origin-[100%_0%] transform-[rotate(-90deg)_rotateX(-90deg)] transform-3d"

      element :beam, "community-magicui-warp-background-beam absolute top-0 left-(--x) aspect-[1/var(--aspect-ratio)] w-(--width)"

      element :content, "relative"
    end
  end
end
