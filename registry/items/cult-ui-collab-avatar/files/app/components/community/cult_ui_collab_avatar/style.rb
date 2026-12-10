# frozen_string_literal: true

module Community
  module CultUiCollabAvatar
    # Style dictionary for the avatar: a round flex box centring its
    # initials. The tinted fill, ring and entrance are in the item's
    # stylesheet.
    class Style < Poetry::Core::Style
      base "relative isolate flex shrink-0 select-none items-center justify-center rounded-full font-semibold leading-none tracking-[-0.03em] antialiased"

      element :initials, "pointer-events-none block translate-y-[0.5px] leading-none"
    end
  end
end
