# frozen_string_literal: true

module Community
  module AssistantUiFile
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(part: { id: "file_1", type: "file", src: "https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf",
                                 name: "quarterly-report.pdf", content_type: "application/pdf", status: "complete" })
      end

      def inline_data
        render_component(part: { id: "file_2", type: "file", src: "eyJvayI6dHJ1ZX0=", name: "result.json", content_type: "application/json" },
                         variant: :muted, size: :sm)
      end
    end
  end
end
