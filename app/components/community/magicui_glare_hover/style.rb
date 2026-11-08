# frozen_string_literal: true

module Community
  module MagicuiGlareHover
    # Style dictionary: a clipped grid root whose ::before layer carries the
    # light band and slides on hover.
    class Style < Poetry::Core::Style
      base "relative grid size-fit cursor-pointer place-items-center overflow-hidden bg-transparent " \
           "before:pointer-events-none before:absolute before:inset-0 before:z-10 before:bg-no-repeat before:content-[''] " \
           "before:[background-image:linear-gradient(var(--gh-angle),transparent_60%,var(--gh-rgba)_70%,transparent,transparent_100%)] " \
           "before:[background-size:var(--gh-size)_var(--gh-size),100%_100%] " \
           "before:[background-position:-100%_-100%,0_0] " \
           "hover:before:[background-position:100%_100%,0_0] focus-within:before:[background-position:100%_100%,0_0] " \
           "before:transition-[background-position] before:duration-[var(--gh-duration)] before:ease-in-out " \
           "data-[play-once]:before:transition-none data-[play-once]:hover:before:transition-[background-position] " \
           "motion-reduce:before:transition-none motion-reduce:data-[play-once]:hover:before:transition-none"
    end
  end
end
