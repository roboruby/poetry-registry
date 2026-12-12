# frozen_string_literal: true

module Community
  module AstryxComponentChatLayout
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(id: "chat-layout-preview", class: "h-96") do |layout|
          layout.with_composer { "The composer goes here." }
          layout.with_empty_state { "No messages yet" }
          nil
        end
      end

      def compact
        render_component(id: "chat-layout-preview-compact", density: :compact, list_density: :compact,
                         class: "h-96") do |layout|
          layout.with_composer { "The composer goes here." }
          layout.with_empty_state { "No messages yet" }
          nil
        end
      end

      def spacious_without_pill
        render_component(id: "chat-layout-preview-spacious", density: :spacious, scroll_button: false,
                         list_gap: 2, class: "h-96") do |layout|
          layout.with_composer { "The composer goes here." }
          layout.with_empty_state { "No messages yet" }
          nil
        end
      end
    end
  end
end
