# frozen_string_literal: true

module Community
  module AssistantUiAttachment
    # The attachments of a chat message or a composer, one tile each, and
    # the composer's add-attachment button. A tile shows the image (or a
    # file glyph), dims under a spinner while it uploads and under an alert
    # with a destructive ring when the upload failed, names itself in a
    # tooltip (the name, and the error message), and, for an image, opens
    # a full-size preview in a dialog. source: :message lines the tiles up
    # at the end of a user message, a lone image at 96px; source: :composer
    # is the composer's sideways-scrolling row, each tile with a remove
    # button. The row sits inside the message form, and the remove button
    # submits that form to remove_url: as a DELETE of the tile's
    # attachment: _method=delete is the button's own name and value, sent
    # only when it is the button pressed, and the id rides in the URL, so
    # Send never carries either. piece: :add renders the add button,
    # which opens the host's own file input (input_id:).
    #
    # Adapted from assistant-ui's attachment (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example The composer's tiles and its add button
    #   <%= assistant_ui_attachment(attachments: @draft.attachments, source: :composer,
    #                               remove_url: draft_attachment_path(@draft)) %>
    #   <%= file_field_tag :files, multiple: true, id: "composer-files", class: "sr-only" %>
    #   <%= assistant_ui_attachment(piece: :add, input_id: "composer-files") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_attachment

      SOURCES = %i[message composer].freeze
      PIECES = %i[attachments add].freeze
      TYPE_LABELS = { "image" => "Image", "document" => "Document", "file" => "File" }.freeze

      AGENT_RULES = [
        "attachments: is an array of {id:, type: image|document|file, name:, content_type:, src:, status: running|complete|error, error:} " \
        "hashes (string keys work too); an image with src: opens a preview, everything else shows a file glyph.",
        "source: :message for a sent message's row, :composer for the composer's row; remove_url: adds a remove button " \
        "to each composer tile, which expects the row inside a form (the message form): it submits that form as a DELETE " \
        "(_method=delete) to remove_url with ?attachment_id=<id>. piece: :add with input_id: is the add button for the host's file input."
      ].freeze

      option :attachments, ActiveModel::Type::Value.new, default: [], doc: "The tiles, an array of attachment hashes."
      option :source, :symbol, default: :message, doc: "Where the row sits: message or composer."
      option :piece, :symbol, default: :attachments, doc: "attachments (the row of tiles) or add (the add-attachment button)."
      option :remove_url, :string, doc: "Where a composer tile's remove button posts (DELETE, attachment_id); without it, no remove button."
      option :input_id, :string, doc: "The id of the host's file input the add button opens (piece: :add)."

      validates :source, inclusion: { in: SOURCES }
      validates :piece, inclusion: { in: PIECES }

      part "assistant-ui-attachment", "The row of tiles; empty, it hides",
           states: { "data-source" => { condition: "always", values: %w[message composer] } }
      part "assistant-ui-attachment-item", "One attachment: its tile and, in the composer, its remove button",
           states: { "data-status" => { condition: "always", values: %w[running complete error] },
                     "data-type" => { condition: "always", values: %w[image document file] } }
      part "assistant-ui-attachment-overlay", "The uploading or failed veil over the thumbnail"
      part "assistant-ui-attachment-preview", "The full-size image inside the preview dialog"
      part "assistant-ui-attachment-remove", "The composer tile's remove button, a submit button of the form the row sits in"
      part "assistant-ui-attachment-add", "The add-attachment button (piece: :add)"

      # Raises for an add button without the input it opens.
      # @api private
      def before_render
        raise ArgumentError, "assistant_ui_attachment(piece: :add) needs input_id:" if piece == :add && input_id.blank?
      end

      # The add button, or the row with one item per attachment.
      # @api private
      def call
        return add_button if piece == :add

        element_tag(:div, **root_attributes("data-source" => source.to_s)) do
          safe_join(items.map { |attachment| item(attachment) })
        end
      end

      private

      # Each attachment as an indifferent hash with what the tile reads
      # worked out: the original's useAttachmentState on the hash.
      def items
        Array(attachments).map do |raw|
          attachment = raw.to_h.with_indifferent_access
          type = attachment[:type].to_s
          status = attachment[:status].presence&.to_s || "complete"
          image = type == "image"
          attachment.merge(
            name: attachment[:name].to_s,
            image:,
            preview_src: (attachment[:src].presence if image),
            type_label: TYPE_LABELS.fetch(type, type),
            uploading: status == "running",
            failed: status == "error",
            error_message: (attachment[:error].presence || "Upload failed" if status == "error"),
            status:
          )
        end
      end

      def item(attachment)
        attrs = { class: css(source == :composer ? :item_composer : :item),
                  data: { slot: "assistant-ui-attachment-item", status: attachment[:status], type: attachment[:type] } }
        attrs[:id] = "attachment_#{attachment[:id]}" if attachment[:id].present?
        content_tag(:div, **attrs) do
          safe_join([ tooltip(attachment), (remove_control(attachment) if source == :composer && remove_url.present?) ].compact)
        end
      end

      # The name (and error) bubble over the tile, which is also the
      # preview's trigger when the attachment has one.
      def tooltip(attachment)
        options = { side: :top, delay_duration: 0, class: css(:wrapper) }
        options[:key] = "attachment-#{attachment[:id]}-tooltip" if attachment[:id].present?
        render(Poetry::Ui::Tooltip::Component.new(**options)) do |tip|
          tip.with_trigger(compose: true) do |tip_wiring|
            attachment[:preview_src] ? preview(attachment, tip_wiring) : tile(attachment, tip_wiring)
          end
          bubble(attachment)
        end
      end

      def bubble(attachment)
        safe_join([ attachment[:name],
                   (content_tag(:p, attachment[:error_message], class: css(:error_message)) if attachment[:error_message]) ].compact)
      end

      # The dialog showing the image at full size; its focus moves in on
      # open and back to the tile on close (the native <dialog>).
      def preview(attachment, tip_wiring)
        options = { content_class: css(:preview_dialog), class: css(:wrapper) }
        options[:key] = "attachment-#{attachment[:id]}-preview" if attachment[:id].present?
        render(Poetry::Ui::Dialog::Component.new(**options)) do |dialog|
          dialog.with_trigger(compose: true) { |dialog_wiring| tile(attachment, tip_wiring, dialog_wiring) }
          dialog.with_title { "Preview #{attachment[:name]}" }
          content_tag(:div, class: css(:preview_frame)) do
            tag.img(src: attachment[:preview_src], alt: "Preview of #{attachment[:name]}", class: css(:preview_image),
                    data: { slot: "assistant-ui-attachment-preview" })
          end
        end
      end

      # The thumbnail: a real button when it opens a preview (Enter and
      # Space open it natively), a focusable group otherwise.
      def tile(attachment, *wirings)
        own = { class: css(:tile), "aria-label": tile_label(attachment),
                data: { preview: attachment[:preview_src] ? "" : nil,
                        error: attachment[:failed] ? "" : nil }.compact }
        own.merge!(attachment[:preview_src] ? { type: "button" } : { role: "group", tabindex: 0 })
        attrs = Poetry::Core::HTML::Attributes.merged(own, *wirings)
        content_tag(attachment[:preview_src] ? :button : :div, attrs) do
          safe_join([ thumb(attachment), overlay(attachment) ].compact)
        end
      end

      def tile_label(attachment)
        name = attachment[:name]
        base = attachment[:preview_src] ? "Preview #{name}" : "#{attachment[:type_label]} attachment #{name}"
        suffix = if attachment[:failed] then ", upload failed"
        elsif attachment[:uploading] then ", uploading"
        else ""
        end
        "#{base}#{suffix}"
      end

      def thumb(attachment)
        render(Poetry::Ui::Avatar::Component.new(src: attachment[:preview_src], class: css(:thumb))) do
          render(Poetry::Ui::Icon::Component.new(name: :"file-text", class: css(:fallback_icon)))
        end
      end

      def overlay(attachment)
        if attachment[:uploading]
          content_tag(:div, render(Poetry::Ui::Icon::Component.new(name: :"loader-circle", class: css(:spinner))),
                      class: css(:uploading), "aria-hidden": "true", data: { slot: "assistant-ui-attachment-overlay" })
        elsif attachment[:failed]
          content_tag(:div, render(Poetry::Ui::Icon::Component.new(name: :"circle-alert", class: css(:alert))),
                      class: css(:failed), "aria-hidden": "true", data: { slot: "assistant-ui-attachment-overlay" })
        end
      end

      # The small scrim button in the tile's corner: a submit button of
      # the form the row sits in, sending it to remove_url: as a DELETE of
      # this attachment. _method=delete is the button's own name and
      # value, sent only when it is the button pressed (the method
      # override reads it from the POST body), and the attachment's id is
      # in the URL. The form's fields go along, unchecked.
      def remove_control(attachment)
        content_tag(:span, class: css(:remove_control), data: { slot: "assistant-ui-attachment-remove" }) do
          render(Community::AssistantUiTooltipIconButton::Component.new(tooltip: "Remove #{attachment[:name]}", side: :top,
                                                                       type: :submit, class: css(:remove), name: "_method", value: "delete",
                                                                       formaction: remove_action(attachment), formmethod: "post",
                                                                       formnovalidate: true, **remove_key(attachment))) do
            render(Poetry::Ui::Icon::Component.new(name: :x, class: css(:remove_icon)))
          end
        end
      end

      # remove_url: with the attachment's id added to its query.
      def remove_action(attachment)
        "#{remove_url}#{remove_url.include?("?") ? "&" : "?"}#{{ attachment_id: attachment[:id] }.to_query}"
      end

      # The remove button keeps its tooltip ids across a Turbo morph.
      def remove_key(attachment)
        attachment[:id].present? ? { key: "attachment-#{attachment[:id]}-remove" } : {}
      end

      # ComposerAddAttachment: a ghost round plus that clicks the host's
      # file input; uploading stays the host's.
      def add_button
        attrs = Poetry::Core::HTML::Attributes.merged(
          html_attributes.except(:class),
          { class: css(:add), aria: { label: "Add Attachment" },
            data: { controller: "community--assistant-ui-attachment",
                    action: "click->community--assistant-ui-attachment#pick",
                    "community--assistant-ui-attachment-input-value": input_id } }
        ).symbolize_keys
        render(Community::AssistantUiTooltipIconButton::Component.new(tooltip: "Add Attachment", side: :bottom, **attrs)) do
          render(Poetry::Ui::Icon::Component.new(name: :plus, class: css(:add_icon)))
        end
      end
    end
  end
end
