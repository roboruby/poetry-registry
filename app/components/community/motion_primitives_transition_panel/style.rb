# frozen_string_literal: true

module Community
  module MotionPrimitivesTransitionPanel
    # Style dictionary: the panels stack in a relative box; an exiting
    # panel lifts out of flow across its top while the entering one takes
    # its place, and each runs its keyframe only when motion is allowed.
    class Style < Poetry::Core::Style
      base "flex flex-col gap-3"

      element :controls, "flex flex-wrap gap-2"
      element :trigger, "cursor-pointer outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50 " \
                        "disabled:pointer-events-none disabled:opacity-50"
      element :viewport, "relative"
      element :panel, "data-[exiting]:absolute data-[exiting]:inset-x-0 data-[exiting]:top-0 data-[exiting]:pointer-events-none"
    end
  end
end
