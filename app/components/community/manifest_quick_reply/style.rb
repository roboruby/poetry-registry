# frozen_string_literal: true

module Community
  module ManifestQuickReply
    # Style dictionary for the quick replies: a card of rounded pills that
    # fill with the foreground colour on hover or focus.
    class Style < Poetry::Core::Style
      base "w-full min-w-0 rounded-lg bg-card p-4"

      element :replies, "flex flex-wrap gap-2"
      element :reply, "inline-flex cursor-pointer items-center gap-1 rounded-full border border-border bg-background px-2.5 py-1 text-xs text-foreground transition-colors " \
                      "hover:border-foreground hover:bg-foreground hover:text-background focus-visible:border-foreground focus-visible:bg-foreground focus-visible:text-background " \
                      "sm:gap-1.5 sm:px-3 sm:py-1.5 sm:text-sm"
    end
  end
end
