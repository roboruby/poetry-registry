# frozen_string_literal: true

module Community
  module AssistantUiElementsMessageAttachment
    # A stack of attachment tiles under a message. Images show a thumbnail,
    # documents and files an icon; a tile with a safe url: is a link. A
    # thumbnail on another host is not fetched unless image_origins: lists
    # its origin, since an address a model or a tool supplied tells its host
    # the chat was viewed; the tile then keeps its plain fill.
    #
    # Adapted from @assistant-ui/elements-message-attachment (MIT, Copyright
    # (c) 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_message_attachment(attachments: [{ id: "a1", type: "file", name: "data.csv", size: "92 KB" }]) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_message_attachment

      SURFACES = Community::AssistantUiElementsSurfacesHelper
      HREF = Community::AssistantUiElementsHrefHelper
      SLOT = "assistant-ui-elements-message-attachment"

      AGENT_RULES = [
        "attachments: are hashes {id:, type:, name:, size:, pages:, src:, url:}; type is image, document or file (anything else is a file).",
        "A tile is a link only when url: passes AssistantUiElementsHrefHelper.safe_href.",
        "An image's src: on another host is drawn only when image_origins: lists its origin ([\"https://cdn.example.com\"]; [\"*\"] is every " \
        "one); a path on the page's host, a data: image and a blob: URL always are.",
        "Each tile's DOM id is attachment_<id>."
      ].freeze

      option :attachments, ActiveModel::Type::Value.new, default: [], doc: "Attachments {id:, type:, name:, size:, pages:, src:, url:}."
      option :image_origins, ActiveModel::Type::Value.new,
             doc: "Origins a thumbnail may load from, such as [\"https://cdn.example.com\"]; [\"*\"] is every one."

      part "assistant-ui-elements-message-attachment", "The stack"
      part "assistant-ui-elements-message-attachment-item", "One tile",
           states: { "data-type" => { condition: "the attachment's type", values: %w[image document file] } }
      part "assistant-ui-elements-message-attachment-thumb", "The image thumbnail"
      part "assistant-ui-elements-message-attachment-name", "The file name"
      part "assistant-ui-elements-message-attachment-meta", "Size and pages"
      part "assistant-ui-elements-message-attachment-icon", "The icon"

      def rows
        Array(attachments).map do |attachment|
          a = attachment.to_h.symbolize_keys
          type = %w[image document].include?(a[:type].to_s) ? a[:type].to_s : "file"
          a.merge(type: type, href: HREF.safe_href(a[:url]), thumb: a[:src].present? && HREF.can_preload?(a[:src].to_s, image_origins))
        end
      end

      def tile_class(row)
        if row[:type] == "image"
          class_names(SURFACES::PAPER, css(:image_tile))
        else
          class_names(SURFACES::FIELD, css(:file_tile), ("hover:bg-foreground/[0.07]" if row[:href]))
        end
      end

      def thumb_class(row) = class_names(css(:thumb), ("group-hover:scale-[1.04]" if row[:href]))

      def meta_text(row)
        text = row[:size].to_s
        text += " · #{row[:pages]} pages" unless row[:pages].nil?
        text
      end

      def icon_for(name:, **attrs) = render(Poetry::Ui::Icon::Component.new(name: name, **attrs))

      def mono_class = class_names(SURFACES::MONO, "text-muted-foreground")
    end
  end
end
