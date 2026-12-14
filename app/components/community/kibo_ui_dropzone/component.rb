# frozen_string_literal: true

module Community
  module KiboUiDropzone
    # A file dropzone that is one large outline button: at rest it shows the
    # upload icon in a muted square, "Upload files" (or "Upload a file"),
    # "Drag and drop or click to upload" and a caption naming the accepted
    # types and sizes. A click, or Enter or Space while it has focus, opens
    # the picker; files dragged over it ring the button. Chosen or dropped
    # files are checked against accept:, min_size:, max_size: and
    # max_files:. When all pass, the button shows their names ("Drag and
    # drop or click to replace" under them) and dispatches
    # community--kibo-ui-dropzone:drop with { files }; when any fails it
    # keeps what it showed and dispatches community--kibo-ui-dropzone:error
    # with { message }, the first refusal in words. The native file input
    # beside the button holds the shown files, so a form posts them.
    # preview: true shows the first image chosen across the whole button.
    #
    # Adapted from Kibo UI's dropzone (MIT, Copyright (c) 2023 — Present
    # shadcnblocks), https://github.com/shadcnblocks/kibo. The original's
    # Dropzone, DropzoneEmptyState and DropzoneContent are one component
    # here; a custom empty state is its with_empty_state slot.
    #
    # @example Photos for an album, posted with the form
    #   <%= form_with model: @album do |form| %>
    #     <%= kibo_ui_dropzone(name: "album[photos][]", accept: { "image/*" => [] }, max_files: 10,
    #                          min_size: 1.kilobyte, max_size: 10.megabytes) %>
    #   <% end %>
    # @example A cover image shown once chosen
    #   <%= kibo_ui_dropzone(name: "cover", accept: { "image/*" => [".png", ".jpg", ".jpeg"] }, preview: true) %>
    # @example A custom empty state
    #   <%= kibo_ui_dropzone(name: "document") do |dropzone| %>
    #     <% dropzone.with_empty_state do %>
    #       <div class="flex w-full items-center gap-4 p-8">
    #         <%= poetry_icon(name: :upload, class: "size-6") %>
    #         <p class="text-left">Upload a file</p>
    #       </div>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :kibo_ui_dropzone

      # The units the caption counts bytes in, each 1024 of the one before.
      UNITS = %w[B KB MB GB TB PB].freeze

      AGENT_RULES = [
        "Render it inside the form that sends the files and give it name: (ending in [] when max_files: is not 1).",
        "accept: is the original's map of MIME types to extensions ({ \"image/*\" => [\".png\"] }), or a list of types.",
        "Listen for community--kibo-ui-dropzone:drop (detail { files }) and :error (detail { message }); " \
        "the limits are checked in the browser only, so validate the files on the server too."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--kibo-ui-dropzone" do
            register
            value :accept, from: :accept_attribute
            value :max_files
            value :min_size, if: :min_size
            value :max_size, if: :max_size
            value :messages, from: :rejection_messages
            value :more, from: :more_text
            value :preview, if: :preview
            action :enter, on: :dragenter
            action :over, on: :dragover
            action :leave, on: :dragleave
            action :drop, on: :drop
          end
        end
        on :surface do
          controller :"community--kibo-ui-dropzone" do
            target :surface
            action :open, on: :click
          end
        end
        on :input do
          controller :"community--kibo-ui-dropzone" do
            target :input
            action :pick, on: :change
          end
        end
        on(:empty) { controller(:"community--kibo-ui-dropzone") { target :empty } }
        on(:content) { controller(:"community--kibo-ui-dropzone") { target :content } }
        on(:names) { controller(:"community--kibo-ui-dropzone") { target :names } }
        on(:preview) { controller(:"community--kibo-ui-dropzone") { target :preview } }
        on(:template) { controller(:"community--kibo-ui-dropzone") { target :template } }
      end

      renders_one :empty_state, doc: "Replaces the empty state inside the button: the original's DropzoneEmptyState children."

      option :name, :string, doc: "The file input's name, the param a form posts (ending in [] when max_files: is not 1)."
      option :accept, ActiveModel::Type::Value.new,
             doc: "Accepted files: a map of MIME types to extensions ({ \"image/*\" => [\".png\"] }), a list, or " \
                  "\"image/*,.pdf\". The caption names the types."
      option :max_files, :integer, default: 1, doc: "The most files one choice may hold; 0 takes any number."
      option :min_size, :integer, doc: "The smallest file accepted, in bytes (1.kilobyte)."
      option :max_size, :integer, doc: "The largest file accepted, in bytes (10.megabytes)."
      option :disabled, :boolean, default: false, doc: "Dims the button and takes no click, key or drop."
      option :preview, :boolean, default: false,
                       doc: "Once an image is chosen, it covers the button in place of the names."
      option :surface_class, :string, doc: "Classes for the button itself, as the original's className."

      validates :max_files, numericality: { greater_than_or_equal_to: 0 }

      part "kibo-ui-dropzone", "The dropzone: the button and the file input beside it; drags and drops land here"
      part "kibo-ui-dropzone-surface", "The outline Button the whole dropzone is",
           states: { "data-dragging" => "set while files are dragged over the dropzone (the ring)" }
      part "kibo-ui-dropzone-input", "The hidden native file input that holds the shown files for a form"
      part "kibo-ui-dropzone-empty", "The empty state: icon, title, prompt and caption, or with_empty_state"
      part "kibo-ui-dropzone-content", "The chosen files' state: icon, their names and the replace prompt"
      part "kibo-ui-dropzone-names", "The chosen files' names, three at most and how many more"
      part "kibo-ui-dropzone-preview", "With preview:, the box the first chosen image covers the button from"
      part "kibo-ui-dropzone-badge", "The muted square holding the upload icon"
      part "kibo-ui-dropzone-title", "The empty state's title: Upload a file, or Upload files"
      part "kibo-ui-dropzone-prompt", "Drag and drop or click to upload"
      part "kibo-ui-dropzone-caption", "The accepted types and sizes, when there are limits"
      part "kibo-ui-dropzone-replace", "Drag and drop or click to replace, under the names"
      part "kibo-ui-dropzone-template", "With preview:, the image the controller copies into the preview box"
      part "kibo-ui-dropzone-image", "With preview:, the chosen image, covering the button"

      private

      def multiple? = max_files != 1

      # The original's accept map, from a Hash, a list or a comma list.
      def accept_map
        @accept_map ||= case accept
        when nil then {}
        when Hash then accept.to_h { |type, extensions| [ type.to_s, Array(extensions).map(&:to_s) ] }
        else Array(accept).flat_map { _1.to_s.split(",") }.map(&:strip).compact_blank.index_with { [] }
        end
      end

      # The native accept list: every type, then its extensions.
      def accept_attribute = accept_map.flat_map { |type, extensions| [ type, *extensions ] }.join(",")

      def title_text
        key, words = multiple? ? [ "files", "Upload files" ] : [ "file", "Upload a file" ]
        t("community.kibo_ui_dropzone.upload_#{key}", default: words)
      end

      def prompt_text = t("community.kibo_ui_dropzone.prompt", default: "Drag and drop or click to upload")
      def replace_text = t("community.kibo_ui_dropzone.replace", default: "Drag and drop or click to replace")
      def more_text = t("community.kibo_ui_dropzone.more", default: "{names} and {count} more")

      # "Accepts image/* between 1.00KB and 10.00MB.", as the original
      # writes it from its accept keys and size limits.
      def caption
        accepts = (t("community.kibo_ui_dropzone.accepts", types: accept_map.keys.to_sentence, default: "Accepts %{types}") if accept_map.any?)
        [ accepts, sizes_text ].compact.join(" ").presence&.then { "#{_1}." }
      end

      def sizes_text
        least = min_size.to_i.positive? && render_bytes(min_size)
        most = max_size.to_i.positive? && render_bytes(max_size)
        if least && most
          t("community.kibo_ui_dropzone.between", min: least, max: most, default: "between %{min} and %{max}")
        elsif least
          t("community.kibo_ui_dropzone.at_least", size: least, default: "at least %{size}")
        elsif most
          t("community.kibo_ui_dropzone.less_than", size: most, default: "less than %{size}")
        end
      end

      # Bytes in the largest unit that keeps the number at 1 or more, two
      # decimals: 1.00KB, 10.00MB.
      def render_bytes(bytes)
        size = bytes.to_f
        unit = 0
        while size >= 1024 && unit < UNITS.size - 1
          size /= 1024
          unit += 1
        end
        format("%<size>.2f%<unit>s", size:, unit: UNITS[unit])
      end

      # The first refusal's words, by why, as the original's file picker
      # library says them.
      def rejection_messages
        types = accept_attribute.split(",")
        {
          type: (t("community.kibo_ui_dropzone.type", types: types.many? ? "one of #{types.join(", ")}" : types.first,
                                                      default: "File type must be %{types}") if types.any?),
          large: (byte_message("large", "larger", max_size) if max_size),
          small: (byte_message("small", "smaller", min_size) if min_size),
          count: t("community.kibo_ui_dropzone.count", default: "Too many files")
        }.compact
      end

      def byte_message(key, word, size)
        t("community.kibo_ui_dropzone.#{key}", size:, default: "File is #{word} than %{size} #{size == 1 ? "byte" : "bytes"}")
      end

      def surface
        Poetry::Ui::Button::Component.new(
          { variant: :outline, disabled: }
            .merge(element_attributes(:surface, { "class" => classnames(css(:surface), surface_class) }))
        )
      end

      def input_attributes
        attrs = { "type" => "file", "name" => name, "accept" => accept_attribute.presence, "aria-label" => title_text,
                  "hidden" => true }.compact
        attrs["multiple"] = true if multiple?
        attrs["disabled"] = true if disabled
        element_attributes(:input, attrs)
      end

      def empty_attributes
        element_attributes(:empty, empty_state? ? { "class" => css(:empty_custom) } : {})
      end
    end
  end
end
