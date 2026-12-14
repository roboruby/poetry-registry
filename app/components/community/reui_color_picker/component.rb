# frozen_string_literal: true

module Community
  module ReuiColorPicker
    # A colour picker: a saturation and brightness area, hue, opacity and
    # channel sliders, HEX, RGB, HSL, HSB and OKLCH fields behind a format
    # menu, preset swatches, a copy button and an eye dropper, inline or in
    # a popover opened from a trigger or a typable field.
    #
    # The block yields the picker and its parts, each rendered where it is
    # written, so the parts can be arranged freely: panel (the default
    # controls, or the block's), trigger and input (each opens the popover,
    # whose options and panel picker.popover sets), area, slider(channel:),
    # fields, channel_input(channel:), swatch_list, swatch, value_text, copy,
    # clear and eye_dropper. With no block the picker is a trigger and its
    # popover.
    #
    # value: is the colour, any CSS colour; format: is how a change is
    # written (hex, rgb, hsl, hsb or oklch). The server renders every part
    # from the value. In the browser a drag on the area or a slider, the
    # arrow keys, a typed field, a swatch, the eye dropper or Clear changes
    # it at once and dispatches community--reui-color-picker:change with
    # { value } on each change, then community--reui-color-picker:commit
    # with { value } once the interaction ends. A value written by a script
    # or a morph repaints with no event. With name: a hidden input carries
    # the value for a form.
    #
    # An element on the page that names the picker
    # (data-reui-color-picker-for: its id) is kept in step: its
    # --reui-color-picker-value and --reui-color-picker-foreground custom
    # properties (written by the controller, never a style attribute), its
    # data-reui-color-picker-in-srgb, and the text of a
    # data-reui-color-picker-text template ("%{value}").
    #
    # The colour surfaces are inline SVG painted through presentation
    # attributes, and the thumbs are placed by an SVG foreignObject's x and
    # y, so nothing is written in a style attribute.
    #
    # Adapted from ReUI's color-picker (MIT, Copyright (c) 2025 Keenthemes
    # Inc), https://github.com/keenthemes/reui. ColorPickerContent is
    # picker.popover (content is the block), ColorPickerSwatches is
    # picker.swatch_list and ColorPickerValue is picker.value_text (value:
    # and swatches: are the picker's options), the helpers parseColor,
    # formatColor, getForegroundColor, isColorInSrgb and getContrastRatio are
    # this class's parse_color, format_color, foreground_color,
    # color_in_srgb? and contrast_ratio, and onValueChange and onValueCommit
    # are the change and commit events.
    #
    # @example An inline picker with opacity and presets
    #   <%= reui_color_picker(value: "#6366f1", alpha: true, swatches: [ "#ef4444", "#22c55e" ], label: "Fill color") do |picker| %>
    #     <%= picker.panel %>
    #   <% end %>
    # @example A trigger and its popover in a form
    #   <%= form_with model: @brand do |form| %>
    #     <%= reui_color_picker(value: @brand.color, name: "brand[color]", id: "brand-color") %>
    #   <% end %>
    # @example A typable field that opens the picker
    #   <%= reui_color_picker(value: "#f8fafc", id: "canvas-background") do |picker| %>
    #     <%= picker.input %>
    #     <%= picker.popover %>
    #   <% end %>
    # @example OKLCH sliders with their fields
    #   <%= reui_color_picker(value: "oklch(62.3% 0.214 259.815)", format: :oklch, label: "Primary color") do |picker| %>
    #     <%= picker.slider(channel: :lightness, color_space: :oklch) %>
    #     <%= poetry_input_group { picker.channel_input(channel: :lightness, color_space: :oklch) } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :reui_color_picker

      IDENTIFIER = :"community--reui-color-picker"
      FORMATS = Color::FORMATS
      SHAPES = %i[square circle].freeze
      # Each format's fields: the space their channels are read in, and the
      # channels (hex is the six digits).
      FIELD_CHANNELS = { hex: [ :rgb, %i[hex] ], rgb: [ :rgb, %i[red green blue] ],
                         hsl: [ :hsl, %i[hue saturation lightness] ], hsb: [ :hsv, %i[hue saturation brightness] ],
                         oklch: [ :oklch, %i[lightness chroma hue] ] }.freeze
      # The original's English labels, each translatable under
      # community.reui_color_picker.<key>.
      LABELS = { placeholder: "Select color", panel_label: "Choose color", open_picker: "Open color picker",
                 area: "Color", hue: "Hue", saturation: "Saturation", brightness: "Brightness",
                 lightness: "Lightness", chroma: "Chroma", red: "Red", green: "Green", blue: "Blue",
                 alpha: "Opacity", hex: "Hex", format: "Color format", eye_dropper: "Pick a color from the screen",
                 copy: "Copy color", copied: "Copied", clear: "Clear", swatches: "Swatches" }.freeze
      # The labels the controller writes after a change.
      CLIENT_LABELS = %i[saturation brightness copy copied format].freeze

      AGENT_RULES = [
        "value: is any CSS colour; format: (hex, rgb, hsl, hsb, oklch) is how a change is written; alpha: true adds " \
        "the opacity slider and field. With no block the picker is a trigger and its popover.",
        "The block yields the picker: picker.panel renders the controls inline; picker.trigger or picker.input opens " \
        "the popover, whose options and panel picker.popover sets; picker.area, picker.slider(channel:), " \
        "picker.fields, picker.channel_input(channel:), picker.swatch_list(colors:), picker.swatch, picker.value_text, " \
        "picker.copy, picker.clear and picker.eye_dropper arrange the parts freely.",
        "Listen for community--reui-color-picker:change (detail { value }) on every change and :commit when an " \
        "interaction ends; give it name: inside a form and a hidden input submits the value.",
        "An element with data-reui-color-picker-for: the picker's id follows it: --reui-color-picker-value and " \
        "--reui-color-picker-foreground on it, and the text of a data-reui-color-picker-text template.",
        "Community::ReuiColorPicker::Component.parse_color, format_color, foreground_color, color_in_srgb? and " \
        "contrast_ratio are the colour helpers for the server."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER do
            register
            value :value, from: :raw_value
            value :format, from: :format_name
            value :alpha
            value :labels, from: :client_labels
            action :pick_format, on: "poetry:menu:change"
            action :opened, on: "poetry:popover:open"
            action :morphed, on: "turbo:morph-element"
          end
        end
      end

      option :value, :string, doc: "The colour: any CSS colour (hex, rgb(), hsl(), hsb(), hwb(), lab(), lch(), oklab(), " \
                                   "oklch(), color() or a name). Blank is empty."
      option :format, :symbol, default: :hex, doc: "How a change is written: hex, rgb, hsl, hsb or oklch."
      option :alpha, :boolean, default: false, doc: "Adds the opacity slider and field, and lets the value carry alpha."
      option :swatches, ActiveModel::Type::Value.new, default: [],
                                                      doc: "Preset colours under the default panel: strings, or " \
                                                           "{ value:, label: } hashes."
      option :name, :string, doc: "The form parameter a hidden input submits the value as."
      option :disabled, :boolean, default: false, doc: "Disables every part; the popover does not open."
      option :read_only, :boolean, default: false, doc: "The controls take focus, but nothing changes the value."
      option :label, :string, doc: "Names the trigger or the input, the popover and an inline panel."
      option :labelledby, :string, doc: "The id of a visible label naming them; the trigger keeps its own text in the name."
      option :describedby, :string, doc: "The id of a description of the trigger or the input."
      option :placeholder, :string, doc: "The trigger's and the input's text while empty (\"Select color\")."

      validate :format_known
      validate :value_readable

      part "reui-color-picker", "The root: the parts the block writes, the status line and the hidden input",
           states: { "data-empty" => "no value", "data-disabled" => "disabled:", "data-read-only" => "read_only:" }
      part "reui-color-picker-panel", "picker.panel: the controls in a column, a named group when inline",
           states: { "data-disabled" => "disabled:" }
      part "reui-color-picker-area", "picker.area: the saturation and brightness square, a slider by keyboard",
           states: { "data-dragging" => "a pointer is dragging it" }
      part "reui-color-picker-area-hue", "The area's colour at full saturation and brightness, an SVG fill"
      part "reui-color-picker-area-shade", "The white and black fades over the area's hue"
      part "reui-color-picker-area-thumb", "The area's thumb, placed by the foreignObject's x and y"
      part "reui-color-picker-slider", "picker.slider: one channel as a gradient track",
           states: { "data-channel" => { condition: "always", values: Color::CHANNELS.map(&:to_s) },
                     "data-space" => { condition: "always", values: Color::SPACES.map(&:to_s) },
                     "data-orientation" => { condition: "always", values: %w[horizontal] },
                     "data-dragging" => "a pointer is dragging it" }
      part "reui-color-picker-slider-track", "The track's SVG, its gradient stops the colours the channel reaches"
      part "reui-color-picker-slider-thumb", "The slider's thumb, placed by the foreignObject's x"
      part "reui-color-picker-fields", "picker.fields: the format menu and the shown format's fields",
           states: { "data-format" => { condition: "always", values: FORMATS.map(&:to_s) } }
      part "reui-color-picker-fields-format", "One format's fields; only the shown format's is not hidden",
           states: { "data-format" => { condition: "always", values: FORMATS.map(&:to_s) } }
      part "reui-color-picker-swatches", "picker.swatch_list: the presets as a listbox",
           states: { "data-empty" => "no swatch is the keyboard's yet",
                     "data-shape" => { condition: "always", values: SHAPES.map(&:to_s) } }
      part "reui-color-picker-swatch-item", "One preset, an option selected while it is the value",
           states: { "data-selected" => "it is the value", "data-active" => "the keyboard is on it" }
      part "reui-color-picker-swatch", "picker.swatch: a colour chip, the value's unless color: is given",
           states: { "data-empty" => "no colour", "data-shape" => { condition: "always", values: SHAPES.map(&:to_s) } }
      part "reui-color-picker-value", "picker.value_text: the value as text, or the placeholder",
           states: { "data-placeholder" => "no value" }
      part "reui-color-picker-input", "picker.input: the typable field and its swatch button"
      part "reui-color-picker-copy", "picker.copy: copies the value in the shown format",
           states: { "data-copied" => "it shows the check" }
      part "reui-color-picker-clear", "picker.clear: empties the value"
      part "reui-color-picker-eye-dropper", "picker.eye_dropper: samples a colour from the screen, hidden without one"
      part "reui-color-picker-status", "The live region that says Copied"
      part "reui-color-picker-field", "The hidden input that carries the value for a form, with name:"

      # One trigger or input that opens the popover, as its helper recorded it.
      Opener = Data.define(:kind, :marker, :options, :html)
      # The popover's options and its panel, as picker.popover recorded them.
      Popup = Data.define(:options, :html)

      # A colour, any CSS colour; nil when it does not read.
      #
      # @param value [String]
      # @return [Color::Value, nil]
      def self.parse_color(value) = Color.parse(value)

      # A colour written in a format: hex, rgb, hsl, hsb or oklch.
      #
      # @param color [String, Color::Value]
      # @param format [Symbol]
      # @return [String, nil]
      def self.format_color(color, format)
        parsed = color.is_a?(Color::Value) ? color : Color.parse(color)
        parsed && Color.write(parsed, format)
      end

      # The text colour that reads better on a background: light (white)
      # or dark (#0a0a0a), never light under 3:1; nil when it does not read.
      #
      # @return [String, nil]
      def self.foreground_color(background, light: "#ffffff", dark: "#0a0a0a") = Color.foreground(background, light:, dark:)

      # Whether a colour fits sRGB; only OKLCH can fall outside it.
      #
      # @return [Boolean, nil]
      def self.color_in_srgb?(color)
        parsed = color.is_a?(Color::Value) ? color : Color.parse(color)
        parsed && Color.in_srgb?(parsed)
      end

      # The WCAG 2 contrast ratio, 1 to 21; nil when either does not read.
      #
      # @return [Float, nil]
      def self.contrast_ratio(foreground, background) = Color.contrast_ratio(foreground, background)

      # The parts the block writes, or a trigger and its popover; each
      # opener's popover, then the status line and the hidden input.
      # @api private
      def call
        body = content? ? content.to_s : trigger
        element_tag(:div, safe_join([ with_popovers(body), status_tag, field_tag ].compact), **root_attributes)
      end

      # The root: its id, which a page names to follow it, and its state.
      def root_attributes
        own = { "id" => stem }
        own["data-empty"] = "" unless current
        own["data-disabled"] = "" if disabled
        own["data-read-only"] = "" if read_only
        super(own)
      end

      # The controls in a column: by default the area, a row of the eye
      # dropper, the hue (and opacity) slider and the copy button, the
      # fields, and swatches: presets. Inline it is a group named by the
      # picker's label.
      #
      # @param attributes [Hash] the div's own attributes; class: merges after its own
      # @return [ActiveSupport::SafeBuffer]
      def panel(**attributes, &block)
        own = {}
        if popup?
          own["data-surface"] = "popup"
        else
          own["role"] = "group"
          labelledby.present? ? own["aria-labelledby"] = labelledby : own["aria-label"] = panel_name
        end
        own["data-disabled"] = "" if disabled
        part_tag(:div, :panel, own, attributes) { block ? helpers.capture(&block) : default_panel }
      end

      # The button that opens the popover: the swatch, the value and a
      # chevron, or the block's content. It takes Poetry's Button options.
      #
      # @param variant [Symbol] the Button's variant (outline)
      # @param size [Symbol] the Button's size
      # @return [ActiveSupport::SafeBuffer] where the popover is drawn
      def trigger(variant: :outline, size: :default, **attributes, &block)
        opener(:trigger, { variant:, size:, **attributes }, block ? helpers.capture(&block) : nil)
      end

      # A typable field with a swatch button that opens the popover. It
      # reads any CSS colour on blur and Enter; Escape puts the value back
      # and Alt+ArrowDown opens the popover.
      #
      # @param describedby [String] the id of the field's description
      # @return [ActiveSupport::SafeBuffer] where the input is drawn
      def input(describedby: nil, **attributes)
        opener(:input, { describedby:, **attributes }, nil)
      end

      # The popover's options and panel, for the trigger or input written
      # in the same block: align: (start), side: (bottom), class: on the
      # panel, and a block for the panel's own parts. Renders nothing where
      # it is written.
      #
      # @return [String] an empty string
      def popover(align: :start, side: :bottom, side_offset: 4, align_offset: 0, **attributes, &block)
        html = nil
        if block
          @surface = :popup
          html = helpers.capture(&block)
          @surface = nil
        end
        @popup = Popup.new(options: { align:, side:, side_offset:, align_offset:, **attributes }, html:)
        ""
      end

      # The saturation and brightness square at the colour's hue, a slider
      # whose value text names both channels and the colour.
      #
      # @return [ActiveSupport::SafeBuffer]
      def area(**attributes)
        hue, saturation, brightness = Color.to_space(display, :hsv)
        own = control_attributes(label_for(:area)).merge(
          "aria-valuemin" => "0", "aria-valuemax" => "100", "aria-valuenow" => Color.js_round(saturation).to_s,
          "aria-valuetext" => "#{label_for(:saturation)} #{Color.js_round(saturation)}%, " \
                              "#{label_for(:brightness)} #{Color.js_round(brightness)}%, #{Color.name(display)}"
        )
        hue_layer = element_tag(:svg, element_tag(:rect, "", width: "100%", height: "100%", fill: "hsl(#{Color.fixed(hue, 3)} 100% 50%)"),
                                **element_attributes(:area_hue, svg_attributes(:area_hue)))
        shade = element_tag(:div, "", **element_attributes(:area_shade, { "class" => css(:area_shade), "aria-hidden" => "true" }))
        thumb = thumb_layer(:area_thumb, :thumb_area, "#{Color.fixed(saturation, 3)}%", "#{Color.fixed(100 - brightness, 3)}%")
        part_tag(:div, :area, own, attributes) { safe_join([ hue_layer, shade, thumb ]) }
      end

      # One channel as a gradient track that shows what the channel reaches
      # from the colour, the stops following the thumb's travel.
      #
      # @param channel [Symbol] hue, saturation, brightness, lightness, chroma, red, green, blue or alpha
      # @param color_space [Symbol] the space the channel belongs to (hsv for hue, saturation and
      #   brightness, hsl for lightness, oklch for chroma, rgb for red, green and blue)
      # @return [ActiveSupport::SafeBuffer]
      def slider(channel:, color_space: nil, **attributes)
        channel = channel.to_sym
        raise ArgumentError, "reui_color_picker: slider channel: takes #{Color::CHANNELS.join(", ")}" unless Color::CHANNELS.include?(channel)

        space = Color.resolve_space(channel, color_space)
        max, = Color.channel_range(space, channel)
        value = Color.read_channel(display, space, channel)
        scale = channel == :alpha ? 100 : 1
        own = control_attributes(label_for(channel)).merge(
          "aria-orientation" => "horizontal", "aria-valuemin" => "0", "aria-valuemax" => Color.fixed(max * scale, 3),
          "aria-valuenow" => Color.fixed(value * scale, 3), "aria-valuetext" => Color.channel_value_text(display, space, channel),
          "data-channel" => channel.to_s, "data-space" => space.to_s, "data-orientation" => "horizontal"
        )
        own["data-reui-color-picker-checker"] = "" if channel == :alpha
        thumb = thumb_layer(:slider_thumb, :thumb_track, "#{Color.fixed(value.clamp(0, max) / max * 100, 3)}%", "50%")
        part_tag(:div, :slider, own, attributes) { safe_join([ track(space, channel), thumb ]) }
      end

      # The format menu and the value's channels as joined fields: one hex
      # field, or three channels, and opacity with alpha:. Every format's
      # fields are rendered and the shown one is not hidden.
      #
      # @param format [Symbol] the format shown first (the picker's)
      # @param formats [Array<Symbol>] the menu's formats; one hides the menu
      # @return [ActiveSupport::SafeBuffer]
      def fields(format: nil, formats: FORMATS, **attributes)
        formats = formats.map(&:to_sym) & FORMATS
        shown = (format || format_name).to_sym
        shown = formats.first unless formats.include?(shown)
        menu = formats.length > 1
        sets = formats.map { |each| format_set(each, shown, menu) }
        sets << separator << channel_input(channel: :alpha, class: css(:alpha_input)) if alpha
        body = element_tag(:div, safe_join(sets), class: css(:fields_body))
        addon = (helpers.poetry_input_group_addon(align: :"inline-start", class: css(:format_addon)) { format_menu(shown, formats) } if menu)
        group = { "data-slot" => "reui-color-picker-fields", "data-format" => shown.to_s, dir: "ltr",
                  class: classnames(css(:fields), attributes.delete(:class)) }
        group["data-disabled"] = "" if disabled
        render(Poetry::Ui::InputGroup::Component.new(**group, **attributes)) { safe_join([ addon, body ].compact) }
      end

      # One channel as a borderless field for an input group, read on blur
      # and Enter; ArrowUp and ArrowDown step it, Shift by ten. A number
      # field is a spin button.
      #
      # @param channel [Symbol] a channel, or :hex for the six digits
      # @param color_space [Symbol] as on slider
      # @return [ActiveSupport::SafeBuffer]
      def channel_input(channel:, color_space: nil, **attributes)
        channel = channel.to_sym
        space = channel == :hex ? :rgb : Color.resolve_space(channel, color_space)
        text = Color.channel_text(display, space, channel)
        options = { value: text, inputmode: channel == :hex ? "text" : "decimal", maxlength: channel == :hex ? 9 : 8,
                    disabled:, readonly: (true if read_only), autocomplete: "off", autocorrect: "off", autocapitalize: "off",
                    spellcheck: "false", "aria-label": label_for(channel), "data-reui-color-picker-channel": channel.to_s,
                    "data-reui-color-picker-space": space.to_s,
                    class: classnames(css(:channel), css(channel_width(channel, space)), attributes.delete(:class)) }
        options.merge!(spin_attributes(channel, space, text)) unless channel == :hex
        helpers.poetry_input_group_input(**options, **attributes)
      end

      # Preset colours as a listbox (the original's ColorPickerSwatches):
      # one tab stop, the arrows move through them, Enter or Space picks. A
      # swatch is selected while it is the value, its check in black or
      # white, whichever reads.
      #
      # @param colors [Array<String, Hash>] strings or { value:, label: } (the picker's swatches:)
      # @param shape [Symbol] :square or :circle
      # @param labelledby [String] the id of a label naming the list
      # @return [ActiveSupport::SafeBuffer]
      def swatch_list(colors: nil, shape: :square, labelledby: nil, **attributes)
        shape = shape.to_sym
        own = { "role" => "listbox", "tabindex" => disabled ? "-1" : "0", "data-empty" => "", "data-shape" => shape.to_s }
        labelledby.present? ? own["aria-labelledby"] = labelledby : own["aria-label"] = label_for(:swatches)
        own["aria-disabled"] = "true" if disabled
        own["aria-readonly"] = "true" if read_only
        items = presets(colors || swatches_option).map { |preset| swatch_item(preset, shape) }
        part_tag(:div, :swatches, own, attributes) { safe_join(items) }
      end

      # A colour chip: the value, or color: when given, on a checkerboard
      # when translucent and with a slash when empty. Hidden from assistive
      # technology unless given an aria-label.
      #
      # @param color [String, nil] a fixed colour; nil follows the picker
      # @param shape [Symbol] :square or :circle
      # @return [ActiveSupport::SafeBuffer]
      def swatch(color: nil, shape: :square, **attributes)
        shown = color.nil? ? current : Color.parse(color.to_s)
        labelled = attributes.key?(:"aria-label") || attributes.key?("aria-label")
        own = { "data-shape" => shape.to_s, "data-reui-color-picker-checker" => "",
                "class" => css(shape.to_sym == :circle ? :swatch_circle : :swatch_square) }
        labelled ? own["role"] = "img" : own["aria-hidden"] = "true"
        own["data-empty"] = "" unless shown
        own["data-reui-color-picker-fixed"] = "" unless color.nil?
        part_tag(:span, :swatch, own, attributes) { paint(shown) }
      end

      # The value as text, in the format with hex in capitals, or the
      # placeholder (the original's ColorPickerValue).
      #
      # @return [ActiveSupport::SafeBuffer]
      def value_text(placeholder: nil, **attributes)
        shown_placeholder = placeholder || placeholder_text
        own = { "data-reui-color-picker-placeholder" => shown_placeholder }
        own["data-placeholder"] = "" unless current
        part_tag(:span, :value, own, attributes) { text || shown_placeholder }
      end

      # Copies the value, in format: or the format on screen, and shows a
      # check for a moment. Cmd+C or Ctrl+C on any control copies too.
      #
      # @param format [Symbol] the format copied
      # @return [ActiveSupport::SafeBuffer]
      def copy(format: nil, variant: :ghost, size: :"icon-sm", **attributes)
        options = { variant:, size:, label: label_for(:copy), disabled: disabled || current.nil?,
                    "aria-keyshortcuts": "Control+C Meta+C", "data-slot": "reui-color-picker-copy",
                    "data-format": format&.to_s, class: classnames(css(:action), attributes.delete(:class)) }
        render(Poetry::Ui::Button::Component.new(**options, **attributes)) do
          safe_join([ icon(:copy, :copy_icon), icon(:check, :copied_icon) ])
        end
      end

      # Empties the value, for an optional colour.
      #
      # @return [ActiveSupport::SafeBuffer]
      def clear(variant: :ghost, size: :sm, **attributes, &block)
        options = { variant:, size:, disabled: !editable?, "data-slot": "reui-color-picker-clear" }
        render(Poetry::Ui::Button::Component.new(**options, **attributes)) { block ? helpers.capture(&block) : label_for(:clear) }
      end

      # Samples a colour from anywhere on screen, keeping the opacity.
      # Hidden where the browser has no EyeDropper.
      #
      # @return [ActiveSupport::SafeBuffer]
      def eye_dropper(variant: :ghost, size: :"icon-sm", **attributes)
        options = { variant:, size:, label: label_for(:eye_dropper), disabled: !editable?, hidden: true,
                    "data-slot": "reui-color-picker-eye-dropper", class: classnames(css(:action), attributes.delete(:class)) }
        render(Poetry::Ui::Button::Component.new(**options, **attributes)) { icon(:pipette, :action_icon) }
      end

      # The value the controller starts from: as given, or empty.
      # @api private
      def raw_value = attribute("value").to_s.strip

      # The format: option, read here and never through `format`, which
      # answers Rails.
      # @api private
      def format_name = (attribute("format") || :hex).to_s

      define_method(:format) { nil }

      # The labels the controller writes after a change.
      # @api private
      def client_labels = CLIENT_LABELS.to_h { |key| [ key, label_for(key) ] }

      private

      # The parsed value, opaque unless alpha:; nil while empty.
      def current
        return @current if defined?(@current)

        parsed = Color.parse(raw_value)
        @current = parsed && !alpha ? parsed.with(alpha: 1.0) : parsed
      end

      def display = current || Color::EMPTY

      # The value as shown: hex in capitals; nil while empty.
      def text
        return unless current

        written = Color.write(current, format_name)
        format_name == "hex" ? written.upcase : written
      end

      def editable? = !disabled && !read_only

      def popup? = @surface == :popup

      def stem = @stem ||= poetry_instance_id("reui-color-picker")

      def label_for(key) = t("community.reui_color_picker.#{key}", default: LABELS.fetch(key))

      def panel_name = label.presence || label_for(:panel_label)

      def placeholder_text = placeholder.presence || label_for(:placeholder)

      def swatches_option = Array(swatches)

      def next_number = @number = (@number || 0) + 1

      # A trigger or input: recorded, and drawn as a marker the root
      # replaces with its popover once the block has run, so the popover
      # can take the options and panel of a picker.popover written after it.
      def opener(kind, options, html)
        raise ArgumentError, "reui_color_picker: one picker.trigger or picker.input per picker" if @opener

        @opener = Opener.new(kind:, marker: "<!--reui-color-picker-popover-#{stem}-->", options:, html:)
        @opener.marker.html_safe # rubocop:disable Rails/OutputSafety -- a fixed comment the root replaces
      end

      # The block's markup with the opener's marker replaced by the opener
      # and its popover.
      def with_popovers(body)
        return body unless @opener

        drawn = @opener.kind == :trigger ? popover_with_trigger : input_with_popover
        body.to_str.sub(@opener.marker) { drawn }.html_safe # rubocop:disable Rails/OutputSafety -- rendered markup
      end

      def popup_options = @popup&.options || {}

      # Poetry's Popover around the trigger button and the panel.
      def popover_with_trigger
        options = @opener.options.dup
        children = @opener.html
        button = { variant: options.delete(:variant), size: options.delete(:size), disabled:, label: label.presence,
                   "aria-labelledby": (labelledby.present? ? "#{labelledby} #{stem}-popover-trigger" : nil),
                   "aria-describedby": describedby.presence, "data-reui-color-picker-trigger": "",
                   "data-reui-color-picker-popover-trigger": "", "data-placeholder": (current ? nil : ""),
                   class: classnames(css(:trigger), css(children ? :trigger_custom : :trigger_default), options.delete(:class)) }
        drawn_popover(children ? :trigger_popover_custom : :trigger_popover) do |popover|
          popover.with_trigger(**button.merge(options)) { children || default_trigger_children }
        end
      end

      # Poetry's InputGroup: an addon holding the popover, whose trigger is
      # the swatch button, and the typable field.
      def input_with_popover
        options = @opener.options.dup
        described = options.delete(:describedby) || describedby
        addon = helpers.poetry_input_group_addon(align: :"inline-start", class: css(:input_addon)) do
          drawn_popover(:input_popover) do |popover|
            popover.with_trigger(compose: true) do |wiring|
              helpers.poetry_input_group_button(size: :"icon-xs", label: label_for(:open_picker), disabled:,
                                                "data-reui-color-picker-popover-trigger": "", **wiring) { swatch }
            end
          end
        end
        field = helpers.poetry_input_group_input(
          id: "#{stem}-input", value: text.to_s, placeholder: placeholder_text, disabled:, readonly: (true if read_only),
          autocomplete: "off", autocorrect: "off", autocapitalize: "off", spellcheck: "false",
          "aria-keyshortcuts": "Alt+ArrowDown", "aria-label": label.presence, "aria-labelledby": labelledby.presence,
          "aria-describedby": described.presence, "data-reui-color-picker-text-input": "",
          class: classnames(css(:input_text), options.delete(:class))
        )
        group = { "data-slot" => "reui-color-picker-input" }
        group["data-disabled"] = "" if disabled
        render(Poetry::Ui::InputGroup::Component.new(**group, **options)) { safe_join([ addon, field ]) }
      end

      # The popover: its panel the picker.popover block's, or the default.
      def drawn_popover(wrapper, &with_trigger)
        options = popup_options.dup
        content_class = classnames(css(:content), css(alpha ? :content_alpha : :content_narrow), options.delete(:class))
        popover = Poetry::Ui::Popover::Component.new(
          id: "#{stem}-popover", align: options.delete(:align) || :start, side: options.delete(:side) || :bottom,
          side_offset: options.delete(:side_offset) || 4, align_offset: options.delete(:align_offset) || 0,
          label: panel_name, content_class:, class: css(wrapper)
        )
        render(popover) do |built|
          with_trigger.call(built)
          @popup&.html || popup_panel
        end
      end

      def popup_panel
        @surface = :popup
        panel
      ensure
        @surface = nil
      end

      def default_trigger_children
        safe_join([ swatch("data-icon": "inline-start"), value_text(class: css(:trigger_value)),
                    element_tag(:span, icon(:"chevron-down"), class: css(:trigger_chevron), "data-icon": "inline-end",
                                                              "aria-hidden": "true") ])
      end

      def default_panel
        sliders = [ slider(channel: :hue), (slider(channel: :alpha) if alpha) ].compact
        row = element_tag(:div, safe_join([ eye_dropper, element_tag(:div, safe_join(sliders), class: css(:panel_sliders)), copy ]),
                          class: css(:panel_row))
        list = swatches_option.any? ? swatch_list : nil
        safe_join([ area, row, fields, list ].compact)
      end

      # A control's role, name, tab stop and state.
      def control_attributes(name)
        own = { "role" => "slider", "tabindex" => disabled ? "-1" : "0", "aria-label" => name, "dir" => "ltr" }
        own["aria-disabled"] = "true" if disabled
        own["aria-readonly"] = "true" if read_only
        own
      end

      # The track: a gradient through the stops, laid along the thumb's
      # travel and padded at each end, clipped to the track's corners.
      def track(space, channel)
        id = "#{stem}-track-#{next_number}"
        colors = Color.track_stops(display, space, channel)
        stops = colors.each_with_index.map do |color, index|
          stop = { offset: Color.fixed(index.to_f / (colors.length - 1), 4), "stop-color": color }
          stop[:"stop-opacity"] = "0" if channel == :alpha && index.zero?
          element_tag(:stop, "", **stop)
        end
        gradient = element_tag(:linearGradient, safe_join(stops), id:, gradientUnits: "userSpaceOnUse",
                                                                  x1: "0", y1: "0", x2: "100%", y2: "0")
        rect = element_tag(:rect, "", x: "-100%", y: "0", width: "300%", height: "100%", fill: "url(##{id})")
        svg = element_tag(:svg, safe_join([ element_tag(:defs, gradient), rect ]),
                          **element_attributes(:slider_track, svg_attributes(:slider_track)))
        element_tag(:div, svg, class: css(:slider_paint), "aria-hidden": "true")
      end

      # A thumb: the original's ring, placed by an SVG foreignObject.
      def thumb_layer(part, layer, x_position, y_position)
        ring = element_tag(:div, "", class: css(:thumb))
        placed = element_tag(:foreignObject, ring, **element_attributes(part, { "x" => x_position, "y" => y_position,
                                                                                "width" => "1", "height" => "1",
                                                                                "overflow" => "visible" }))
        element_tag(:svg, placed, class: css(layer), "aria-hidden": "true", focusable: "false")
      end

      def svg_attributes(part) = { "class" => css(part), "aria-hidden" => "true", "focusable" => "false" }

      # A colour's paint: a rect filled with it, none while empty.
      def paint(color)
        element_tag(:svg, element_tag(:rect, "", width: "100%", height: "100%", fill: color ? Color.to_css(color) : "none"),
                    class: css(:paint), "aria-hidden": "true", focusable: "false")
      end

      def icon(name, part = nil) = render(Poetry::Ui::Icon::Component.new(name:, class: part && css(part)))

      def separator = render(Poetry::Ui::Separator::Component.new(orientation: :vertical))

      # The format menu: Poetry's DropdownMenu, its trigger an input-group
      # button with the format's name, its items each format with the
      # colour written in it.
      def format_menu(shown, formats)
        menu = Poetry::Ui::DropdownMenu::Component.new(id: "#{stem}-format-#{next_number}", align: :start,
                                                       content_class: css(:format_content))
        render(menu) do |built|
          built.with_trigger(compose: true) do |wiring|
            helpers.poetry_input_group_button(size: :xs, disabled:, "aria-label": "#{label_for(:format)}, #{Color::FORMAT_LABELS[shown]}",
                                              class: css(:format_trigger), "data-reui-color-picker-format-trigger": "", **wiring) do
              safe_join([ element_tag(:span, Color::FORMAT_LABELS[shown], "data-reui-color-picker-format-label": ""), icon(:"chevron-down") ])
            end
          end
          built.with_radio_group(value: shown.to_s) do |group|
            formats.each do |each|
              group.with_radio_item(value: each.to_s) do
                safe_join([ element_tag(:span, Color::FORMAT_LABELS[each], class: css(:format_name)),
                            element_tag(:span, Color.write(display, each).sub(/\A\w+\(/, "").delete_suffix(")"),
                                        class: css(:format_text), "data-reui-color-picker-format-text": each.to_s) ])
              end
            end
          end
        end
      end

      # One format's fields, a separator before each but a menuless first.
      def format_set(each, shown, menu)
        space, channels = FIELD_CHANNELS.fetch(each)
        cells = channels.each_with_index.flat_map do |channel, index|
          [ (separator if menu || index.positive?), channel_input(channel:, color_space: space) ].compact
        end
        own = { "class" => css(:fields_set), "data-format" => each.to_s }
        own["hidden"] = true unless each == shown
        element_tag(:div, safe_join(cells), **element_attributes(:fields_format, own))
      end

      # Each field starts at its widest value plus padding, in ch.
      def channel_width(channel, space)
        return :channel_hex if channel == :hex
        return :channel_alpha if channel == :alpha
        return :channel_short unless space == :oklch

        channel == :lightness ? :channel_lightness : :channel_wide
      end

      def spin_attributes(channel, space, text)
        max, = Color.channel_range(space, channel)
        now = channel == :alpha ? Color.js_round(display.alpha * 100).to_s : text
        { role: "spinbutton", "aria-valuemin": "0", "aria-valuemax": Color.fixed(channel == :alpha ? 100 : max, 3),
          "aria-valuenow": now, "aria-valuetext": text }
      end

      # The presets as { value:, label: } hashes.
      def presets(colors)
        Array(colors).map do |preset|
          preset.is_a?(Hash) ? preset.to_h.transform_keys(&:to_sym) : { value: preset.to_s }
        end
      end

      # One preset: an option painted with its colour, selected while it is
      # the value.
      def swatch_item(preset, shape)
        color = Color.parse(preset[:value].to_s)
        color = color.with(alpha: 1.0) if color && !alpha
        hex = color && Color.write(color, :hex)
        selected = !hex.nil? && current && hex == Color.write(current, :hex)
        own = { "id" => "#{stem}-swatch-#{next_number}", "role" => "option", "aria-selected" => selected.to_s,
                "aria-label" => preset[:label].presence || (color ? Color.name(color) : preset[:value].to_s),
                "data-value" => preset[:value].to_s, "data-hex" => hex,
                "class" => classnames(css(:swatch_item), css(shape == :circle ? :swatch_item_circle : :swatch_item_square)) }
        own["aria-disabled"] = "true" unless color
        own["data-selected"] = "" if selected
        check = Color.foreground(color || Color::EMPTY, light: "#fff", dark: "#000")
        mark = render(Poetry::Ui::Icon::Component.new(name: :check, class: css(:check), color: check))
        element_tag(:div, safe_join([ paint(color), mark ]), **element_attributes(:swatch_item, own))
      end

      def status_tag = element_tag(:span, "", **element_attributes(:status, { "role" => "status", "class" => css(:status) }))

      def field_tag
        return if name.blank?

        value = current ? Color.write(current, format_name) : ""
        element_tag(:input, **element_attributes(:field, { "type" => "hidden", "name" => name, "value" => value }))
      end

      # The block's markup in the part's element, the caller's classes
      # merged after its own.
      def part_tag(name, part, own, attributes, &block)
        element_tag(name, block ? block.call : "", **part_attributes(part, own, attributes))
      end

      def part_attributes(part, own, attributes)
        attributes = attributes.transform_keys(&:to_s)
        given = attributes.delete("class")
        mine = own.transform_keys(&:to_s)
        element_attributes(part, { "class" => classnames(css(part), mine.delete("class"), given) }.merge(mine).merge(attributes))
      end

      def format_known
        errors.add(:format, "takes #{FORMATS.join(", ")}") unless FORMATS.include?(format_name.to_sym)
      end

      def value_readable
        errors.add(:value, "is not a colour this reads: #{raw_value.inspect}") if raw_value.present? && Color.parse(raw_value).nil?
      end
    end
  end
end
