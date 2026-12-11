# frozen_string_literal: true

module Community
  module CultUiThreeDCarousel
    # A ring of pictures on a cylinder seen in perspective. Drag it sideways
    # and it turns, faster the further the pointer is held from where the
    # drag began; let go and it coasts on a spring by the pointer's last
    # speed. Pressing a picture opens it in a black rounded panel that grows
    # from the middle of the window, the picture easing up to its own size;
    # pressing the panel or Escape closes it, with focus back on the
    # picture's face. Each face is a button named by its picture's
    # alternative text; a face that takes focus from the keyboard turns to
    # the front, and the arrow keys move to the next face round. Under
    # reduced motion the cylinder stops where it is let go and the panel
    # opens and closes at once.
    #
    # Adapted from cult-ui's three-d-carousel (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The React
    # version builds its fourteen pictures from keywords inside the
    # component; here images: is the list, each a picture's address and
    # its alternative text, and the open picture is a native modal dialog.
    # Each face's place on the cylinder is set by a <style> block built
    # from the instance id, carrying the page's Content Security Policy
    # nonce.
    #
    # @example Pictures from the host's own storage
    #   <%= cult_ui_three_d_carousel(images: @photos.map { |photo| { src: url_for(photo.image), alt: photo.caption } }) %>
    # @example A named carousel
    #   <%= cult_ui_three_d_carousel(label: "City at night", images: [
    #         { src: "https://picsum.photos/200/300?night", alt: "night" },
    #         { src: "https://picsum.photos/200/300?city", alt: "city" },
    #         { src: "https://picsum.photos/200/300?sky", alt: "sky" }
    #       ]) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_three_d_carousel

      CONTROLLER = :"community--cult-ui-three-d-carousel"
      SLOT = "cult-ui-three-d-carousel"

      # The English for each name, the default of its lookup.
      ENGLISH = {
        "label" => "Photo carousel",
        "roledescription" => "carousel",
        "close" => "Close"
      }.freeze

      AGENT_RULES = [
        "images: is a list of { src:, alt: } hashes: src is the picture's address (never bundled), alt the words a " \
        "screen reader says for it, which also name its face. The original shows fourteen; the ring's size stays the " \
        "same, so fewer pictures make wider faces.",
        "The box is 500 px tall and as wide as its container; class: changes the height (h-96).",
        "Dragging turns it; pressing a picture opens it in a modal panel that Escape or a press closes. " \
        "label: names the carousel for screen readers."
      ].freeze

      use_stimulus do
        on :root do
          controller(CONTROLLER) { register }
        end
        on :cylinder do
          controller(CONTROLLER) { target :cylinder }
        end
        on :face do
          controller CONTROLLER do
            target :face
            action :open, on: :click
            action :step, on: :keydown
            action :bring, on: :focus
          end
        end
        on :overlay do
          controller CONTROLLER do
            target :overlay
            action :close, on: :click
          end
        end
        on :template do
          controller(CONTROLLER) { target :template }
        end
      end

      option :images, ActiveModel::Type::Value.new, required: true,
                                                     doc: "The pictures, each { src:, alt: }: the picture's address and " \
                                                          "its alternative text, which names its face."
      option :label, :string, doc: "The carousel's name for screen readers; \"Photo carousel\" when blank."

      part SLOT, "The box, 500 px tall, that clips the cylinder; a region named by label:"
      part "#{SLOT}-stage", "Centres the cylinder and gives it its perspective"
      part "#{SLOT}-cylinder", "The ring the faces sit on; a drag turns it"
      part "#{SLOT}-face", "A picture's face: a button that opens the picture"
      part "#{SLOT}-image", "The picture on a face, a rounded square that clears from a blur as it enters"
      part "#{SLOT}-overlay", "The modal dialog that shows the pressed picture; a press or Escape closes it",
           states: { "data-closing" => "shrinking away before it closes" }
      part "#{SLOT}-picture", "The open picture, at its own size, easing up from half"
      part "#{SLOT}-close", "The dialog's close button, for screen readers"
      part "#{SLOT}-template", "The open picture's markup, cloned when a face is pressed"

      # Raises for a list the carousel cannot draw.
      def before_render
        raise ArgumentError, "CultUiThreeDCarousel takes images: as a list of { src:, alt: }" if picture_list.empty?
      end

      def root_attributes
        super({ "id" => instance_id, "role" => "region", "aria-roledescription" => say("roledescription"),
                "aria-label" => label_text })
      end

      # The pictures as the faces draw them: { src:, alt: } with string values.
      #
      # @return [Array<Hash>]
      def picture_list
        @picture_list ||= Array(images).each_with_index.map do |image, index|
          entry = image.respond_to?(:to_h) ? image.to_h.transform_keys(&:to_sym) : {}
          src = entry[:src].to_s
          alt = entry[:alt].to_s
          raise ArgumentError, "images: picture #{index + 1} needs src:, its address" if src.blank?
          raise ArgumentError, "images: picture #{index + 1} needs alt:, the words that name it" if alt.blank?

          { src: src, alt: alt }
        end
      end

      # A face: a button that opens its picture in the dialog.
      #
      # @return [Hash]
      def face_attributes
        element_attributes(:face, { "type" => "button", "aria-haspopup" => "dialog", "aria-controls" => overlay_id })
      end

      # The picture on a face.
      #
      # @param image [Hash] { src:, alt: }
      # @return [Hash]
      def image_attributes(image)
        element_attributes(:image, { "src" => image[:src], "alt" => image[:alt], "draggable" => "false" })
      end

      # The dialog, named by the open picture once one is pressed.
      #
      # @return [Hash]
      def overlay_attributes
        element_attributes(:overlay, { "id" => overlay_id, "aria-label" => label_text })
      end

      # The open picture's markup, inert inside its <template>.
      #
      # @return [Hash]
      def picture_attributes = element_attributes(:picture, { "alt" => "", "draggable" => "false" })

      # The words of the dialog's close button.
      #
      # @return [String]
      def close_text = say("close")

      # Each face's place on the ring: the ring's face count on the root and
      # each face's index, as custom properties the item's stylesheet turns
      # into a turn and a push out from the middle.
      #
      # @return [ActiveSupport::SafeBuffer]
      def places_style
        scope = "##{css_ident(instance_id)}"
        rules = [ "#{scope}{--#{SLOT}-count:#{picture_list.size}}" ]
        picture_list.size.times do |index|
          rules << "#{scope} [data-slot=\"#{SLOT}-face\"]:nth-child(#{index + 1}){--#{SLOT}-index:#{index}}"
        end
        element_tag(:style, rules.join.html_safe, nonce: style_nonce) # rubocop:disable Rails/OutputSafety -- built from the escaped instance id and counts alone
      end

      private

      def instance_id = @instance_id ||= poetry_instance_id(SLOT)
      def overlay_id = "#{instance_id}-overlay"
      def label_text = label.presence || say("label")

      def say(entry) = t("community.cult_ui_three_d_carousel.#{entry}", default: ENGLISH.fetch(entry))

      # An id written as a CSS identifier: every character outside letters,
      # digits, hyphens and underscores escaped by its code point, and a
      # leading digit too.
      def css_ident(value)
        value.to_s.each_char.with_index.map do |char, index|
          plain = char.match?(/[A-Za-z_-]/) || (index.positive? && char.match?(/[0-9]/))
          plain ? char : "\\#{char.ord.to_s(16)} "
        end.join
      end

      # The nonce of the page's Content Security Policy for the <style>
      # block: nil where the app sets no policy, and where the render has no
      # request or session to keep one in.
      def style_nonce
        return unless helpers.respond_to?(:content_security_policy_nonce) && helpers.try(:request)

        helpers.content_security_policy_nonce
      rescue ActionDispatch::Request::Session::DisabledSessionError
        nil
      end
    end
  end
end
