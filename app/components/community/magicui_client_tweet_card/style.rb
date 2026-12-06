# frozen_string_literal: true

module Community
  module MagicuiClientTweetCard
    # Style dictionary: the tweet card draws a found tweet (the base does
    # not reach it). The base is the original's Tweet not found box, as wide
    # and tall as its container allows (size-full), not the card's 512 px.
    class Style < Poetry::Core::Style
      base "flex size-full flex-col items-center justify-center gap-2 rounded-lg border p-4"

      element :not_found, ""
    end
  end
end
