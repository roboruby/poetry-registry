# frozen_string_literal: true

module Community
  module AstryxComponentRichtextRichTextEditor
    class Preview < Poetry::Core::Preview::Base
      # A heading, a paragraph with bold text and a link, and a list.
      SAMPLE = {
        root: {
          type: "root", version: 1, format: "", indent: 0, direction: "ltr",
          children: [
            { type: "heading", tag: "h2", version: 1, format: "", indent: 0, direction: "ltr",
              children: [ { type: "text", text: "Launch plan", format: 0, detail: 0, mode: "normal", style: "", version: 1 } ] },
            { type: "paragraph", version: 1, format: "", indent: 0, direction: "ltr", textFormat: 0, textStyle: "",
              children: [
                { type: "text", text: "Ship the ", format: 0, detail: 0, mode: "normal", style: "", version: 1 },
                { type: "text", text: "beta", format: 1, detail: 0, mode: "normal", style: "", version: 1 },
                { type: "text", text: " on Friday. See the ", format: 0, detail: 0, mode: "normal", style: "", version: 1 },
                { type: "link", url: "https://example.com/plan", rel: "noopener noreferrer", target: "_blank", title: nil,
                  version: 1, format: "", indent: 0, direction: "ltr",
                  children: [ { type: "text", text: "plan", format: 0, detail: 0, mode: "normal", style: "", version: 1 } ] },
                { type: "text", text: ".", format: 0, detail: 0, mode: "normal", style: "", version: 1 }
              ] },
            { type: "list", listType: "bullet", start: 1, tag: "ul", version: 1, format: "", indent: 0, direction: "ltr",
              children: %w[Docs Changelog].each_with_index.map do |word, index|
                { type: "listitem", value: index + 1, version: 1, format: "", indent: 0, direction: "ltr",
                  children: [ { type: "text", text: word, format: 0, detail: 0, mode: "normal", style: "", version: 1 } ] }
              end }
          ]
        }
      }.freeze

      def default
        render_component(id: "preview-notes", name: "notes", label: "Notes", placeholder: "Write something…")
      end

      def toolbar
        render_component(id: "preview-release-notes", label: "Release notes", description: "Capture formatted context for your team.",
                         placeholder: "Write an update…", min_height: 112, width: 480) do |editor|
          editor.with_toolbar
          nil
        end
      end

      def value
        render_component(id: "preview-plan", name: "plan", label: "Plan", value: SAMPLE.to_json, auto_link: true)
      end

      def statuses
        render_component(id: "preview-summary", label: "Summary", status: :error, status_message: "Add a summary before publishing.")
      end

      def read_only
        render_component(id: "preview-published", label: "Published notes", value: SAMPLE, read_only: true)
      end

      def disabled
        render_component(id: "preview-locked", label: "Locked notes", value: SAMPLE, disabled: true)
      end

      def counted
        render_component(id: "preview-bio", label: "Bio", max_length: 160, size: :lg)
      end
    end
  end
end
