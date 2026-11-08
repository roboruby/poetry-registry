# frozen_string_literal: true

module Community
  module ManifestChatConversation
    # Style dictionary for the chat conversation: a rounded card with the
    # messages stacked a little apart.
    class Style < Poetry::Core::Style
      base "w-full min-w-0 space-y-4 rounded-xl bg-card p-4"
    end
  end
end
