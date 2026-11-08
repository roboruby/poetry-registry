# frozen_string_literal: true

module Community
  module AssistantUiImage
    # An image part of an assistant message. While the part is running it
    # shows a spinner with the filename; when the provider's content filter
    # blocked it, a shield with "Image could not be generated"; otherwise
    # the image, which opens full screen when pressed (or on Enter and
    # Space), with its filename below. A placeholder shows until the image
    # loads and an image-off panel if it fails. source: adds a credit line
    # linking to where the image came from; actions: true adds Download,
    # Copy and, with regenerate_url: and a prompt on the part, Regenerate,
    # a form posting the prompt back to the host.
    #
    # The part is a hash, symbol or string keys:
    #   { id:, type: "image", src:, name:, status: "running" | "complete" | "error", reason:, prompt: }
    # With an id: the root is "part_<id>", so a Turbo Stream can replace it
    # as the server flips its data-status.
    #
    # Adapted from assistant-ui's image (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A generated image in a message
    #   <%= assistant_ui_image(part: part, actions: true, regenerate_url: regenerate_message_path(@message)) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_image

      VARIANTS = %i[outline ghost muted].freeze
      SIZES = %i[sm default lg full].freeze
      RATIOS = { "auto" => :ratio_auto, "1:1" => :ratio_square, "4:3" => :ratio_four_three,
                 "16:9" => :ratio_video, "9:16" => :ratio_portrait }.freeze
      FITS = %i[cover contain].freeze
      EXTENSIONS = { "image/png" => "png", "image/jpeg" => "jpg", "image/jpg" => "jpg", "image/webp" => "webp",
                     "image/gif" => "gif", "image/svg+xml" => "svg" }.freeze
      DOWNLOADABLE = %w[http https blob data].freeze

      AGENT_RULES = [
        "part: is an image part hash {id:, type: \"image\", src:, name:, status:, reason:, prompt:}, symbol or string keys; " \
        "status is \"running\", \"complete\" or \"error\", and reason: \"content-filter\" with status \"error\" shows the blocked panel.",
        "source: is {label:, url:, icon_url:}; its url passes through safe_href. Regenerate renders only with regenerate_url: " \
        "and a prompt on the part, and posts the prompt as the prompt param."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-image" do
            register
            value :src, unless: -> { src.blank? }
          end
        end
        on :trigger do
          controller :"community--assistant-ui-image" do
            target :trigger
            action :open, on: :click
            action :key, on: :keydown
            action :key_up, on: :keyup
          end
        end
        on :preview do
          controller(:"community--assistant-ui-image") { target :preview }
        end
        on :image do
          controller :"community--assistant-ui-image" do
            target :image
            action :loaded, on: :load
            action :failed, on: :error
          end
        end
        on :zoom do
          controller :"community--assistant-ui-image" do
            target :zoom
            action :close, on: :click
            action :closed, on: :close
          end
        end
        on :close do
          controller(:"community--assistant-ui-image") { target :close }
        end
        on :source do
          controller(:"community--assistant-ui-image") { target :source }
        end
        on :source_icon do
          controller :"community--assistant-ui-image" do
            target :icon
            action :icon_failed, on: :error
          end
        end
        on :copy do
          controller(:"community--assistant-ui-image") { action :copy, on: :click }
        end
      end

      option :part, ActiveModel::Type::Value.new, required: true, doc: "The image part, a hash with symbol or string keys."
      style :variant, default: :outline, variants: VARIANTS, doc: "The frame: outline (a border), ghost (none) or muted (a muted fill)."
      style :size, default: :default, variants: SIZES, doc: "The widest it grows: sm 16rem, default 24rem, lg 512px, full the container."
      option :ratio, :string, default: "auto", doc: "The preview's proportions: auto, 1:1, 4:3, 16:9 or 9:16."
      option :fit, :symbol, default: :contain, doc: "How the image fills a fixed ratio: cover or contain."
      option :source, ActiveModel::Type::Value.new, doc: "A credit line, {label:, url:, icon_url:}; label falls back on the url's host."
      option :actions, :boolean, default: false, doc: "Adds Download, Copy and (with regenerate_url:) Regenerate below the image."
      option :regenerate_url, :string, doc: "Where Regenerate posts the part's prompt, as the prompt param."

      validates :ratio, inclusion: { in: RATIOS.keys }
      validates :fit, inclusion: { in: FITS }

      part "assistant-ui-image", "The clipped root; \"part_<id>\" when the part has an id",
           states: { "data-status" => { condition: "the part's status", values: %w[running complete error] } }
      part "assistant-ui-image-trigger", "The button-like wrapper that opens the zoom"
      part "assistant-ui-image-preview", "The preview frame",
           states: { "data-state" => { condition: "the image's load", values: %w[loading loaded error] } }
      part "assistant-ui-image-loading", "The pulsing placeholder until the image loads"
      part "assistant-ui-image-image", "The image"
      part "assistant-ui-image-error", "The panel shown when the image fails to load"
      part "assistant-ui-image-zoom", "The full-screen dialog with the image at its largest"
      part "assistant-ui-image-zoom-image", "The zoomed image"
      part "assistant-ui-image-close", "The zoom's close button"
      part "assistant-ui-image-filename", "The filename below the image"
      part "assistant-ui-image-generating", "The spinner while the part is running"
      part "assistant-ui-image-filtered", "The panel shown when a content filter blocked the image"
      part "assistant-ui-image-source", "The credit line",
           states: { "data-icon-failed" => { condition: "the site icon failed to load", values: %w[true] } }
      part "assistant-ui-image-actions", "Download, Copy and Regenerate"
      part "assistant-ui-image-download", "The download link"
      part "assistant-ui-image-copy", "The copy button"
      part "assistant-ui-image-regenerate", "The regenerate form's submit button"

      def root_attributes
        attrs = { "data-status" => status, "data-variant" => variant, "data-size" => size }
        attrs["id"] = "part_#{image[:id]}" if image[:id].present?
        super(attrs)
      end

      # The image address, for the controller's copy.
      def src = image[:src].to_s

      private

      def image = @image ||= part.to_h.with_indifferent_access

      def status = image[:status].presence&.to_s || "complete"

      def filename = image[:name].presence&.to_s

      def alt = filename || t("community.assistant_ui_image.alt", default: "Image content")

      def running? = status == "running"

      def filtered? = status == "error" && image[:reason].to_s == "content-filter"

      def fixed_ratio? = ratio != "auto"

      def ratio_class = css(RATIOS.fetch(ratio))

      def image_class
        return css(:image_auto) unless fixed_ratio?

        fit == :cover ? css(:image_cover) : css(:image_contain)
      end

      def prompt = image[:prompt].presence&.to_s

      def regenerate? = regenerate_url.present? && prompt.present?

      # The image's own address when a browser may download it: http(s),
      # blob, data or relative to the page.
      def download_href
        return if src.blank?

        scheme = src[/\A\s*([a-zA-Z][a-zA-Z0-9+.\-]*):/, 1]&.downcase
        src if scheme.nil? || DOWNLOADABLE.include?(scheme)
      end

      # The part's name, else image.<ext> from a data URI's type, else the
      # address's last path segment when it names an image file, else image.png.
      def download_name
        return filename if filename

        mime = src[/\Adata:([^;,]+)/i, 1]&.downcase
        return "image.#{EXTENSIONS.fetch(mime, "png")}" if mime

        basename = src_path.split("/").last.to_s
        basename = begin
          URI.decode_uri_component(basename)
        rescue ArgumentError, Encoding::CompatibilityError
          basename
        end
        basename.match?(/\.(png|jpe?g|webp|gif|svg)\z/i) ? basename : "image.png"
      end

      def src_path
        URI.parse(src).path.to_s
      rescue URI::InvalidURIError
        src.split(/[?#]/).first.to_s.sub(%r{\A[a-zA-Z][a-zA-Z0-9+.\-]*://[^/]*}, "")
      end

      def credit = @credit ||= source.present? ? source.to_h.with_indifferent_access : {}

      def source_href = Community::AssistantUiElementsHrefHelper.safe_href(credit[:url])

      def source_label = credit[:label].presence&.to_s || Community::AssistantUiElementsHrefHelper.host_of(credit[:url])

      def source_icon_url = credit[:icon_url].presence&.to_s

      def icon(name, element) = render(Poetry::Ui::Icon::Component.new(name: name, class: css(element)))
    end
  end
end
