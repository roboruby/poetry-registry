# frozen_string_literal: true

module Community
  module MagicuiClientTweetCard
    # Style dictionary: the tweet card draws a found tweet (the base does
    # not reach it). The base is the original's Tweet not found box, as wide
    # and tall as its container allows (size-full), not the card's 512 px.
    # The skeleton is the original's TweetSkeleton.
    class Style < Poetry::Core::Style
      base "flex size-full flex-col items-center justify-center gap-2 rounded-lg border p-4"

      element :not_found, ""
      element :frame, "contents"
      element :skeleton, "flex size-full max-h-max min-w-72 flex-col gap-2 rounded-xl border p-4"
      element :skeleton_row, "flex flex-row gap-2"
      element :skeleton_avatar, "size-10 shrink-0 rounded-full"
      element :skeleton_line, "h-10 w-full"
      element :skeleton_block, "h-20 w-full"
    end
  end
end
