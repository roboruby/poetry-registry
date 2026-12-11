# frozen_string_literal: true

module Community
  module AstryxComponentChatMessageList
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(class: "h-80") do |list|
          safe_join([ list.message(sender: :user) { tag.p("Can you summarize this report?") },
                      list.message(sender: :assistant) do
                        tag.p("Sure. Revenue is up 12% and churn is flat quarter over quarter.")
                      end ])
        end
      end

      def top
        render_component(class: "h-80", align: :top, density: :compact) do |list|
          list.message(sender: :assistant) { tag.p("Messages start at the top and grow downward.") }
        end
      end

      def empty
        render_component(class: "h-80") do |list|
          list.with_empty_state { tag.p("No messages yet") }
        end
      end
    end
  end
end
