# frozen_string_literal: true

module Community
  module AssistantUiElementsDirectiveText
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(text: "Summarize :file[README.md] using :tool[grep]", icons: { "file" => "file-text" }, fallback_icon: "wrench")
      end
    end
  end
end
