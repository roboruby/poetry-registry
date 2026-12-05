# frozen_string_literal: true

module Community
  module AssistantUiFile
    # A file part of a chat message: an icon chosen by the file's type, its
    # name (or a label such as "PDF file"), its size when the data is
    # carried inline, and a download link. An audio or video file with a
    # playable address shows the media player instead, with the size and
    # the download link beneath it.
    #
    # The part is a hash, symbol or string keys:
    #   { id:, type: "file", src:, name:, content_type:, source_type: "url" | "id" | nil, status: }
    # src: is an http(s) or blob URL, a data: URI or bare base64. An id
    # source, an unsafe scheme or a malformed data URI gets no download.
    # A source_type other than "url" or "id" is ignored, a src that is not
    # a string leaves a plain row with no size, download or player, and a
    # missing content_type reads as application/octet-stream.
    # With an id: the root is "part_<id>" with data-status, so a Turbo
    # Stream can replace it.
    #
    # Adapted from assistant-ui's file (MIT, Copyright (c) 2026 AgentbaseAI
    # Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A file part in a message
    #   <%= assistant_ui_file(part: part) %>
    # @example Quieter, smaller
    #   <%= assistant_ui_file(part: part, variant: :muted, size: :sm) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_file

      VARIANTS = %i[outline ghost muted].freeze
      SIZES = %i[sm default lg].freeze
      BASE64_CHAR = %r{[^A-Za-z\d+/]}
      BASE64_SPACE = /[\t\n\f\r ]/
      SAFE_PREFIX = %r{\A(data:|https?://|blob:)}i
      URL_PREFIX = %r{\A(https?://|blob:)}i

      AGENT_RULES = [
        "part: is a file part hash {id:, type: \"file\", src:, name:, content_type:, source_type:, status:}, symbol or string keys; " \
        "src: is an http(s)/blob URL, a data: URI or bare base64, source_type: \"url\", \"id\" or nil.",
        "An audio/* or video/* part with a playable src renders the media player; everything else the inline row."
      ].freeze

      option :part, ActiveModel::Type::Value.new, required: true, doc: "The file part, a hash with symbol or string keys."
      style :variant, default: :outline, variants: VARIANTS, doc: "outline (a border), ghost (none) or muted (a muted fill)."
      style :size, default: :default, variants: SIZES, doc: "sm, default or lg padding and text."

      part "assistant-ui-file", "The root; \"part_<id>\" when the part has an id",
           states: { "data-status" => { condition: "the part's status", values: %w[running complete error] } }
      part "assistant-ui-file-icon", "The type icon"
      part "assistant-ui-file-name", "The file name, or a label from its type"
      part "assistant-ui-file-size", "The size, when the data is inline"
      part "assistant-ui-file-download", "The download link"
      part "assistant-ui-file-player", "The audio or video player"

      def root_attributes
        attrs = { "data-variant" => variant, "data-size" => size }
        attrs["data-media"] = media_kind.to_s if media?
        if file[:id].present?
          attrs["id"] = "part_#{file[:id]}"
          attrs["data-status"] = file[:status].presence&.to_s || "complete"
        end
        super(attrs)
      end

      # The media root is the original's column, not the bordered row.
      def css(element = nil, **options)
        element.nil? && media? ? super(:media_root, **options) : super
      end

      def media? = !href.nil? && !media_kind.nil?

      private

      def file = @file ||= part.to_h.with_indifferent_access

      def data = file[:src].is_a?(String) ? file[:src] : nil

      # A part read back from storage can hold anything: a type that is not
      # a string is a plain binary file, a name that is not text (a number,
      # a hash) is no name, and only the two source types count. A blob's
      # filename is text.
      def mime_type = (file[:content_type] if file[:content_type].is_a?(String)).presence || "application/octet-stream"

      def source_type = %w[url id].find { _1 == file[:source_type].to_s }

      def filename
        name = file[:name]
        text = name.is_a?(String) || name.is_a?(Symbol) || (defined?(ActiveStorage::Filename) && name.is_a?(ActiveStorage::Filename))
        name.to_s.presence if text
      end

      def media_kind
        type = mime_type.downcase
        return :audio if type.start_with?("audio/")

        :video if type.start_with?("video/")
      end

      def kind = @kind ||= data && file_data_kind(data, source_type)

      def href = (defined?(@href) ? @href : @href = data && file_href(data, mime_type, source_type))

      def show_size? = %w[base64 data-uri].include?(kind)

      def size_label = format_file_size(kind == "data-uri" ? data_url_size(data) : base64_size(data))

      def display_name = filename || file_label(mime_type)

      def download_attributes
        attrs = { "href" => href, "download" => filename || "download", "aria-label" => "Download #{filename || 'file'}" }
        attrs.merge!("target" => "_blank", "rel" => "noopener noreferrer") if kind == "url"
        attrs
      end

      def icon(name, element) = render(Poetry::Ui::Icon::Component.new(name: name, class: css(element), "aria-hidden": true))

      # getMimeTypeIcon: lucide names for the original's icons.
      def mime_type_icon(type)
        type = type.downcase
        return :image if type.start_with?("image/")
        return :"file-text" if type == "application/pdf"
        return :braces if type == "application/json"
        return :"file-text" if type.start_with?("text/")
        return :music if type.start_with?("audio/")
        return :video if type.start_with?("video/")

        :file
      end

      # getFileDataKind: "data-uri", "url", "base64" or "id".
      def file_data_kind(value, source)
        return "data-uri" if source == "url" && value.match?(/\Adata:/i)
        return source if source
        return "data-uri" if value.match?(/\Adata:/i)
        return "url" if value.match?(URL_PREFIX)

        "base64"
      end

      # isUnsafeScheme: any scheme but data:, http(s): and blob:.
      def unsafe_scheme?(value) = value.match?(/\A[a-z][a-z\d+.-]*:/i) && !value.match?(SAFE_PREFIX)

      # getFileHref: nil for an id source, an unsafe scheme or a malformed
      # data URI; bare base64 becomes a data URI of the part's type.
      def file_href(value, type, source)
        return if unsafe_scheme?(value)

        case file_data_kind(value, source)
        when "id" then nil
        when "data-uri" then value.match?(/\Adata:[^,]*,/i) ? value : nil
        when "url" then value.match?(URL_PREFIX) ? value : nil
        else "data:#{type};base64,#{value}"
        end
      end

      # getBase64PayloadSize: decoded bytes, or 0 when the payload is not
      # well-formed base64. Indices agree with JavaScript's UTF-16 ones up
      # to the first non-base64 character, which is all the check reads.
      def base64_payload_size(payload)
        padding = if payload.end_with?("==") then 2 elsif payload.end_with?("=") then 1 else 0 end
        first_non_base64 = payload.index(BASE64_CHAR)
        length = payload.length
        return 0 if (first_non_base64 && first_non_base64 != length - padding) ||
                    length % 4 == 1 || (padding.positive? && length % 4 != 0)

        (length * 3 / 4) - padding
      end

      # getBase64Size: whitespace is ignored.
      def base64_size(value) = base64_payload_size(value.gsub(BASE64_SPACE, ""))

      # getDataUrlSize: the payload between the first comma and the
      # fragment; base64 payloads decode percent escapes and drop
      # whitespace, others count UTF-8 bytes with each escape as one byte.
      def data_url_size(value)
        ending = value.index("#") || value.length
        comma = value.index(",")
        return 0 if comma.nil? || comma >= ending

        payload = value[(comma + 1)...ending]
        if value[0...comma].match?(/;base64\z/i)
          if payload.match?(/[%\t\n\f\r ]/)
            payload = payload.gsub(/%(\h{2})/) { Regexp.last_match(1).to_i(16).chr(Encoding::UTF_8) }.gsub(BASE64_SPACE, "")
          end
          return base64_payload_size(payload)
        end

        # TextEncoder writes U+FFFD (3 bytes) for what it cannot encode.
        payload.gsub(/%\h{2}/, "_").encode(Encoding::UTF_8, invalid: :replace, undef: :replace, replace: "�")
               .scrub("�").bytesize
      end

      # getFileLabel: "PDF file", "Text file", or "File" for octet-stream.
      def file_label(type)
        subtype = type.downcase[%r{\A[^/;]+/(?:x-)?(?:[^;+]*\.)?([^;+.[[:space:]]﻿]+)}, 1]
        return "File" if subtype.nil? || subtype == "octet-stream"
        return "Text file" if subtype == "plain"

        "#{subtype.upcase} file"
      end

      # formatFileSize: toFixed(1), which rounds a tie up.
      def format_file_size(bytes)
        return "#{bytes} B" if bytes < 1024
        return "#{tenths(Rational(bytes, 1024))} KB" if bytes < 1024 * 1024

        "#{tenths(Rational(bytes, 1024 * 1024))} MB"
      end

      def tenths(value)
        whole = (value * 10).round(half: :up)
        "#{whole / 10}.#{whole % 10}"
      end
    end
  end
end
