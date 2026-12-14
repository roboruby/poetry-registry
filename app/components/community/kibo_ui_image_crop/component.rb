# frozen_string_literal: true

module Community
  module KiboUiImageCrop
    # An image cropper: a selection box over an image, the outside dimmed,
    # eight handles round the box (the four corners alone with aspect:),
    # and under it Apply and Reset as ghost icon buttons. A drag inside the
    # box moves it, a drag on a handle or an edge resizes it, and a drag
    # outside it draws a new box (unless keep_selection:). The focused box
    # moves by the arrow keys (Shift by ten pixels, Ctrl or Cmd by a
    # hundred); a focused handle resizes by them. The first box is centred:
    # 90% of the image, or with aspect: the largest box of that ratio that
    # fits 90% of the width. Apply draws the box to a PNG at the size it is
    # shown, smaller again until it fits max_image_size:, and dispatches
    # community--kibo-ui-image-crop:crop with { dataUrl }; with name:, a
    # hidden input carries it for a form. Reset puts the first box back.
    #
    # The image comes from src: (the host's own file or an Active Storage
    # URL, rendered with crossorigin="anonymous": an image from another
    # address must allow it, or the canvas refuses to read it), or from a
    # file chosen in the browser: picker: renders a file field while there
    # is no image, shows the cropped result after Apply, and adds a button
    # that goes back to the field; any file field on the page that names
    # the cropper's id (data-kibo-ui-image-crop-for) loads its file too.
    # Buttons anywhere on the page command it by its id: --apply, --reset
    # and --clear.
    #
    # Apply and Reset are Poetry's Button with Lucide icons, the file field
    # Poetry's Input.
    #
    # Adapted from Kibo UI's image-crop (MIT, Copyright (c) 2023 — Present
    # shadcnblocks), https://github.com/shadcnblocks/kibo, and from the
    # crop engine it runs on, react-image-crop (ISC, Copyright (c) 2015,
    # Dominic Tobias), https://github.com/dominictobias/react-image-crop.
    # The React version is an ImageCrop with three parts a page arranges
    # and takes a File; this one renders them in the arrangement of the
    # original's examples and takes a URL.
    #
    # @example A square avatar crop in a form, from a chosen file
    #   <%= form_with model: @profile do |form| %>
    #     <%= kibo_ui_image_crop(aspect: 1, circular: true, picker: true, name: "profile[avatar]",
    #                            max_image_size: 1.megabyte, content_class: "max-w-md") %>
    #   <% end %>
    # @example A stored image, cropped freely, with buttons of the page's own
    #   <%= kibo_ui_image_crop(src: url_for(@photo.image), id: "photo-crop", controls: false) do %>
    #     <%= poetry_button(variant: :outline, size: :sm, command: "--apply", commandfor: "photo-crop") { "Apply Crop" } %>
    #     <%= poetry_button(variant: :outline, size: :sm, command: "--reset", commandfor: "photo-crop") { "Reset" } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :kibo_ui_image_crop

      IDENTIFIER = "community--kibo-ui-image-crop"
      # The handles, clockwise from the top left corner.
      ORDS = %w[nw n ne e se s sw w].freeze
      # The edges, which a drag resizes along one axis.
      EDGES = %w[n e s w].freeze
      # The handles' names, as the original's crop engine words them.
      HANDLE_LABELS = {
        "nw" => "Use the arrow keys to move the north west drag handle to change the crop selection area",
        "n" => "Use the up and down arrow keys to move the north drag handle to change the crop selection area",
        "ne" => "Use the arrow keys to move the north east drag handle to change the crop selection area",
        "e" => "Use the up and down arrow keys to move the east drag handle to change the crop selection area",
        "se" => "Use the arrow keys to move the south east drag handle to change the crop selection area",
        "s" => "Use the up and down arrow keys to move the south drag handle to change the crop selection area",
        "sw" => "Use the arrow keys to move the south west drag handle to change the crop selection area",
        "w" => "Use the up and down arrow keys to move the west drag handle to change the crop selection area"
      }.freeze

      AGENT_RULES = [
        "src: is the image's URL; an image from another address must answer with CORS headers, or Apply cannot read it.",
        "picker: true renders a file field while there is no image and the cropped result after Apply.",
        "Listen for community--kibo-ui-image-crop:crop (detail { dataUrl }, a PNG) to act on Apply; give it name: " \
        "inside a form and a hidden input submits the data URL.",
        "Buttons of the page's own command it by its id: command: \"--apply\", \"--reset\" or \"--clear\" with " \
        "commandfor: the cropper's id."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER.to_sym do
            register
            value :aspect, if: :aspect
            value :circular, if: :circular
            value :min_width, if: :min_width
            value :min_height, if: :min_height
            value :max_width, if: :max_width
            value :max_height, if: :max_height
            value :keep_selection, if: :keep_selection
            value :max_image_size
            value :picker, if: :picker
            value :alt, from: :image_alt
            value :result_alt, from: :result_text
            action :command, on: :command
          end
        end
        on :content do
          controller(IDENTIFIER.to_sym) { target :content }
        end
        on :media do
          controller IDENTIFIER.to_sym do
            target :media
            action :draw, on: :pointerdown
          end
        end
        on :image do
          controller(IDENTIFIER.to_sym) { target :image }
        end
        on :selection do
          controller IDENTIFIER.to_sym do
            target :selection
            action :press, on: :pointerdown
            action :nudge, on: :keydown
          end
        end
        on :handle do
          controller(IDENTIFIER.to_sym) { action :nudge_handle, on: :keydown }
        end
        on :apply do
          controller(IDENTIFIER.to_sym) { action :apply, on: :click }
        end
        on :reset do
          controller(IDENTIFIER.to_sym) { action :reset, on: :click }
        end
        on :clear do
          controller(IDENTIFIER.to_sym) { action :clear, on: :click }
        end
        on :picker do
          controller IDENTIFIER.to_sym do
            target :picker
            action :choose, on: :change
          end
        end
        on :result do
          controller(IDENTIFIER.to_sym) { target :result }
        end
        on :input do
          controller(IDENTIFIER.to_sym) { target :input }
        end
      end

      option :src, :string, doc: "The image's URL: the host's own file, or an Active Storage URL. An image from another " \
                                 "address must answer with CORS headers for Apply to read it."
      option :alt, :string, doc: "The image's alternative text; \"Image to crop\" when blank."
      option :aspect, :float, doc: "The box's width over its height (1 for a square, 16.0 / 9 for wide); free when blank."
      option :circular, :boolean, default: false, doc: "Shows the box and the dimmed outside as a circle (an oval when " \
                                                       "aspect: is not 1). The PNG stays a rectangle."
      option :min_width, :integer, doc: "The box's smallest width, in pixels of the image as shown."
      option :min_height, :integer, doc: "The box's smallest height, in pixels of the image as shown."
      option :max_width, :integer, doc: "The box's largest width, in pixels of the image as shown."
      option :max_height, :integer, doc: "The box's largest height, in pixels of the image as shown."
      option :keep_selection, :boolean, default: false, doc: "A drag outside the box does not draw a new one."
      option :max_image_size, :integer, default: 5 * 1024 * 1024,
                                        doc: "The PNG's largest size in bytes; a larger one is drawn smaller until it fits."
      option :name, :string, doc: "The form parameter a hidden input submits the cropped PNG as, a data URL."
      option :picker, :boolean, default: false,
                                doc: "Renders a file field while there is no image, the cropped result after Apply, and " \
                                     "a button that goes back to the field."
      option :controls, :boolean, default: true,
                                  doc: "Renders Apply and Reset (and with picker:, the button back to the field) as " \
                                       "ghost icon buttons; false leaves the row to the block's buttons."
      option :content_class, :string, doc: "Classes for the crop surface, such as its widest size (max-w-md)."

      validates :aspect, numericality: { greater_than: 0 }, allow_nil: true
      validates :max_image_size, numericality: { greater_than: 0 }
      validates :min_width, :min_height, :max_width, :max_height, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

      part "kibo-ui-image-crop", "The column holding the file field, the crop surface or the result, and the buttons",
           vars: { "--kibo-ui-image-crop-x" => "the box's distance from the image's left edge, in percent",
                   "--kibo-ui-image-crop-y" => "the box's distance from the image's top edge, in percent",
                   "--kibo-ui-image-crop-width" => "the box's width, in percent of the image's",
                   "--kibo-ui-image-crop-height" => "the box's height, in percent of the image's" },
           states: { "data-state" => "empty (no image), cropping, or cropped (the result shown, with picker:)",
                     "data-circular" => "set when circular:",
                     "data-fixed-aspect" => "set when aspect: (the edge handles are hidden)",
                     "data-invisible" => "set while there is no box to show (before the image loads, or a press " \
                                         "outside the box that drew nothing)",
                     "data-drawing" => "set while a new box is being drawn (the handles are hidden)",
                     "data-dragging" => "set while the box is being moved or resized" }
      part "kibo-ui-image-crop-picker", "The file field, while there is no image (picker:)"
      part "kibo-ui-image-crop-content", "The crop surface: the image, the dimmed outside and the box"
      part "kibo-ui-image-crop-media", "The image's frame, where a press outside the box draws a new one"
      part "kibo-ui-image-crop-image", "The image being cropped"
      part "kibo-ui-image-crop-shade", "The dimmed outside: a shadow round a hole the box's shape"
      part "kibo-ui-image-crop-selection", "The box: moved by a drag or the arrow keys"
      part "kibo-ui-image-crop-bar", "An edge's invisible grip, which a drag resizes along one axis"
      part "kibo-ui-image-crop-handle", "A corner or edge handle: a drag or the arrow keys resize the box from it"
      part "kibo-ui-image-crop-result", "The cropped PNG, after Apply (picker:)"
      part "kibo-ui-image-crop-actions", "The row of buttons under the surface"
      part "kibo-ui-image-crop-apply", "The ghost icon button that crops"
      part "kibo-ui-image-crop-reset", "The ghost icon button that puts the first box back"
      part "kibo-ui-image-crop-clear", "The ghost icon button that goes back to the file field (picker:)"
      part "kibo-ui-image-crop-input", "The hidden input that carries the cropped PNG for a form, with name:"

      # The root: the state the surface opens in, and the box's shape.
      def root_attributes
        own = { "data-state" => src.present? ? "cropping" : "empty", "data-invisible" => true }
        own["data-circular"] = true if circular
        own["data-fixed-aspect"] = true if aspect
        super(own)
      end

      # The surface, with the host's classes.
      # @api private
      def content_attributes = element_attributes(:content, { "class" => css(:content, class: content_class) })

      # The image: read across origins, so Apply may draw it.
      # @api private
      def image_attributes
        element_attributes(:image, { "src" => src, "alt" => image_alt, "crossorigin" => "anonymous", "draggable" => "false" })
      end

      # The box: a focusable group the arrow keys move.
      # @api private
      def selection_attributes
        element_attributes(:selection, { "role" => "group", "tabindex" => "0",
                                         "aria-label" => t_label(:selection, "Use the arrow keys to move the crop selection area") })
      end

      # An edge's grip.
      # @api private
      def bar_attributes(ord) = element_attributes(:bar, { "data-ord" => ord })

      # A handle: a button the arrow keys resize the box from.
      # @api private
      def handle_attributes(ord)
        element_attributes(:handle, { "type" => "button", "data-ord" => ord,
                                      "aria-label" => t_label(:"handle_#{ord}", HANDLE_LABELS.fetch(ord)) })
      end

      # The file field: Poetry's Input, for images.
      # @api private
      def picker_field
        render Poetry::Ui::Input::Component.new({ type: "file", accept: "image/*", class: css(:picker),
                                                  "aria-label" => t_label(:picker, "Choose an image to crop"),
                                                  "data-slot" => "kibo-ui-image-crop-picker" }
                                                  .merge(stimulus_attributes_for(:picker)))
      end

      # Apply, Reset or the way back to the field: Poetry's ghost icon button.
      # @api private
      def control(part, icon, text)
        render(Poetry::Ui::Button::Component.new({ variant: :ghost, size: :icon, label: t_label(part, text),
                                                   "data-slot" => "kibo-ui-image-crop-#{part}" }
                                                   .merge(stimulus_attributes_for(part)))) do
          render(Poetry::Ui::Icon::Component.new(name: icon))
        end
      end

      # The hidden input, when name: is given.
      # @api private
      def input_attributes = element_attributes(:input, { "type" => "hidden", "name" => name, "value" => "" })

      private

      def image_alt = alt.presence || t_label(:image, "Image to crop")

      def result_text = t_label(:result, "Cropped")

      def t_label(key, default) = t("community.kibo_ui_image_crop.#{key}", default: default)
    end
  end
end
