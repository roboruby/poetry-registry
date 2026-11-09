# frozen_string_literal: true

module Community
  module AssistantUiSources
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(part: { id: "src_1", type: "source", source_type: "url", url: "https://www.ruby-lang.org/en/",
                                 title: "Ruby Programming Language" })
      end

      def document
        render_component(part: { id: "src_2", type: "source", source_type: "document", title: "quarterly-report.pdf" })
      end
    end
  end
end
