# frozen_string_literal: true

module Community
  module AstryxComponentFileInput
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(id: "preview-upload", name: "upload", label: "Upload file", placeholder: "Click to browse", width: 350)
      end

      def resume
        render_component(id: "preview-resume", name: "resume", label: "Resume", accept: ".pdf,.docx", max_size: 5 * 1024 * 1024,
                         description: "PDF or Word document, up to 5 MB", required: true)
      end

      def dropzone
        render_component(id: "preview-photos", name: "photos", label: "Photos", mode: :dropzone, multiple: true, accept: "image/*",
                         max_files: 3, max_size: 2 * 1024 * 1024)
      end

      def tooltip_status
        render_component(id: "preview-notes", label: "Notes", status_variant: :tooltip, label_tooltip: "Plain text works best")
      end

      def error
        render_component(id: "preview-contract", label: "Contract", status: :error, status_message: "Upload a signed copy")
      end

      def warning_tip
        render_component(id: "preview-logo", label: "Logo", status: :warning, status_message: "Use at least 512px",
                         status_variant: :tooltip)
      end

      def disabled
        render_component(id: "preview-locked", label: "Attachments", disabled: true,
                         disabled_message: "Uploads are locked until your profile is verified")
      end

      def loading
        render_component(id: "preview-busy", label: "Video", mode: :dropzone, loading: true)
      end
    end
  end
end
