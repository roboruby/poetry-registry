# frozen_string_literal: true

module Community
  module AssistantUiDirectiveText
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(part: { id: "preview", type: "text", text: "Summarize :file[README.md] using :tool[grep]" },
                         icons: { "file" => "file-text" }, fallback_icon: "wrench")
      end
    end
  end
end
