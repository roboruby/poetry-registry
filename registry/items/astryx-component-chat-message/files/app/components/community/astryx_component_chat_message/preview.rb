# frozen_string_literal: true

module Community
  module AstryxComponentChatMessage
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(sender: :assistant, name: "Astra") do |message|
          message.with_metadata { "Updated just now" }
          tag.p("Here is the summary you asked for.")
        end
      end

      def user
        render_component(sender: :user) { tag.p("Thanks. Keep the follow-up concise.") }
      end

      def system
        render_component(sender: :system) { tag.p("Conversation archived") }
      end

      def compact
        render_component(sender: :assistant, density: :compact) { tag.p("A compact message.") }
      end
    end
  end
end
