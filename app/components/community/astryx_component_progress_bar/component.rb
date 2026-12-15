# frozen_string_literal: true

require "digest"

module Community
  module AstryxComponentProgressBar
    # A horizontal bar showing how far a task has got: Poetry's progress
    # (role=progressbar with its label, value readout, track and fill) in the
    # original's look, plus the target marks and the disabled state Poetry's
    # progress does not have.
    #
    # label: names the bar and shows above it in 14px medium; label_hidden:
    # keeps the name for assistive technology and draws no caption. With
    # value_label: the value shows at the row's end in the muted colour, as
    # the rounded percent ("45%") or, with value_format:, in the words of a
    # format string over %{value} and %{max} ("3.2 GB / 5 GB"); the same
    # words are the bar's aria-valuetext. indeterminate: draws a segment
    # sliding along the track (a pulse in place under reduced motion) and
    # leaves aria-valuenow, its readout and the marks out. variant: is
    # :accent, :success, :warning, :error, :info or :neutral. disabled:
    # dims the track and fill to half.
    #
    # marks: [{ value: 75, label: "Target" }] draws a 2px by 8px tick at each
    # value on the track, outside the progressbar, a focusable image named by
    # its label whose label also shows in a tooltip above it on hover and on
    # focus. A mark on the filled part takes the colour that reads on the
    # fill, one on the bare track the foreground; a mark exactly at the
    # fill's edge counts as on the fill, except at zero. A value outside
    # 0..max: is held to the track's edge and one that is not a number is
    # dropped.
    #
    # Adapted from Astryx's ProgressBar (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/ProgressBar/ProgressBar.tsx and
    # ProgressBarMarkTooltip.tsx at v0.7.22. The fill's width and the marks'
    # positions are runtime values: here they are rules in a <style> block
    # carrying the page's Content Security Policy nonce, built from numbers
    # and fixed words alone.
    #
    # @example A bar with its percent
    #   <%= astryx_component_progress_bar(value: 75, label: "Storage used", value_label: true) %>
    # @example A bar sized by a class
    #   <%= astryx_component_progress_bar(value: 50, label: "Narrow", class: "w-[200px]") %>
    # @example A custom readout and a target mark
    #   <%= astryx_component_progress_bar(value: 3.2, max: 5, label: "Disk usage", value_label: true,
    #                                     value_format: "%{value} GB / %{max} GB",
    #                                     marks: [ { value: 4, label: "Quota warning" } ]) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_progress_bar

      VARIANTS = %i[accent success warning error info neutral].freeze
      # Poetry's progress word for each variant.
      POETRY_VARIANTS = { accent: :default, success: :success, warning: :warning, error: :destructive,
                          info: :info, neutral: :default }.freeze

      AGENT_RULES = [
        "label: names the bar and is required; label_hidden: true keeps the name and draws no caption.",
        "Pass value_label: true to show the value at the row's end; value_format: \"%{value} of %{max}\" words it.",
        "Pass indeterminate: true when the amount is not known; it has no value, readout or marks.",
        "marks: [{ value:, label: }] draws target ticks with a tooltip; a mark's value is on the 0..max: scale."
      ].freeze

      option :value, ActiveModel::Type::Value.new, default: 0,
                                                   doc: "The current progress, held to 0..max:. A number that is not finite counts as 0."
      option :max, ActiveModel::Type::Value.new, default: 100, doc: "The completion value. Zero or less draws an empty bar."
      option :label, :string, required: true, doc: "The bar's accessible name and, unless label_hidden:, its caption."
      option :label_hidden, :boolean, default: false, doc: "Keeps label: as the name only, with no visible caption."
      option :value_label, :boolean, default: false, doc: "Shows the value at the end of the label row."
      option :value_format, :string,
             doc: "The value's words over %{value} and %{max}, such as \"%{value} of %{max}\"; also the aria-valuetext."
      option :variant, :symbol, default: :accent, doc: ":accent, :success, :warning, :error, :info or :neutral."
      option :indeterminate, :boolean, default: false, doc: "The amount is not known: a segment slides along the track."
      option :marks, ActiveModel::Type::Value.new, default: [],
                                                   doc: "Target ticks: [{ value:, label: }], each shown in a tooltip."
      option :disabled, :boolean, default: false, doc: "Dims the track and fill to half."

      validates :variant, inclusion: { in: VARIANTS }

      part "astryx-component-progress-bar", "The column holding the progress and its marks",
           states: {
             "data-variant" => { condition: "always", values: VARIANTS.map(&:to_s) },
             "data-disabled" => "disabled: true",
             "data-indeterminate" => "indeterminate: true",
             "data-label-hidden" => "label_hidden: true"
           }
      part "astryx-component-progress-bar-mark", "A target tick on the track, outside the progressbar",
           states: { "data-placement" => { condition: "always", values: %w[fill track] } }

      # The <style> block for the fill and the marks, then the column.
      # @api private
      def call
        column = element_tag(:div, safe_join([ progress_tag, *mark_tags ]), **root_attributes)
        sheet = positions_style
        sheet ? safe_join([ sheet, column ]) : column
      end

      # The root's attributes: the state as the original reflects it and the
      # name its <style> block is scoped to.
      # @api private
      def root_attributes
        attrs = { "data-variant" => variant.to_s }
        attrs["data-disabled"] = "" if disabled
        attrs["data-indeterminate"] = "" if indeterminate
        attrs["data-label-hidden"] = "" if label_hidden
        attrs["data-astryx-component-progress-bar-scope"] = scope unless indeterminate
        super(attrs)
      end

      private

      # A number the original would take: finite, and not a string.
      def finite?(number) = number.is_a?(Numeric) && number.real? && number.to_f.finite?

      def safe_max = @safe_max ||= finite?(max) ? max.to_f : 0.0

      def clamped = @clamped ||= (finite?(value) ? value.to_f : 0.0).clamp(0.0, safe_max)

      def percentage = @percentage ||= safe_max.positive? ? clamped / safe_max * 100 : 0.0

      # A number as the original prints it: 3.2 stays, 5.0 is 5.
      def plain(number)
        rounded = number.to_f.round(4)
        rounded == rounded.to_i ? rounded.to_i.to_s : rounded.to_s
      end

      def value_text
        return if indeterminate
        return "#{percentage.round}%" if value_format.blank?

        format(value_format, value: plain(clamped), max: plain(safe_max))
      rescue ArgumentError, KeyError
        refuse("value_format: #{value_format.to_s[0, 40].inspect} takes only %{value} and %{max}")
        "#{percentage.round}%"
      end

      # Poetry's progress: its label row, track and fill. Its amounts are
      # whole numbers, so the exact ones go over them (aria here, the width
      # in the <style> block).
      def progress_tag
        aria = { label: label }
        unless indeterminate
          aria.merge!(valuenow: plain(clamped), valuemin: 0, valuemax: plain(safe_max), valuetext: value_text)
        end
        render(Poetry::Ui::Progress::Component.new(
                 value: indeterminate ? nil : clamped.floor, max: [ safe_max.ceil, 1 ].max, label: label,
                 show_label: !label_hidden, show_value: value_label && !indeterminate,
                 value_text: value_text, variant: POETRY_VARIANTS.fetch(variant), indeterminate: indeterminate,
                 aria: aria
               ))
      end

      # The marks that can be drawn: numbered, positioned, and told apart by
      # where they sit.
      def resolved_marks
        @resolved_marks ||= begin
          list = marks.is_a?(Array) ? marks : []
          list.filter_map { |mark| resolve(mark) }
        end
      end

      def resolve(mark)
        return unless mark.respond_to?(:to_h)

        mark = mark.to_h.symbolize_keys
        number = mark[:value]
        return unless finite?(number)

        position = safe_max.positive? ? number.to_f.clamp(0.0, safe_max) / safe_max * 100 : 0.0
        { label: mark[:label].to_s, position: position, on_fill: percentage.positive? && position <= percentage }
      end

      def mark_tags
        return [] if indeterminate

        resolved_marks.each_with_index.map { |mark, index| mark_tag(mark, index) }
      end

      # A tick in Poetry's tooltip: the tooltip's root takes no box, and the
      # tick is its trigger, a focusable image named by its label.
      def mark_tag(mark, index)
        render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, class: "contents",
                                                  content_class: "astryx-component-tooltip")) do |tooltip|
          tooltip.with_trigger(compose: true) do |wiring|
            element_tag(:span, "", **element_attributes(:mark, mark_attributes(mark, index, wiring)))
          end
          mark[:label]
        end
      end

      def mark_attributes(mark, index, wiring)
        data = wiring.fetch(:data, {}).transform_keys { "data-#{it.to_s.dasherize}" }
        { "id" => wiring[:id], "role" => "img", "aria-label" => mark[:label], "tabindex" => "0",
          "data-mark" => index.to_s, "data-placement" => mark[:on_fill] ? "fill" : "track" }.merge(data)
      end

      # Every value written into the sheet is a number formatted here.
      def number_text(number) = format("%.4f", number).sub(/\.?0+\z/, "")

      def rules
        @rules ||= begin
          list = []
          list << "fill=#{number_text(percentage)}" unless indeterminate
          resolved_marks.each_with_index { |mark, index| list << "#{index}=#{number_text(mark[:position])}" } unless indeterminate
          list
        end
      end

      def scope = @scope ||= Digest::SHA256.hexdigest(rules.join("|"))[0, 12]

      # The fill's exact width and each mark's place, scoped to the column.
      def positions_style
        return if indeterminate

        base = "[data-astryx-component-progress-bar-scope=\"#{scope}\"]"
        sheet = +"#{base} [data-slot=\"progress-indicator\"] { width: #{number_text(percentage)}% !important; }"
        resolved_marks.each_with_index do |mark, index|
          sheet << " #{base} [data-mark=\"#{index}\"] { inset-inline-start: #{number_text(mark[:position])}%; }"
        end
        element_tag(:style, sheet.html_safe, nonce: style_nonce) # rubocop:disable Rails/OutputSafety -- numbers and fixed words alone
      end

      # Raises in development and test; logs elsewhere.
      def refuse(message)
        message = "astryx_component_progress_bar #{message}"
        raise ArgumentError, message if strict_passthrough?

        log_misuse(message)
        nil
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
