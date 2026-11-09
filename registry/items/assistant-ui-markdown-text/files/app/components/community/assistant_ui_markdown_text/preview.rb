# frozen_string_literal: true

module Community
  module AssistantUiMarkdownText
    class Preview < Poetry::Core::Preview::Base
      TEXT = <<~MD
        ## Setup

        Install with **Bundler**, then run `bin/rails db:migrate`.

        ```ruby
        gem "poetry"
        ```
      MD

      def default
        render_component(part: { id: "txt_1", type: "text", text: TEXT, status: "complete" })
      end

      def running
        render_component(part: { id: "txt_2", type: "text", text: "Reading the schema", status: "running" })
      end
    end
  end
end
