# frozen_string_literal: true

module Community
  module AstryxComponentTextArea
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(id: "preview-description", name: "description", label: "Description", placeholder: "Enter a description...")
      end

      def counter
        render_component(id: "preview-update", name: "update", label: "Status update", value: "Excited to announce our new dashboard!",
                         placeholder: "What's on your mind?", max_length: 280)
      end

      def icon
        render_component(id: "preview-notes", label: "Meeting notes", description: "Capture key decisions and action items.",
                         placeholder: "What was discussed?", start_icon: :"square-pen")
      end

      def error
        render_component(id: "preview-error", label: "Details", value: "Fix the", status: :error,
                         status_message: "Description must be at least 20 characters.")
      end

      def loading
        render_component(id: "preview-loading", label: "Summary", placeholder: "Generating summary...", loading: true)
      end

      def disabled
        render_component(id: "preview-locked", label: "Notes", value: "Notes are locked", disabled: true,
                         disabled_message: "Notes are locked after submission")
      end

      def alone
        render_component(id: "preview-body", label: "Body", labelled_by: "preview-body-heading", rows: 5)
      end
    end
  end
end
