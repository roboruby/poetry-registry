# frozen_string_literal: true

module Community
  module AstryxComponentChatTokenizedText
    # The classes the item's stylesheet reads: the inline root and the
    # inline-flex box around each token. The root carries the badge and icon
    # restyle classes so a token's badge and icon take their look.
    class Style < Poetry::Core::Style
      base "astryx-component-chat-tokenized-text astryx-component-badge astryx-component-icon"

      element :token, "astryx-component-chat-tokenized-text-token"
    end
  end
end
