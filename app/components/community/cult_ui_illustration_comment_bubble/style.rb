# frozen_string_literal: true

module Community
  module CultUiIllustrationCommentBubble
    # Style dictionary for the comment bubble: a card surface with a layered
    # shadow, a header with the avatar and name, and the muted body.
    class Style < Poetry::Core::Style
      base "relative w-full max-w-[300px] rounded-xl border bg-card px-4 py-3.5 antialiased " \
           "shadow-[0_1px_2px_rgb(0_0_0/0.16),0_10px_28px_rgb(0_0_0/0.24),0_0_0_1px_color-mix(in_oklab,var(--border)_60%,transparent)]"

      element :header, "mb-2 flex items-center justify-between"
      element :who, "flex items-center gap-2"
      element :avatar, "size-6 shrink-0 overflow-hidden rounded-full bg-card"
      element :image, "block size-full object-cover"
      element :initials, "flex size-full items-center justify-center bg-muted text-[9px] font-medium text-muted-foreground"
      element :name, "text-sm font-medium text-foreground"
      element :devices, "flex gap-2.5 text-muted-foreground"
      element :device, "flex"
      element :body, "text-sm leading-[1.55] text-muted-foreground"
    end
  end
end
