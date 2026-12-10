# frozen_string_literal: true

module Community
  module CultUiAgentSuggestCardStack
    # Style dictionary for the drawing: it never grows past its container.
    class Style < Poetry::Core::Style
      base "block max-w-full"
    end
  end
end
