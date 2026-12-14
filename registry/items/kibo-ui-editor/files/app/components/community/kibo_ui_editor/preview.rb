# frozen_string_literal: true

module Community
  module KiboUiEditor
    class Preview < Poetry::Core::Preview::Base
      # A heading, a paragraph with bold text and a link, and a to-do list.
      SAMPLE = {
        type: "doc",
        content: [
          { type: "heading", attrs: { level: 2 }, content: [ { type: "text", text: "Launch plan" } ] },
          { type: "paragraph", content: [
            { type: "text", text: "Ship the " }, { type: "text", text: "beta", marks: [ { type: "bold" } ] },
            { type: "text", text: " on Friday. See the " },
            { type: "text", text: "plan", marks: [ { type: "link", attrs: { href: "https://example.com/plan" } } ] },
            { type: "text", text: "." }
          ] },
          { type: "taskList", content: [
            { type: "taskItem", attrs: { checked: true }, content: [ { type: "paragraph", content: [ { type: "text", text: "Docs" } ] } ] },
            { type: "taskItem", attrs: { checked: false }, content: [ { type: "paragraph", content: [ { type: "text", text: "Changelog" } ] } ] }
          ] }
        ]
      }.freeze

      def default
        render_component(value: SAMPLE, placeholder: "Start typing...", name: "plan",
                         class: "w-full rounded-lg border bg-background p-4") do |editor|
          editor.with_floating_menu
          editor.with_bubble_menu
          nil
        end
      end

      def empty
        render_component(placeholder: "Start typing...", class: "w-full rounded-lg border bg-background p-4")
      end

      def html
        render_component(value: "<h2>Notes</h2><p>Written as <em>HTML</em>.</p>", post_as: :html, name: "notes",
                         class: "w-full rounded-lg border bg-background p-4")
      end

      def counted
        render_component(value: SAMPLE, limit: 280, class: "relative w-full rounded-lg border bg-background p-4 pb-16") do |editor|
          editor.with_count(kind: :characters) { "Characters: " }
          nil
        end
      end

      def read_only
        render_component(value: SAMPLE, editable: false, class: "w-full rounded-lg border bg-background p-4")
      end
    end
  end
end
