# frozen_string_literal: true

module Community
  module SupabaseDropzoneNextjs
    # A dropzone for uploading files: drop or pick them, see each one listed
    # with an image preview, its size or the reason it was refused, remove
    # any, then press Upload files. The Next.js original uploads each file
    # from the browser to Supabase Storage; here the chosen files post as a
    # multipart form (with the host's CSRF token) to upload_url:, and the
    # host stores them (Active Storage, or Supabase Storage from the server)
    # and redirects back with uploaded: set to show the success state.
    # Drop, the list, the previews and the size, type and count checks are
    # Poetry's FileInput dropzone, shown at once in the browser. A file the
    # checks refuse stays in the list in error with its reason until it is
    # removed (rejections: :chips), as the original lists it; it is never
    # posted, and the Upload files row is gone while any is listed.
    #
    # Adapted from Supabase UI's dropzone-nextjs (Apache-2.0, Copyright
    # Supabase), https://github.com/supabase/supabase. The Supabase client
    # and the use-supabase-upload hook are not part of the port.
    #
    # @example An avatar bucket form
    #   <%= supabase_dropzone_nextjs(upload_url: uploads_path, max_files: 2,
    #         max_file_size: 1.megabyte, allowed_mime_types: ["image/*"]) %>
    class Component < Poetry::Core::Component
      helper :supabase_dropzone_nextjs

      # formatBytes' units, base 1024 to match the refusal lines Poetry's FileInput writes.
      UNITS = %w[bytes KB MB GB TB PB EB ZB YB].freeze

      AGENT_RULES = [
        "upload_url: is a host route that takes the files as params[name] (multipart) and stores them; " \
        "the component never talks to Supabase.",
        "After storing the files, redirect back and pass uploaded: (the count) to show the success state.",
        "Size, type and count limits are advisory in the browser: validate the files on the server too."
      ].freeze

      option :upload_url, :string, doc: "Where the form posts the chosen files (a host route)."
      option :name, :string, default: "files[]", doc: "The files' param name (a name ending in [] for several)."
      option :max_files, :integer, default: 1, doc: "The most files one upload takes."
      option :max_file_size, :integer, doc: "The largest file accepted, in bytes (10.megabytes); none by default."
      option :allowed_mime_types, ActiveModel::Type::Value.new, default: [],
                                                                doc: "Accepted MIME types (image/png, image/*); all by default."
      option :uploaded, :integer, default: 0,
                                  doc: "How many files the host just stored; above zero, the success state shows."

      part "supabase-dropzone-nextjs", "The upload card: the dropzone form, or the success line"
      part "supabase-dropzone-nextjs-actions", "The Upload files row, shown once a file is chosen and while " \
                                               "no refused file is listed"
      part "supabase-dropzone-nextjs-success", "The success line after the host stored the files"

      def before_render
        raise ArgumentError, "supabase_dropzone_nextjs needs upload_url:" if upload_url.blank? && !success?
      end

      private

      def success? = uploaded.to_i.positive?

      def multiple? = max_files.to_i != 1

      def prompt_text
        count = max_files.to_i
        "Upload#{" #{count}" if count > 1} file#{"s" if count != 1}"
      end

      def hint_text
        lines = [ "Drag and drop or select #{multiple? ? "files" : "file"} to upload" ]
        lines << "Maximum file size: #{format_bytes(max_file_size)}" if max_file_size
        lines.join("\n")
      end

      def success_text = "Successfully uploaded #{uploaded} file#{"s" if uploaded.to_i > 1}"

      def accept = Array(allowed_mime_types).join(",").presence

      # formatBytes(bytes, 2) from the original, in base 1024 (the original's is 1000)
      # so the hint and FileInput's refusal name the same size; two decimals,
      # trailing zeros dropped.
      def format_bytes(bytes)
        return "0 bytes" if bytes.to_i.zero?

        index = [ (Math.log(bytes) / Math.log(1024)).floor, UNITS.size - 1 ].min
        value = (bytes / (1024.0**index)).round(2)
        "#{value == value.to_i ? value.to_i : value} #{UNITS[index]}"
      end

      def file_input
        Poetry::Ui::FileInput::Component.new(
          variant: :dropzone, name: name, multiple: multiple?, max_files: (max_files if multiple?),
          max_size: max_file_size, accept: accept, preview: true, rejections: :chips,
          prompt: prompt_text, hint: hint_text
        )
      end
    end
  end
end
