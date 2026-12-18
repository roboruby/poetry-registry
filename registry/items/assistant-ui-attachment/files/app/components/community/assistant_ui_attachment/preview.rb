# frozen_string_literal: true

module Community
  module AssistantUiAttachment
    class Preview < Poetry::Core::Preview::Base
      IMAGE = "https://images.unsplash.com/photo-1506744038136-46273834b3fb?w=200"

      def message
        render_component(attachments: [ { id: "a1", type: "image", name: "valley.jpg", src: IMAGE, status: "complete" } ])
      end

      # The row sits in a message form (previews/composer.html.erb), which
      # its remove buttons submit.
      def composer
        render_component(source: :composer, remove_url: "/attachments",
                         attachments: [ { id: "a2", type: "image", name: "valley.jpg", src: IMAGE, status: "complete" },
                                       { id: "a3", type: "document", name: "report.pdf", status: "complete" },
                                       { id: "a4", type: "file", name: "data.csv", status: "error", error: "File too large" } ])
      end

      def add
        render_component(piece: :add, input_id: "files")
      end
    end
  end
end
