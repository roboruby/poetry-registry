# frozen_string_literal: true

module Community
  module ReactAriaTailwindTokenfield
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(label: "Message",
          value: "This example automatically tokenizes #hashtags and @usernames in the text.")
      end

      def multiline
        render_component(label: "Message", allows_newlines: true, placeholder: "Write a message",
          description: "Type a #hashtag or an @username and a space.")
      end

      def disabled
        render_component(label: "Archived", disabled: true, value: "Closed by @ada in #triage last week.")
      end
    end
  end
end
