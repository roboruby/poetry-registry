# frozen_string_literal: true

module Community
  module CultUiTimer
    # A pill holding a clock icon and a time. Without time: it counts up from
    # zero in the format asked for, driven by a small controller on
    # requestAnimationFrame, and page buttons start, stop, reset or toggle it
    # with commandfor: its id. With time: it shows that text and does not
    # count (the original's compound form). loading: true starts it on load
    # and spins the icon while it runs; with motion reduced the saved value
    # stays and the icon holds still, and a person's Start always counts.
    #
    # Adapted from cult-ui's timer (MIT, Copyright (c) 2023 Jordan-Gilliam),
    # https://github.com/nolly-studio/cult-ui.
    #
    # @example A stopwatch a button starts
    #   <%= cult_ui_timer(id: "lap", format: :mm_ss, variant: :outline, size: :lg) %>
    #   <%= poetry_button(type: "button", command: "--toggle", commandfor: "lap", label: "Start or stop") { poetry_icon(name: :play) } %>
    # @example A fixed time
    #   <%= cult_ui_timer(time: "01:23", loading: true) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_timer

      VARIANTS = %i[default outline ghost destructive].freeze
      SIZES = %i[sm md lg].freeze
      FORMATS = %i[ss_ms mm_ss hh_mm_ss].freeze

      AGENT_RULES = [
        "Without time: it counts from zero; give it an id: and move it with buttons: poetry_button(command: \"--start\" " \
        "(or \"--stop\", \"--reset\", \"--toggle\"), commandfor: the timer's id). Start counts from zero again; reset sets zero.",
        "time: shows that text and never counts; loading: true then only spins the icon.",
        "The timer is announced as a timer and its changes are not read out; name it with label:."
      ].freeze

      style :variant, default: :default, required: true, variants: VARIANTS,
                      doc: "The surface: default, outline, ghost or destructive."
      style :size, default: :md, required: true, variants: SIZES,
                   doc: "The height, padding and text size: sm, md or lg."

      option :loading, :boolean, default: false,
                                 doc: "Runs the timer from load and spins the icon; with motion reduced it holds still."
      option :format, ActiveModel::Type::Value.new, default: :ss_ms,
                                                   doc: "How the elapsed time reads: ss_ms (00.00), mm_ss (00:00) or hh_mm_ss (00:00:00)."
      option :time, :string, doc: "A fixed text to show; the timer then does not count."
      option :label, :string, doc: "The timer's accessible name; defaults to a translated \"Timer\"."

      part "cult-ui-timer", "The timer pill (role timer, live announcements off)"
      part "cult-ui-timer-icon", "The clock, spinning while the timer is loading or running"
      part "cult-ui-timer-display", "The time, in a tabular monospace face"

      use_stimulus do
        on :root, if: -> { counts? } do
          controller :"community--cult-ui-timer" do
            register
            value :format, from: :format_name
            value :loading
            action :command, on: :command
          end
        end
        on :display, if: -> { counts? } do
          controller(:"community--cult-ui-timer") { target :display }
        end
      end

      # Raises for a format the display cannot write.
      def before_render
        raise ArgumentError, "format: must be one of #{FORMATS.join(", ")}" unless FORMATS.include?(format_name.to_sym)
      end

      def root_attributes(extra = {})
        super({ "role" => "timer", "aria-live" => "off", "aria-label" => accessible_name,
                "data-variant" => variant, "data-running" => (loading ? "" : nil) }.merge(extra))
      end

      def call
        element_tag(:div, **root_attributes) do
          safe_join([ element_tag(:span, helpers.poetry_icon(name: :clock, class: "size-full", "aria-hidden": "true"),
                                  **element_attributes(:icon, { "class" => icon_class, "aria-hidden" => "true" })),
                      element_tag(:span, shown, **element_attributes(:display, { "data-cult-ui-timer-target" => nil })) ])
        end
      end

      # The format: option, read here and never through `format`, which
      # answers Rails.
      #
      # @return [String]
      def format_name = (attribute("format") || :ss_ms).to_s

      define_method(:format) { nil }

      # True when the timer counts: no fixed time.
      def counts? = time.blank?

      # The text the server draws: the fixed time, or zero in the format.
      def shown
        time.presence || { "ss_ms" => "00.00", "mm_ss" => "00:00", "hh_mm_ss" => "00:00:00" }.fetch(format_name)
      end

      private

      def icon_class = class_names(css(:icon), css(:"icon_#{size}"))

      def accessible_name = label.presence || t("community.cult_ui_timer.label", default: "Timer")
    end
  end
end
