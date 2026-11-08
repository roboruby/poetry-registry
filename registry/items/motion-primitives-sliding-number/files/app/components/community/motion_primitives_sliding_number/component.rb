# frozen_string_literal: true

require "bigdecimal"

module Community
  module MotionPrimitivesSlidingNumber
    # A number whose digits each slide up or down to their new figure on a
    # spring, like an odometer: every place is a one-character window over
    # a column of 0 to 9. The server renders each column at rest on its
    # digit; when the value changes through a Turbo morph, or a script sets
    # data-community--motion-primitives-sliding-number-value-value, the
    # controller springs each place from the figure it shows to the new one.
    # Screen readers get the number, never the columns.
    #
    # Adapted from motion-primitives/sliding-number (MIT, Copyright (c) 2024
    # ibelick), https://github.com/ibelick/motion-primitives.
    #
    # @example A count a morph keeps current
    #   <%= motion_primitives_sliding_number(value: @count) %>
    # @example Minutes on a clock
    #   <%= motion_primitives_sliding_number(value: 7, pad_start: true) %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_sliding_number

      DIGIT = "--community-motion-primitives-sliding-number-digit"
      NUMERAL = "--community-motion-primitives-sliding-number-numeral"

      AGENT_RULES = [
        "value: is the real number, rendered by the server. Change it with a Turbo morph (turbo_stream.replace " \
        "with method: :morph, or a morphing refresh) or by setting the value attribute, and each digit slides there.",
        "The digits take the surrounding font: size and weight them on a wrapper (font-mono reads best)."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--motion-primitives-sliding-number" do
            register
            value :value, from: :value_number
            value :pad_start
          end
        end
        on :reader do
          controller(:"community--motion-primitives-sliding-number") { target :reader }
        end
        on :minus do
          controller(:"community--motion-primitives-sliding-number") { target :minus }
        end
        on :integer do
          controller(:"community--motion-primitives-sliding-number") { target :integer }
        end
        on :separator do
          controller(:"community--motion-primitives-sliding-number") { target :separator }
        end
        on :decimals do
          controller(:"community--motion-primitives-sliding-number") { target :decimals }
        end
      end

      option :value, :float, required: true, doc: "The number."
      option :pad_start, :boolean, default: false, doc: "Pads a whole part under 10 with a leading zero (07)."
      option :decimal_separator, :string, default: ".", doc: "The character between the whole and decimal digits."

      part "motion-primitives-sliding-number", "The number; the digits slide in the aria-hidden display"
      part "motion-primitives-sliding-number-reader", "The number for screen readers, visually hidden"
      part "motion-primitives-sliding-number-display", "The visible sign, digits and separator"
      part "motion-primitives-sliding-number-minus", "The minus sign | states: hidden (not negative)"
      part "motion-primitives-sliding-number-integer", "The whole digits, ones place first in the markup, shown left to right"
      part "motion-primitives-sliding-number-separator", "The decimal separator | states: hidden (no decimals)"
      part "motion-primitives-sliding-number-decimals", "The decimal digits"
      part "motion-primitives-sliding-number-digit", "One place: a 1ch window on --community-motion-primitives-sliding-number-digit"
      part "motion-primitives-sliding-number-sizer", "An invisible 0 that gives the window its height"
      part "motion-primitives-sliding-number-numeral", "One figure of the column, offset from the window by the digit"

      def before_render
        raise ArgumentError, "value: must be a finite number" unless value.to_f.finite?
      end

      # The whole digits, ones first, padded as the original pads them.
      #
      # @return [Array<String>]
      def integer_digits
        whole = number_text.split(".").first
        whole = "0#{whole}" if pad_start && whole.to_i < 10
        whole.chars.reverse
      end

      # @return [Array<String>]
      def decimal_digits = number_text.split(".")[1].to_s.chars

      def negative? = value.to_f.negative?

      def reader_text
        whole = integer_digits.reverse.join
        decimals = decimal_digits.join
        "#{"-" if negative?}#{whole}#{"#{decimal_separator}#{decimals}" unless decimals.empty?}"
      end

      # One place: the invisible 0 that sizes the window, then the column
      # of figures offset by the digit.
      #
      # @param digit [String] the figure the place rests on
      # @return [ActiveSupport::SafeBuffer]
      def column(digit)
        element_tag(:span, **element_attributes(:digit, { "data-digit" => digit, "style" => "#{DIGIT}: #{digit}" })) do
          safe_join([ element_tag(:span, "0", **element_attributes(:sizer)),
                      *(0..9).map { |n| element_tag(:span, n.to_s, **element_attributes(:numeral, { "style" => "#{NUMERAL}: #{n}" })) } ])
        end
      end

      private

      # The absolute value as JavaScript's toString writes it: 5 not 5.0,
      # 0.00001 in full.
      def number_text
        @number_text ||= begin
          magnitude = value.to_f.abs
          magnitude == magnitude.truncate ? magnitude.to_i.to_s : BigDecimal(magnitude.to_s).to_s("F")
        end
      end

      def value_number = value.to_f
    end
  end
end
