# frozen_string_literal: true

module Community
  module CultUiHaloDropzone
    # A file dropzone on an animated gradient rim: three blurred blobs
    # travel along the bottom of a 1px frame behind a frosted surface
    # holding an upload mark, a line and a format hint. The surface is the
    # label of a visually hidden file input: a click, or Enter or Space
    # while it has focus, opens the picker, and files dragged over it light
    # the rim until they are dropped. A drop or a pick shows "Upload
    # complete" with a thumbnail per file (an image's own preview, or its
    # file type's glyph) and returns to rest after success_reset_ms:. The
    # files stay in the input, so the form they sit in sends them. Rows
    # under the zone show a host's own uploads: name, size, progress and a
    # remove button. Hover, focus and the drag light the rim as the halo
    # card does; a Stimulus controller keeps the drag, the success state
    # and the input.
    #
    # Adapted from cult-ui's halo-dropzone (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example A dropzone in a form, with the uploads it already holds
    #   <%= form_with model: @post do |form| %>
    #     <%= cult_ui_halo_dropzone(name: "post[files][]", multiple: true, accept: "image/*,application/pdf",
    #                               format_hint: "Images or PDF, up to 10 MB") do |dropzone| %>
    #       <% @post.files.each do |file| %>
    #         <% dropzone.with_upload(name: file.filename.to_s, size: file.byte_size,
    #                                 content_type: file.content_type, progress: 100, done: true) %>
    #       <% end %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_halo_dropzone

      # The image types an upload row previews from its image_url:.
      IMAGE_EXTENSIONS = %w[png jpg jpeg gif webp avif svg bmp ico].freeze

      AGENT_RULES = [
        "The dropzone is a hidden native file input with a label over it: give it name: (a name ending in [] with " \
        "multiple: true), accept: and multiple: as you would file_field, inside the form that sends the files.",
        "Dropped and picked files land in the input, so the form posts them; community--cult-ui-halo-dropzone:files " \
        "carries them (detail.files) for a script that uploads at once.",
        "Rows of uploads are with_upload(name:, size:, progress:, done:) from your own records; the remove button " \
        "takes the row away and dispatches community--cult-ui-halo-dropzone:remove on it (cancel it to keep the row).",
        "show_success_thumbnails: false when rows below already show the files; success_reset_ms: 0 keeps the " \
        "success state until the next drop."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-halo-dropzone" do
            register
            value :reset, from: :success_reset_ms
            value :multiple
            value :disabled
            value :empty_label
            value :success_label
            action :morphed, on: :"turbo:morph-element"
          end
        end
        on :input do
          controller :"community--cult-ui-halo-dropzone" do
            target :input
            action :pick, on: :change
          end
        end
        on :zone do
          controller :"community--cult-ui-halo-dropzone" do
            target :zone
            action :enter, on: :dragenter
            action :leave, on: :dragleave
            action :over, on: :dragover
            action :drop, on: :drop
            action :key, on: :keydown
          end
        end
        # The thumbnails are the client's and the server renders the list
        # empty: a morph leaves it as it is.
        on :thumbnails do
          controller :"community--cult-ui-halo-dropzone" do
            target :thumbnails
            action :keep, on: :"turbo:before-morph-element"
          end
        end
        on :thumbnail_template do
          controller(:"community--cult-ui-halo-dropzone") { target :thumbnail }
        end
        on :glyph_template do
          controller(:"community--cult-ui-halo-dropzone") { target :glyph }
        end
        on :upload_remove do
          controller(:"community--cult-ui-halo-dropzone") { action :remove, on: :click }
        end
      end

      option :name, :string, doc: "The file input's name, as the form sends it (a name ending in [] with multiple: true)."
      option :accept, :string, doc: "The file input's accept list (\"image/*,application/pdf,.docx\"), for the picker."
      option :multiple, :boolean, default: false, doc: "Takes several files at once; else a drop keeps its first file."
      option :disabled, :boolean, default: false,
                                  doc: "Dims the zone and ignores clicks, keys and drops; the input is disabled too."
      option :translucent, :boolean, default: true,
                                     doc: "A frosted surface the rim shows through; false paints it solid in the card colour."
      option :success_reset_ms, :integer, default: 2400,
                                          doc: "How long the success state shows before the zone returns to rest, in " \
                                               "milliseconds; 0 keeps it until the next drop or pick."
      option :empty_label, :string, default: "Drop files here or browse", doc: "The line at rest, and the zone's name."
      option :success_label, :string, default: "Upload complete", doc: "The line after a drop or a pick."
      option :format_hint, :string, default: "PNG, JPG, PDF up to 10MB",
                                    doc: "The muted line under the line at rest; a blank string hides it."
      option :show_success_thumbnails, :boolean, default: true,
                                                 doc: "Shows a thumbnail per file in the success state; false when rows " \
                                                      "below show the files."

      renders_one :idle_icon, doc: "The mark in the round badge at rest; Poetry's upload icon when not given."
      renders_many :uploads,
                   doc: "One row of a host's upload: name:, size: in bytes, progress: from 0 to 100, done: true when " \
                        "finished, content_type: and image_url: for its preview, removable: false to hide the remove " \
                        "button; id: and data: ride onto the row.",
                   renders: lambda { |name:, size: nil, progress: 0, done: false, content_type: nil, image_url: nil, removable: true, **attrs|
                     upload_list << { name: name.to_s, size: size, progress: progress.to_f.clamp(0, 100), done: done ? true : false,
                                      content_type: content_type, image_url: image_url, removable: removable, attrs: attrs }
                     nil
                   }

      part "cult-ui-halo-dropzone", "The root: the input, the zone, the thumbnails' templates and the upload rows",
           states: {
             "data-translucent" => { condition: "always - translucent:", values: %w[true false] },
             "data-disabled" => "disabled: true",
             "data-dragging" => "files are dragged over the zone (controller-written, enter and leave counted)",
             "data-state" => { condition: "after the first drop or pick (controller-written)", values: %w[success idle] }
           }
      part "cult-ui-halo-dropzone-input", "The visually hidden file input, the form's value"
      part "cult-ui-halo-dropzone-zone", "The label the picker opens from; its aria-label names the files after a drop"
      part "cult-ui-halo-dropzone-frame", "The 1px frame the rim shows through"
      part "cult-ui-halo-dropzone-rim", "The rim layer, clipped to the frame's corners"
      part "cult-ui-halo-dropzone-glow", "The rim's bottom 58%: its opacity rises while the zone is lit"
      part "cult-ui-halo-dropzone-blob-primary", "The widest blob, travelling over 6 seconds"
      part "cult-ui-halo-dropzone-blob-secondary", "The warm blob, travelling over 5 seconds"
      part "cult-ui-halo-dropzone-blob-tertiary", "The cool blob, travelling over 4 seconds"
      part "cult-ui-halo-dropzone-surface", "The surface holding the state at rest or the success state"
      part "cult-ui-halo-dropzone-trail", "The light along the rim, rendered unless disabled:"
      part "cult-ui-halo-dropzone-trail-band", "The band the light shows in, masked to the frame's border"
      part "cult-ui-halo-dropzone-trail-bloom", "The light's soft bloom"
      part "cult-ui-halo-dropzone-trail-bloom-fill", "The bloom's gradient"
      part "cult-ui-halo-dropzone-trail-core", "The light's brighter core"
      part "cult-ui-halo-dropzone-trail-core-fill", "The core's gradient"
      part "cult-ui-halo-dropzone-idle", "The state at rest: the mark, the line and the hint"
      part "cult-ui-halo-dropzone-idle-icon", "The round badge holding the upload mark"
      part "cult-ui-halo-dropzone-empty-label", "The line at rest"
      part "cult-ui-halo-dropzone-format-hint", "The muted line under it"
      part "cult-ui-halo-dropzone-success", "The success state: the check, the line and the thumbnails"
      part "cult-ui-halo-dropzone-success-badge", "The check and the success line"
      part "cult-ui-halo-dropzone-success-mark", "The round mark holding the check"
      part "cult-ui-halo-dropzone-success-label", "The success line"
      part "cult-ui-halo-dropzone-thumbnails", "The thumbnails' list the controller fills (show_success_thumbnails:)"
      part "cult-ui-halo-dropzone-thumbnail-template", "The <template> of one thumbnail the controller clones per file"
      part "cult-ui-halo-dropzone-thumbnail", "One thumbnail: its tile and the file's name"
      part "cult-ui-halo-dropzone-thumbnail-tile", "The 64px tile holding the preview or the glyph"
      part "cult-ui-halo-dropzone-thumbnail-caption", "The file's name under the tile"
      part "cult-ui-halo-dropzone-glyph-template", "A <template> per file kind (data-kind) the controller clones into a tile"
      part "cult-ui-halo-dropzone-thumbnail-image", "An image file's preview, from an object URL released at rest"
      part "cult-ui-halo-dropzone-glyph-well", "The wash a glyph sits on in a tile",
           states: { "data-kind" => { condition: "always", values: Glyphs::KINDS } }
      part "cult-ui-halo-dropzone-uploads", "The list of upload rows, rendered when with_upload gives one"
      part "cult-ui-halo-dropzone-upload", "One upload row",
           states: { "data-done" => "done: true" }
      part "cult-ui-halo-dropzone-upload-tile", "The row's preview or glyph",
           states: { "data-kind" => { condition: "always", values: Glyphs::KINDS } }
      part "cult-ui-halo-dropzone-upload-image", "The row's image, from image_url:"
      part "cult-ui-halo-dropzone-upload-name", "The file's name"
      part "cult-ui-halo-dropzone-upload-size", "The file's size"

      # Runs the block, so its with_upload rows are known, and raises for a
      # negative success_reset_ms:.
      def before_render
        content
        raise ArgumentError, "success_reset_ms: must be 0 or more" if success_reset_ms.negative?
      end

      # The root: its surface and whether it is disabled, for the stylesheet.
      def root_attributes
        attributes = { "data-translucent" => translucent.to_s }
        attributes["data-disabled"] = "" if disabled
        super(attributes)
      end

      # A file's size as the original writes it: bytes, then KB with one
      # decimal under 10, then MB with one decimal.
      #
      # @param bytes [Integer, nil]
      # @return [String]
      def file_size(bytes)
        return "—" if bytes.nil? || bytes.negative?
        return "#{bytes} B" if bytes < 1024

        kilobytes = bytes / 1024.0
        return "#{kilobytes < 10 ? Kernel.format("%.1f", kilobytes) : kilobytes.round} KB" if bytes < 1024 * 1024

        "#{Kernel.format("%.1f", bytes / 1024.0 / 1024)} MB"
      end

      private

      def upload_list = @upload_list ||= []

      # One id for the instance, asked once; the input's id and every
      # glyph's gradient ids are built from it.
      def instance_id = @instance_id ||= poetry_instance_id("cult-ui-halo-dropzone")
      def input_id = "#{instance_id}-input"

      def input_attributes
        attributes = { "type" => "file", "id" => input_id, "tabindex" => "-1", "name" => name, "accept" => accept }.compact
        attributes["multiple"] = true if multiple
        attributes["disabled"] = true if disabled
        element_attributes(:input, attributes)
      end

      def zone_attributes
        attributes = { "for" => input_id, "tabindex" => disabled ? "-1" : "0", "aria-label" => empty_label,
                       "class" => classnames(css(:zone), (css(:zone_disabled) if disabled)) }
        attributes["aria-disabled"] = "true" if disabled
        element_attributes(:zone, attributes)
      end

      def surface_attributes
        element_attributes(:surface, {
          "class" => classnames(css(:surface), (css(:surface_interactive) unless disabled), (css(:surface_translucent) if translucent))
        })
      end

      def success_attributes
        element_attributes(:success, { "class" => classnames(css(:success), (css(:success_plain) unless show_success_thumbnails)) })
      end

      # The rim's layer of three blobs.
      def rim
        blobs = %i[blob_primary blob_secondary blob_tertiary].map { element_tag(:div, "", **element_attributes(_1)) }
        element_tag(:div, element_tag(:div, safe_join(blobs), **element_attributes(:glow)),
                    **element_attributes(:rim, { "aria-hidden" => "true" }))
      end

      def trail
        lights = %i[bloom core].map do |name|
          element_tag(:div, element_tag(:div, "", **element_attributes(:"trail_#{name}_fill")), **element_attributes(:"trail_#{name}"))
        end
        element_tag(:div, element_tag(:div, safe_join(lights), **element_attributes(:trail_band)),
                    **element_attributes(:trail, { "aria-hidden" => "true" }))
      end

      def idle_mark
        idle_icon? ? idle_icon : render(Poetry::Ui::Icon::Component.new(name: :upload, class: css(:idle_glyph)))
      end

      # A file kind's glyph: its brand mark with gradient ids under prefix,
      # or Poetry's file-text or file icon.
      def glyph(kind, prefix)
        return Glyphs.svg(kind, prefix: prefix, css_class: css(:glyph)) if Glyphs.brand?(kind)

        render Poetry::Ui::Icon::Component.new(name: kind == "txt" ? :"file-text" : :file, class: classnames(css(:glyph), css(:glyph_icon)))
      end

      # The templates the controller clones into a thumbnail's tile: one
      # per file kind, and the image preview.
      def glyph_templates
        wells = Glyphs::KINDS.map do |kind|
          well = element_tag(:div, glyph(kind, "#{instance_id}-thumb-#{kind}"), **element_attributes(:glyph_well, { "data-kind" => kind }))
          element_tag(:template, well, **element_attributes(:glyph_template, { "data-kind" => kind }))
        end
        image = element_tag(:img, **element_attributes(:thumbnail_image, { "alt" => "", "decoding" => "async", "width" => 64, "height" => 64 }))
        safe_join(wells + [ element_tag(:template, image, **element_attributes(:glyph_template, { "data-kind" => "image" })) ])
      end

      def upload_kind(upload) = Glyphs.kind_for(upload[:name], upload[:content_type])

      def upload_attributes(upload)
        attributes = upload[:attrs].dup
        attributes["data-done"] = "" if upload[:done]
        element_attributes(:upload, attributes)
      end

      def upload_preview(upload, index)
        if upload[:image_url].present?
          element_tag(:img, **element_attributes(:upload_image, { "src" => upload[:image_url], "alt" => "", "decoding" => "async",
                                                                       "width" => 44, "height" => 44 }))
        else
          glyph(upload_kind(upload), "#{instance_id}-upload-#{index}")
        end
      end

      def upload_progress(upload)
        render Poetry::Ui::Progress::Component.new(
          value: upload[:done] ? 100 : upload[:progress].round, label: upload[:name], show_label: false,
          variant: upload[:done] ? :success : :default, class: css(:upload_progress)
        )
      end

      def upload_remove(upload)
        render(Poetry::Ui::Button::Component.new(variant: :ghost, size: :"icon-xs", label: "Remove #{upload[:name]}",
                                                 class: css(:upload_remove), **stimulus_attributes_for(:upload_remove))) do
          render Poetry::Ui::Icon::Component.new(name: :x, class: css(:upload_remove_icon))
        end
      end
    end
  end
end
