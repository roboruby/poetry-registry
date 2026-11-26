# frozen_string_literal: true

module Community
  module CultUiRollingNumber
    # A number that rolls to each new value on a spring. The server renders
    # the value, rounded to precision: and formatted; when a Turbo morph (or
    # a script setting its value attribute) changes it, the digits spring
    # from the figure they show to the new one with the given mass,
    # stiffness and damping, and a change mid-roll carries on from where
    # they are. Screen readers get the number, never the roll. Controls that
    # name the number's id tune its spring as they move, and min: and max:
    # disable the command buttons that would take it past them.
    #
    # Adapted from cult-ui's rolling-number (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The React
    # version takes a format function and onAnimationStart and
    # onAnimationComplete callbacks; this one takes Intl.NumberFormat
    # options, which the server renders too, and dispatches start and
    # complete events.
    #
    # @example A balance a morph keeps current
    #   <%= cult_ui_rolling_number(value: @account.balance, precision: 2,
    #                              format: { style: "currency", currency: "USD" }) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_rolling_number

      # The symbols the server writes for common currencies; any other code renders before the number.
      CURRENCY_UNITS = { "USD" => "$", "EUR" => "€", "GBP" => "£", "JPY" => "¥", "CAD" => "CA$", "AUD" => "A$" }.freeze
      # Intl.NumberFormat's default fraction digits, [minimum, maximum], per style.
      FRACTION_DIGITS = { "decimal" => [ 0, 3 ], "currency" => [ 2, 2 ], "percent" => [ 0, 0 ] }.freeze

      AGENT_RULES = [
        "value: is the real number, rendered by the server. Change it with a Turbo morph (turbo_stream.replace " \
        "with method: :morph, or a morphing refresh) and it rolls there; a plain replace starts a new number.",
        "format: takes Intl.NumberFormat options (style decimal, currency or percent; currency; " \
        "minimumFractionDigits; maximumFractionDigits), and the server formats the same number the browser rolls to.",
        "Give the number an id: to tune it from the page: a range input or poetry_slider with " \
        "data-cult-ui-rolling-number-for: the id and data-cult-ui-rolling-number-spring: mass, stiffness or damping " \
        "sets that spring setting, and an <output> with the same two attributes shows it.",
        "min: and max: bound the number for command buttons: one whose step would pass a bound is disabled."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-rolling-number" do
            register
            value :value, from: :value_number
            value :mass
            value :stiffness
            value :damping
            value :precision
            value :format, from: :format_json, if: -> { number_format.present? }
            value :locale, from: :locale_string
            value :min, if: -> { !min.nil? }
            value :max, if: -> { !max.nil? }
            action :command, on: :command
          end
        end
        on :reader do
          controller(:"community--cult-ui-rolling-number") { target :reader }
        end
        on :display do
          controller(:"community--cult-ui-rolling-number") { target :display }
        end
      end

      option :value, :float, required: true, doc: "The number."
      option :mass, :float, default: 0.8, doc: "The spring's mass: a heavier number rolls slower and swings further."
      option :stiffness, :float, default: 75, doc: "The spring's stiffness: a stiffer number rolls faster."
      option :damping, :float, default: 15, doc: "The spring's damping: more settles with less overshoot."
      option :precision, :integer, default: 0, doc: "The decimal places the number rounds to, rolling and at rest."
      option :format, ActiveModel::Type::Value.new,
             doc: "Intl.NumberFormat options, camelCase keys: style (decimal, currency, percent), currency, " \
                  "minimumFractionDigits, maximumFractionDigits."
      option :locale, :string, doc: "The locale the number is formatted for; the request's when blank."
      option :min, :float, doc: "The lowest number a command button may take it to; one whose step would go lower is disabled."
      option :max, :float, doc: "The highest number a command button may take it to; one whose step would go higher is disabled."

      part "cult-ui-rolling-number", "The number; the roll runs in the aria-hidden display"
      part "cult-ui-rolling-number-reader", "The number for screen readers, visually hidden"
      part "cult-ui-rolling-number-display", "The visible digits, rolled by the controller and set to the " \
                                             "server's text when they land"

      # Raises for options the browser could not format the same way.
      def before_render
        raise ArgumentError, "format: takes an Intl.NumberFormat options Hash" if number_format.present? && !number_format.is_a?(Hash)
        raise ArgumentError, "format: style must be decimal, currency or percent" unless FRACTION_DIGITS.key?(number_style)
        raise ArgumentError, "format: a currency style needs currency:" if number_style == "currency" && format_options["currency"].blank?
        raise ArgumentError, "precision: runs from 0 to 20" unless (0..20).cover?(precision)
        raise ArgumentError, "mass: and stiffness: must be above 0" unless mass.positive? && stiffness.positive?
        raise ArgumentError, "min: must be below max:" if min && max && min >= max
      end

      def call
        text = formatted
        element_tag(:span, **root_attributes) do
          safe_join([ element_tag(:span, text, **element_attributes(:reader)),
                     element_tag(:span, text, **element_attributes(:display, { "aria-hidden" => "true" })) ])
        end
      end

      # The number as the server shows it: rounded to precision:, then laid
      # out the way Intl.NumberFormat lays it out with the same options.
      #
      # @return [String]
      def formatted
        number = value.round(precision)
        number *= 100 if number_style == "percent"
        minimum, maximum = fraction_digits
        digits = helpers.number_with_delimiter(
          helpers.number_with_precision(number.abs, precision: maximum, locale: resolved_locale), locale: resolved_locale
        )
        text = trim(digits, minimum)
        text = case number_style
        when "currency" then "#{currency_unit}#{text}"
        when "percent" then "#{text}%"
        else text
        end
        number.negative? ? "-#{text}" : text
      end

      # The format: option, read here and never through `format`, which
      # answers Rails.
      #
      # @return [Hash, nil]
      def number_format = attribute("format")

      # Rails reads `format` off what it renders and takes the answer for the
      # format of the template, so the option never answers it.
      define_method(:format) { nil }

      private

      def format_options = (number_format || {}).to_h.transform_keys(&:to_s)
      def number_style = format_options.fetch("style", "decimal").to_s
      def resolved_locale = locale.presence || I18n.locale

      # Intl's rule: a maximum alone lowers the minimum to it; a minimum alone raises the maximum to it.
      def fraction_digits
        default_min, default_max = FRACTION_DIGITS.fetch(number_style)
        default_min = default_max = 0 if number_style == "currency" && format_options["currency"].to_s == "JPY"
        minimum = format_options["minimumFractionDigits"]&.to_i
        maximum = format_options["maximumFractionDigits"]&.to_i
        maximum ||= [ default_max, minimum || 0 ].max
        minimum ||= [ default_min, maximum ].min
        [ minimum, maximum ]
      end

      # Drops trailing zeros past the minimum fraction digits, as Intl does.
      def trim(digits, minimum)
        separator = I18n.t("number.format.separator", locale: resolved_locale, default: ".")
        whole, fraction = digits.split(separator, 2)
        return digits unless fraction

        fraction = fraction.sub(/0+\z/, "").ljust(minimum, "0")
        fraction.empty? ? whole : "#{whole}#{separator}#{fraction}"
      end

      def currency_unit
        code = format_options["currency"].to_s
        CURRENCY_UNITS.fetch(code) { "#{code} " }
      end

      def value_number = value.to_f
      def locale_string = resolved_locale.to_s
      def format_json = format_options.to_json
    end
  end
end
