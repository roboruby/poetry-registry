# frozen_string_literal: true

module Community
  module ReuiFileType
    # A file type icon: a page with a folded corner in the type's own colour,
    # carrying its extension on a label band (PDF, DOCX, MP4) or, for a
    # family or a type with no label, a small glyph. variant: draws it as an
    # :outline (the default), :solid, :light or :mono page, and size: runs
    # from :mini (18px, for a table row) to :xl (56px). type: takes an
    # extension ("pdf", ".docx"), a family ("image", "folder") or "empty";
    # any other string is a neutral page labelled with itself.
    #
    # To find the type of a file name, path, URL or MIME type on the server,
    # call Community::ReuiFileType::Component.get_file_type("Q3 report.xlsx")
    # (it returns "xlsx"), and get_file_type_category(type) for the family
    # ("spreadsheet"), to group or filter a file list. FILE_TYPE_CATEGORIES
    # and FILE_TYPE_EXTENSION_NAMES list what is known.
    #
    # The icon is one picture named by the type ("PDF file", "Folder"). Where
    # the name is written beside it, pass decorative: true and it is hidden
    # from a screen reader instead.
    #
    # Adapted from ReUI's file type (MIT, Copyright (c) 2025 Keenthemes Inc),
    # https://github.com/keenthemes/reui. The original's className colour
    # override is color:, its labelClassName is label_class:, its icon prop
    # is the content block, and its getFileType and getFileTypeCategory are
    # the class methods above.
    #
    # @example An extension on a list row
    #   <%= reui_file_type(type: "pdf", size: :mini, decorative: true) %> Q3 report.pdf
    # @example The type of an uploaded file's name
    #   <%= reui_file_type(type: Community::ReuiFileType::Component.get_file_type(@file.name), variant: :solid) %>
    # @example A version tag on the label, and a lock for a protected file
    #   <%= reui_file_type(type: "docx", label: "V3") %>
    #   <%= reui_file_type(type: "pdf") { poetry_icon(name: :lock) } %>
    class Component < Poetry::Core::Component
      helper :reui_file_type

      VARIANTS = %i[outline solid light mono].freeze
      SIZES = %i[mini xs sm default lg xl].freeze
      FILE_TYPE_CATEGORIES = Types::FAMILIES.freeze
      FILE_TYPE_EXTENSION_NAMES = Types::EXTENSION_NAMES
      # The label's longest counted length: a longer one fits as 16.
      MAX_CHARS = 16

      # The page, the folded corner and the corner's flap, in the 24-unit grid.
      PAGE = "M6 22a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h7.586a2 2 0 0 1 1.414.586l4.414 4.414A2 2 0 0 1 20 8.414V20a2 2 0 0 1-2 2Z"
      FOLD = "M14 2v5a1 1 0 0 0 1 1h5"
      FLAP = "M13.586 2a2 2 0 0 1 1.414.586l4.414 4.414A2 2 0 0 1 20 8.414V8h-5a1 1 0 0 1-1-1V2Z"

      # Every glyph is drawn inside one box, x 7 to 17 and y 10 to 20, so it
      # sits under the fold at the same optical weight. Parallel strokes are
      # at least 3 units apart: the stroke stays 1px at every size.
      GLYPHS = {
        document: [ [ :path, { d: "M8 12h8M8 15h5.5M8 18h7" } ] ],
        spreadsheet: [ [ :rect, { x: "7.5", y: "11", width: "9", height: "8", rx: "1" } ],
                       [ :path, { d: "M7.5 14.5h9M11 11v8" } ] ],
        presentation: [ [ :rect, { x: "7", y: "11", width: "10", height: "5.5", rx: "1" } ],
                        [ :path, { d: "m9.5 19.5 2.5-3 2.5 3" } ] ],
        image: [ [ :path, { d: "m7 19.5 3.5-5.5 2.75 3.75 1.25-1.75 2.5 3.5Z" } ],
                 [ :circle, { cx: "14.25", cy: "12", r: "1.25" } ] ],
        video: [ [ :path, { d: "M9.5 11v8l7-4Z" } ] ],
        audio: [ [ :path, { d: "M12.5 18v-7l3 1.5" } ],
                 [ :circle, { cx: "10.75", cy: "18", r: "1.75" } ] ],
        code: [ [ :path, { d: "m10 12-3 3 3 3m4-6 3 3-3 3" } ] ],
        archive: [ [ :rect, { x: "7", y: "11", width: "10", height: "3", rx: "0.75" } ],
                   [ :path, { d: "M8 14v4.5a1 1 0 0 0 1 1h6a1 1 0 0 0 1-1V14M11 16.5h2" } ] ],
        design: [ [ :circle, { cx: "10.5", cy: "13", r: "2.5" } ],
                  [ :rect, { x: "12", y: "14.5", width: "5", height: "5", rx: "1" } ] ],
        executable: [ [ :rect, { x: "7.5", y: "10.75", width: "3.5", height: "3.5", rx: "0.75" } ],
                      [ :rect, { x: "13", y: "10.75", width: "3.5", height: "3.5", rx: "0.75" } ],
                      [ :rect, { x: "7.5", y: "16.25", width: "3.5", height: "3.5", rx: "0.75" } ],
                      [ :rect, { x: "13", y: "16.25", width: "3.5", height: "3.5", rx: "0.75" } ] ],
        font: [ [ :path, { d: "M8.5 12.5V11h7v1.5M12 11v8m-1.5 0h3" } ] ],
        folder: [ [ :path, { d: "M7 12a1 1 0 0 1 1-1h2.25a1 1 0 0 1 .8.4l.9 1.1H16a1 1 0 0 1 1 1V18a1 1 0 0 1-1 1H8a1 1 0 0 1-1-1Z" } ] ]
      }.freeze

      AGENT_RULES = [
        "type: is an extension (\"pdf\"), a family (\"image\", \"folder\") or \"empty\"; resolve a file name, path, URL or " \
        "MIME type first with Community::ReuiFileType::Component.get_file_type(value).",
        "Beside the file's name write the icon with decorative: true (the name is already read); alone it is " \
        "one picture named \"PDF file\".",
        "A type's colour is the original's brand or family colour; color: takes another tone (:red, :blue, :neutral...) " \
        "and variant: :mono draws every type in the theme's grey."
      ].freeze

      class << self
        # The type of a file name, path, URL, bare extension or MIME type
        # (see Types.get_file_type).
        #
        # @param value [String] "Q3 report.pdf", "photos/a.HEIC", "video/quicktime", "assets/", ".env.local"
        # @return [String] "pdf", "heic", "mov", "folder", "env"
        def get_file_type(value) = Types.get_file_type(value)

        # The family of a type: "document", "image", "folder", "file" for an
        # unknown extension.
        #
        # @param type [String, nil] a type, as get_file_type returns
        # @return [Symbol] the family
        def get_file_type_category(type = nil) = Types.get_file_type_category(type)
      end

      style :variant, default: :outline, variants: VARIANTS,
                      doc: "outline (a bare page), solid (a filled page), light (a tinted page) or mono (the theme's grey)."
      style :size, default: :default, variants: SIZES,
                   doc: "mini 18px, xs 24, sm 32, default 40, lg 48 or xl 56."
      option :type, :string, doc: "An extension (\"pdf\"), a family (\"image\") or \"empty\"; anything else is a neutral page."
      style :color, default: -> { variant.to_sym == :mono ? :mono : Types.resolve(type).tone }, variants: Types::TONES.keys,
                    doc: "The page's colour tone; the type's own by default, :mono under variant: :mono."
      option :label, ActiveModel::Type::Value.new,
             doc: "Replaces the extension label (a version tag); false or an empty string hides it."
      option :glyph, :boolean, default: false, doc: "Shows the family glyph instead of the label."
      option :decorative, :boolean, default: false, doc: "Hides the icon from a screen reader, for one written beside its name."
      option :name, :string, doc: "The accessible name, replacing \"PDF file\"."
      option :label_class, :string, doc: "Classes for the label band, merged last."

      part "reui-file-type", "The icon: a span that is one picture named by its type",
           states: { "data-type" => "the resolved type", "data-category" => "its family",
                     "data-variant" => { condition: "always", values: VARIANTS.map(&:to_s) },
                     "data-size" => { condition: "always", values: SIZES.map(&:to_s) } }
      part "reui-file-type-icon", "The svg drawing the page, its fold and the glyph"
      part "reui-file-type-glyph", "The family glyph on the page"
      part "reui-file-type-custom-icon", "The block's icon, drawn on the page in place of the glyph and label"
      part "reui-file-type-label", "The extension band (in solid, the text sits on the page)"

      # The root: a picture named by its type, or hidden when decorative.
      def root_attributes
        own = { "data-type" => resolved.type, "data-category" => resolved.category.to_s,
                "data-variant" => variant.to_s, "data-size" => size.to_s }
        if decorative
          own["aria-hidden"] = "true"
        else
          own.merge!("role" => "img", "aria-label" => accessible_name)
        end
        super(own)
      end

      private

      # The svg's attributes.
      def icon_attributes
        element_attributes(:icon, { "viewBox" => "0 0 24 24", "fill" => "none", "stroke" => "currentColor",
                                    "stroke-linecap" => "round", "stroke-linejoin" => "round",
                                    "aria-hidden" => "true", "focusable" => "false" })
      end

      # A shape of the page: the path d: with its class for this variant.
      def page_attributes(shape, element)
        { "d" => shape, "class" => css(element), "vector-effect" => "non-scaling-stroke" }
      end

      def page_shape = page_attributes(PAGE, :"page_#{variant}")

      def fold_shape = page_attributes(FOLD, :"fold_#{variant}")

      def flap_shape = { "d" => FLAP, "class" => css(:flap) }

      def solid? = variant.to_sym == :solid

      # The glyph's group and its shapes, or nil when the label, a custom
      # icon or a family with no glyph (file, empty) takes the page.
      def glyph_shapes
        return if show_label? || custom_icon?

        GLYPHS[resolved.category]
      end

      def glyph_attributes
        element_attributes(:glyph, { "stroke" => "currentColor",
                                     "class" => classnames(css(:glyph), css(:"glyph_#{variant}")) })
      end

      def shape_attributes(attrs) = attrs.merge("vector-effect" => "non-scaling-stroke").transform_keys(&:to_s)

      def custom_icon? = content?

      def custom_icon_attributes
        element_attributes(:custom_icon, { "class" => classnames(css(:custom_icon), css(:"glyph_#{variant}")),
                                           "aria-hidden" => "true" })
      end

      def show_label? = label_text.present? && !glyph && !custom_icon?

      def label_attributes
        element_attributes(:label, { "class" => classnames(css(:label), css(:"chars_#{chars}"), css(:"label_#{variant}"),
                                                           label_class) })
      end

      def label_text_attributes = { "class" => classnames(css(:label_text), css(:"label_text_#{variant}")) }

      # The band's text: the type's label, or label: in its place.
      def label_text
        text = label.nil? ? resolved.label : label
        text == false ? nil : text.to_s
      end

      def resolved = @resolved ||= Types.resolve(type)

      # The label's length for the text fit, from the counted classes.
      def chars = label_text.to_s.length.clamp(1, MAX_CHARS)

      # "PDF file", "Folder", or "V3, DOCX file" for a custom label.
      def accessible_name
        return name if name.present?

        spelled = resolved.label ? resolved.type.upcase : nil
        type_name = if spelled
                      t("community.reui_file_type.file", type: spelled, default: "%{type} file")
        else
                      t("community.reui_file_type.category.#{resolved.category}", default: Types::CATEGORY_NAMES[resolved.category])
        end
        custom = label.is_a?(String) ? label.upcase : ""
        custom.present? && custom != resolved.label && custom != spelled ? "#{label}, #{type_name}" : type_name
      end
    end
  end
end
