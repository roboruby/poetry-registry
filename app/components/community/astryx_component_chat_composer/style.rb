# frozen_string_literal: true

module Community
  module AstryxComponentChatComposer
    # The composer's classes: a column of the status bar, the drawer and
    # the body. The body's surface, shadows, padding and ring, the flat
    # composer inside it and Send/Stop are in the item's stylesheet. The
    # root carries the button, icon and dictation restyles' scopes, so the
    # buttons in its slots wear the original's button, the glyphs its stroke
    # and the microphone (dictation: true) its look.
    class Style < Poetry::Core::Style
      base "astryx-component-button astryx-component-icon astryx-component-chat-dictation-button relative isolate z-0 flex w-full min-w-0 flex-col"

      variant :density, compact: "", balanced: "", spacious: ""
      variant :elevation, none: "", low: ""

      element :body, "relative z-2 flex min-w-0 flex-col bg-popover text-popover-foreground"
      element :header, "flex min-h-7 items-center justify-between gap-2"
      element :header_start, "flex items-center gap-1"
      element :header_end, "ms-auto flex min-w-0 items-center gap-2 text-xs/5 text-muted-foreground"
      element :footer_start, "me-1 flex min-w-0 flex-1 flex-wrap items-center gap-1 self-stretch"
      element :send_actions, "flex shrink-0 items-center gap-1"
      element :status, "relative z-0 flex items-center gap-2 px-4 text-xs/5"
      element :glyph, "astryx-component-icon-md shrink-0"

      # Poetry's composer: its root gives way so a menu is placed against
      # the body, and its field takes the original's 22px line, 4px each
      # side, eight rows before it scrolls.
      element :composer, "static"
      element :input, "min-h-5.5 max-h-44 px-1 py-0 text-sm/5.5 text-foreground caret-primary"
    end
  end
end
