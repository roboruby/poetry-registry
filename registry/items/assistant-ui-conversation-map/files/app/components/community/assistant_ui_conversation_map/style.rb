# frozen_string_literal: true

module Community
  module AssistantUiConversationMap
    # The root in its two placements. A gutter: the rail's full height, with
    # the original's 12 px sides and 40 px ends around the ticks. Sticky (the
    # original's): a zero-height strip stuck to the top of the thread
    # viewport, holding the rail laid over the thread's edge at the
    # viewport's height, which the controller measures.
    class Style < Poetry::Core::Style
      base "shrink-0 data-[placement=gutter]:flex data-[placement=gutter]:h-full data-[placement=gutter]:px-3 " \
           "data-[placement=gutter]:py-10 data-[placement=sticky]:pointer-events-none data-[placement=sticky]:sticky " \
           "data-[placement=sticky]:top-0 data-[placement=sticky]:z-10 data-[placement=sticky]:h-0 " \
           "data-[placement=sticky]:w-full"

      element :rail, "pointer-events-auto absolute top-0 flex px-3 py-10 data-[side=left]:left-0 data-[side=right]:right-0"
    end
  end
end
