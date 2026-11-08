# frozen_string_literal: true

module Community
  module AssistantUiDotMatrix
    # A 16px inline box; the state picks the colour (the dots are
    # currentColor), the theme supplies the tokens.
    class Style < Poetry::Core::Style
      base "inline-block size-4 shrink-0 " \
           "data-[state=idle]:text-muted-foreground data-[state=recording]:text-destructive " \
           "data-[state=success]:text-success data-[state=error]:text-destructive " \
           "data-[state=warning]:text-warning data-[state=info]:text-info " \
           "data-[state=paused]:text-muted-foreground data-[state=stopped]:text-muted-foreground " \
           "data-[state=offline]:text-muted-foreground"

      element :svg, "size-full"
    end
  end
end
