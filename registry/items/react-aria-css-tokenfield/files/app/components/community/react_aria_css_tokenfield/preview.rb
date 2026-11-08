# frozen_string_literal: true

module Community
  module ReactAriaCssTokenfield
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(aria_label: "Example",
          value: "This example automatically tokenizes #hashtags and @usernames in the text.")
      end

      def multiline
        render_component(label: "Message", allows_newlines: true, placeholder: "Write a message",
          description: "Type a #hashtag or an @username and a space.")
      end
    end
  end
end
