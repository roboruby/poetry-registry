# frozen_string_literal: true

require "digest"

module Community
  module AstryxComponentSlider
    # A numeric value, or a range between two thumbs, picked along a track,
    # inside the field item's label, description, marks and status.
    #
    # The track and thumbs are Poetry's slider in the original's look: a 4px
    # round track, its filled span and a 20px round thumb in the primary
    # colour, the thumbs kept inside the track's ends. value_display: is
    # :tooltip (the value in a bubble above the thumb while it is hovered,
    # focused by keyboard or dragged), :text (the value as text at the row's
    # end) or :none. value_format: "%{value}°F" words the value there and is
    # each thumb's aria-valuetext. marks: [{ value:, label: }] draws a tick
    # across the track at each value, in the fill's colour where the fill
    # reaches it, with its label under it; a press on a label sets the nearest
    # thumb to it. values: [low, high] draws two thumbs, named "Minimum value"
    # and "Maximum value", in a group named by the label.
    #
    # Adapted from Astryx's Slider (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx,
    # packages/core/src/Slider/Slider.tsx at v0.7.22. The touch tracking (a
    # drag past a threshold that follows the finger's travel, a coast on
    # release, a tap that sets the value on lift) is not ported: a press
    # anywhere moves the nearest thumb there, as Poetry's slider does.
    #
    # @example A volume slider posting volume
    #   <%= astryx_component_slider(id: "volume", name: "volume", label: "Volume", value: 50) %>
    # @example A price range with ticks and the value as text
    #   <%= astryx_component_slider(id: "price", name: "price", label: "Price range", values: [20, 80], value_display: :text,
    #                               value_format: "$%{value}", marks: [{ value: 0, label: "$0" }, { value: 100, label: "$100" }]) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_slider

      ORIENTATIONS = %i[horizontal vertical].freeze
      VALUE_DISPLAYS = %i[tooltip text none].freeze
      STATUSES = %i[error warning success].freeze
      # The token a format string holds where the number goes.
      VALUE_TOKEN = "%{value}" # rubocop:disable Style/FormatStringToken
      # Above this many steps the text's room is worked out from the ends.
      MEASURED_STEPS = 200
      # The original's English, the default of each lookup.
      ENGLISH = { minimum_thumb: "Minimum value", maximum_thumb: "Maximum value", required: "Required",
                  range_value: "%{start} – %{end}" }.freeze # rubocop:disable Style/FormatStringToken
      # The tooltip's own focus and blur actions move to focusin and
      # focusout, so focus on a thumb inside the control opens it.
      FOCUS_ACTIONS = { "focus->" => "focusin->", "blur->" => "focusout->" }.freeze

      AGENT_RULES = [
        "Pass value: for one thumb or values: [low, high] for a range; name: posts name or name[] per thumb.",
        "value_format: is a format string holding %{value} (\"%{value}°F\"); it words the shown value and aria-valuetext.",
        "Explain a disabled slider with disabled_message:, never by wrapping it in a tooltip.",
        "Listen for poetry:slider:change (every move) and poetry:slider:commit (once per gesture) on the slider."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--astryx-component-slider" do
            register
            value :value_format, from: :text_format
            value :range_format, from: :range_template
            value :disabled
          end
        end
      end

      option :id, :string, required: true,
                           doc: "The slider's DOM id; the label's, description's, status's and other ids start with it."
      option :name, :string, required: true, doc: "The form name: one thumb posts name, a range posts name[] twice."
      option :label, :string, required: true, doc: "The label, which names the thumb (or the range's group)."
      option :value, ActiveModel::Type::Value.new, doc: "One thumb's value, held to min:..max:; min: when absent."
      option :values, ActiveModel::Type::Value.new, doc: "A range: [low, high], two thumbs."
      option :min, :float, default: 0.0, doc: "The track's lower bound."
      option :max, :float, default: 100.0, doc: "The track's upper bound."
      option :step, :float, default: 1.0, doc: "The step a key moves a thumb by and the grid a value snaps to."
      option :min_steps_between_thumbs, :integer, default: 0, doc: "A range's least gap, in steps."
      option :orientation, :symbol, default: :horizontal, doc: "horizontal, or vertical: a 160px track, its minimum at the bottom."
      option :value_display, :symbol, default: :tooltip,
                                      doc: "tooltip shows the value in a bubble on hover, keyboard focus and drag; text shows it at " \
                                           "the row's end; none shows nothing."
      option :value_format, :string, doc: "The value's words, with %{value} for the number (\"%{value}°F\"); also aria-valuetext."
      option :marks, ActiveModel::Type::Value.new, default: [],
                                                   doc: "Ticks across the track: [{ value:, label: }], the label optional."
      option :label_hidden, :boolean, default: false, doc: "Keeps the label and the description for assistive technology only."
      option :description, :string, doc: "Help text under the label, which also describes the thumbs."
      option :label_tooltip, :string, doc: "Help shown by an info tip after the label."
      option :required, :boolean, default: false, doc: "Shows the Required mark and describes the thumbs as required."
      option :optional, :boolean, default: false, doc: "Shows the Optional mark; it wins over required:."
      option :status, :symbol, doc: "error, warning or success; error sets aria-invalid on every thumb."
      option :status_message, :string, doc: "The status's message, under the slider with its glyph."
      option :disabled, :boolean, default: false,
                                  doc: "Dims the slider and refuses every change; the thumbs keep their tab stop and post nothing."
      option :disabled_message, :string, doc: "With disabled:, why: a tooltip above the track on hover and keyboard focus."

      validates :orientation, inclusion: { in: ORIENTATIONS }
      validates :value_display, inclusion: { in: VALUE_DISPLAYS }
      validates :status, inclusion: { in: STATUSES }, allow_nil: true

      part "astryx-component-slider", "The row holding the control and the value as text",
           states: {
             "data-orientation" => { condition: "always", values: ORIENTATIONS.map(&:to_s) },
             "data-value-display" => { condition: "always: what shows the value (none while a disabled message shows)",
                                       values: VALUE_DISPLAYS.map(&:to_s) },
             "data-disabled" => { condition: "set when disabled: is", values: %w[true] },
             "data-mark-labels" => { condition: "set when a horizontal slider's marks have labels", values: %w[true] }
           }
      part "astryx-component-slider-control", "Poetry's slider and the marks over it; a range's group, named by the label. " \
                                               "With disabled_message: it is the tooltip's trigger and takes that slot"
      part "astryx-component-slider-marks", "The ticks and their labels, hidden from assistive technology"
      part "astryx-component-slider-mark", "A tick across the track",
           states: { "data-filled" => { condition: "set where the fill reaches the tick", values: %w[true] } }
      part "astryx-component-slider-mark-label", "A tick's label under it; a press sets the nearest thumb to its value"
      part "astryx-component-slider-text", "value_display: :text: the value at the row's end"
      part "astryx-component-slider-reserve", "The text's widest width, unseen, so the track keeps one length"
      part "astryx-component-slider-value", "The value's words in the text"
      part "astryx-component-slider-required", "The hidden \"Required\" that describes a required slider's thumbs"
      part "astryx-component-slider-reason", "The disabled message's hidden copy, which describes the thumbs"

      # Raises on a value_format: without %{value}, which Poetry's slider
      # would read as a translation key; elsewhere logs it and shows the
      # bare number.
      # @api private
      def before_render
        return if value_format.blank? || words_format

        message = "astryx_component_slider value_format: must hold %{value} - got #{value_format.to_s[0, 40].inspect}" # rubocop:disable Style/FormatStringToken
        raise ArgumentError, message if strict_passthrough?

        log_misuse(message)
      end

      # The field round the row, with the marks' places before it.
      # @api private
      def call
        sheet = marks_style
        body = safe_join([ sheet, row, required_tag, reason_tag ].compact)
        render(field) { body }
      end

      # The row's attributes: its states as data, and the name its <style>
      # block is scoped to.
      def root_attributes
        attrs = { "id" => id, "data-orientation" => orientation.to_s, "data-value-display" => shown_display.to_s,
                  "data-disabled" => ("true" if disabled), "data-mark-labels" => ("true" if mark_labels?),
                  "data-astryx-component-slider-scope" => (scope if resolved_marks.any?) }
        super(attrs.compact)
      end

      private

      # A number as the original prints it: 72.0 is 72, 0.5 stays.
      def plain(number)
        number = number.to_f.round(10)
        number == number.to_i ? number.to_i.to_s : number.to_s
      end

      def range? = values.present?

      # The thumbs' values, held to the track and sorted: one, or two.
      def thumb_values
        @thumb_values ||= begin
          list = range? ? Array(values).first(2) : [ value.nil? ? min : value ]
          list.map { finite(it).clamp(min, max) }.sort
        end
      end

      def finite(number)
        Float(number).then { it.finite? ? it : min }
      rescue ArgumentError, TypeError
        min
      end

      def field
        @field ||= Community::AstryxComponentField::Component.new(
          id:, label:, label_hidden:, description:, label_tooltip:, required:, optional:, disabled:,
          status:, status_message:, status_variant: :detached, group: true
        )
      end

      def error? = status&.to_sym == :error
      def reason? = disabled && disabled_message.present?
      def conveys_required? = required && !optional

      # What shows the value: a disabled slider that says why shows the
      # reason instead of the value's bubble.
      def shown_display
        value_display.to_sym == :tooltip && reason? ? :none : value_display.to_sym
      end

      def mark_labels? = orientation.to_sym == :horizontal && resolved_marks.any? { it[:label].present? }

      # The row: the control (inside the tooltip when a disabled slider says
      # why) and the value as text.
      def row
        element_tag(:div, safe_join([ reason? ? tooltip : control, text_tag ].compact), **root_attributes.symbolize_keys)
      end

      # Poetry's slider and the marks over it; a range's group carries the
      # label as its name and each thumb its own. As the tooltip's trigger it
      # takes the tooltip's slot, so the stylesheet finds it by its marker.
      def control(wiring = nil)
        own = { "data-astryx-component-slider-control" => "", "aria-labelledby" => (field.label_id if range?),
                "role" => ("group" if range?) }.compact
        attrs = element_attributes(:control, own)
        attrs = Poetry::Core::HTML::Attributes.merged(attrs.except("data-slot"), wiring) if wiring
        element_tag(:div, safe_join([ slider, marks_tag ].compact), **attrs.symbolize_keys)
      end

      def slider
        render(Poetry::Ui::Slider::Component.new(
                 name:, **(range? ? { values: thumb_values } : { value: thumb_values.first }),
                 min:, max:, step:, min_steps_between_thumbs:, orientation:, disabled:, invalid: error?,
                 thumb_alignment: :edge, value_text: words_format,
                 label: (range? ? [ say(:minimum_thumb), say(:maximum_thumb) ] : nil),
                 labelled_by: (field.label_id unless range?), described_by:
               ))
      end

      # The description, the status, the required word and the reason.
      def described_by
        [ field.control_attributes["aria-describedby"], (required_id if conveys_required?), (reason_id if reason?) ]
          .compact.join(" ").presence
      end

      # A disabled slider with a reason: Poetry's tooltip above the control,
      # opened by hover on it and by focus on a thumb inside it.
      def tooltip
        render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, delay_duration: 200, class: "contents",
                                                  content_class: "astryx-component-tooltip")) do |tip|
          tip.with_trigger(compose: true) do |wiring|
            wiring = wiring.deep_dup
            data = wiring[:data]
            data[:action] = data[:action].to_s.gsub(Regexp.union(FOCUS_ACTIONS.keys), FOCUS_ACTIONS) if data
            control(wiring)
          end
          disabled_message
        end
      end

      # The ticks and their labels, numbered for the <style> block.
      def marks_tag
        return if resolved_marks.empty?

        ticks = resolved_marks.each_with_index.map do |mark, index|
          tick = element_tag(:span, "", **element_attributes(:mark, { "data-mark" => index.to_s, "data-value" => plain(mark[:value]),
                                                                      "data-filled" => ("true" if filled?(mark[:value])) }.compact))
          next tick if mark[:label].blank?

          label = element_tag(:span, mark[:label], **element_attributes(:mark_label, { "data-mark" => index.to_s,
                                                                                       "data-value" => plain(mark[:value]) }))
          safe_join([ tick, label ])
        end
        element_tag(:div, safe_join(ticks), **element_attributes(:marks, { "aria-hidden" => "true" }))
      end

      # The marks that can be drawn: numbered and on the track.
      def resolved_marks
        @resolved_marks ||= (marks.is_a?(Array) ? marks : []).filter_map do |mark|
          next unless mark.respond_to?(:to_h)

          mark = mark.to_h.symbolize_keys
          number = Float(mark[:value], exception: false)
          next unless number&.finite? && number.between?(min, max)

          { value: number, label: mark[:label].to_s, at: (number - min) / (max - min) }
        end
      end

      # A tick the fill reaches: at or behind the thumb, or between a range's thumbs.
      def filled?(number)
        range? ? number.between?(thumb_values.first, thumb_values.last) : number <= thumb_values.first
      end

      def number_text(number) = format("%.6f", number).sub(/\.?0+\z/, "")

      def scope = @scope ||= Digest::SHA256.hexdigest(resolved_marks.map { number_text(it[:at]) }.join("|"))[0, 12]

      # Each tick's place along the travel, scoped to the row.
      def marks_style
        return if resolved_marks.empty?

        base = "[data-astryx-component-slider-scope=\"#{scope}\"]"
        sheet = resolved_marks.each_with_index.map do |mark, index|
          "#{base} [data-mark=\"#{index}\"] { --astryx-component-slider-mark-at: #{number_text(mark[:at])}; }"
        end
        element_tag(:style, sheet.join(" ").html_safe, nonce: style_nonce) # rubocop:disable Rails/OutputSafety -- numbers and fixed words alone
      end

      # value_display: :text: the value's words at the row's end, over an
      # unseen run of zeros as wide as the widest words a step can show.
      def text_tag
        return unless shown_display == :text

        reserve = element_tag(:span, "0" * (reserved_length + 1), **element_attributes(:reserve, { "aria-hidden" => "true" }))
        words = element_tag(:span, shown_text, **element_attributes(:value))
        element_tag(:span, safe_join([ reserve, words ]), **element_attributes(:text))
      end

      # value_format: when it holds the number's place, else nil.
      def words_format = (value_format if value_format.to_s.include?(VALUE_TOKEN))

      def words_for(number)
        number = plain(number)
        words_format ? words_format.gsub(VALUE_TOKEN, number) : number
      end

      def shown_text
        return words_for(thumb_values.first) unless range?

        range_words(words_for(thumb_values.first), words_for(thumb_values.last))
      end

      def range_words(start, finish) = range_template.gsub("%{start}", start).gsub("%{end}", finish) # rubocop:disable Style/FormatStringToken

      # The longest words a step can show; a range counts its words with both
      # values that long.
      def reserved_length
        longest = shown_steps.map { words_for(it).length }.max
        zeros = "0" * longest
        range? ? range_words(zeros, zeros).length : longest
      end

      # Every value a step reaches, or for a long track its ends and one
      # step in from them, and max itself.
      def shown_steps
        count = ((max - min) / step).floor
        list = count <= MEASURED_STEPS ? (0..count).map { min + (it * step) } : [ min, min + step, max - step ]
        list.map { it.round(precision).clamp(min, max) } << max
      end

      def precision = [ step, min ].map { plain(it).split(".")[1].to_s.length }.max

      # The controller's words: the value's format, and a range's.
      def text_format = words_format || VALUE_TOKEN
      def range_template = say(:range_value, start: "%{start}", end: "%{end}") # rubocop:disable Style/FormatStringToken

      def required_id = "#{id}-required"
      def reason_id = "#{id}-reason"

      def required_tag
        return unless conveys_required?

        element_tag(:span, say(:required), **element_attributes(:required, { "id" => required_id, "hidden" => true }))
      end

      def reason_tag
        return unless reason?

        element_tag(:span, disabled_message, **element_attributes(:reason, { "id" => reason_id, "hidden" => true }))
      end

      def say(key, **values)
        t("community.astryx_component_slider.#{key}", default: ENGLISH.fetch(key), **values)
      end

      # The nonce of the page's Content Security Policy for the <style>
      # block: nil where the app sets no policy, and where the render has
      # no request or session to keep one in.
      def style_nonce
        return unless helpers.respond_to?(:content_security_policy_nonce) && helpers.try(:request)

        helpers.content_security_policy_nonce
      rescue ActionDispatch::Request::Session::DisabledSessionError
        nil
      end
    end
  end
end
