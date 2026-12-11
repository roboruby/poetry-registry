# frozen_string_literal: true

module Community
  module AstryxComponentRichtextRichTextView
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(value: Community::AstryxComponentRichtextRichTextEditor::Preview::SAMPLE)
      def unreadable = render_component(value: "{ not json", error_fallback: "This content could not be shown.")
    end
  end
end
