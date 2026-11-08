# frozen_string_literal: true

module Community
  module ToolUiCodeBlock
    class Preview < Poetry::Core::Preview::Base
      SAMPLE = <<~TS
        import { createClient } from "./client";

        const client = createClient({ apiKey: process.env.API_KEY });
        const result = await client.search({ query: "ruby agents" });

        console.log(result.items.length);
      TS

      def default
        render_component(code: SAMPLE, language: "typescript", filename: "search.ts", highlight_lines: [ 3, 4 ])
      end
    end
  end
end
