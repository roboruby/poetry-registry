# frozen_string_literal: true

module Community
  module AssistantUiElementsContextDisplay
    # A compact meter for how much of a model's context window a thread
    # has used: a ring with a percentage, a short bar with a count, or the
    # plain "used / window" text. Hovering or focusing it opens a tooltip
    # with the percent full, the bar and one row per kind of token.
    #
    # Adapted from assistant-ui's elements-context-display (MIT, Copyright
    # (c) 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    # The token arithmetic of its context-usage, tokens and
    # context-display-state utilities is ported inline as private Ruby.
    #
    # @example The ring under a composer
    #   <%= assistant_ui_elements_context_display(variant: :ring, model_context_window: 200_000,
    #         usage: { total_tokens: 148_000, input_tokens: 92_000, output_tokens: 56_000 }) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_context_display

      VARIANTS = %i[ring bar text].freeze
      SIDES = %i[top right bottom left].freeze
      RING_SIZE = 18
      RING_STROKE = 2.5
      RING_RADIUS = (RING_SIZE - RING_STROKE) / 2
      RING_CIRCUMFERENCE = 2 * Math::PI * RING_RADIUS
      SEGMENTS = [ [ "Input", :input_tokens ], [ "Cached input", :cached_input_tokens ],
                  [ "Output", :output_tokens ], [ "Reasoning", :reasoning_tokens ] ].freeze
      UNITS = [ [ 1_000, "k" ], [ 1_000_000, "M" ], [ 1_000_000_000, "B" ], [ 1_000_000_000_000, "T" ] ].freeze

      AGENT_RULES = [
        "usage: is { total_tokens:, input_tokens:, cached_input_tokens:, output_tokens:, reasoning_tokens: }; the bar is the provider's total against model_context_window:.",
        "Nothing renders when usage is nil or empty, so it is safe to place before the first reply."
      ].freeze

      option :variant, :symbol, default: :ring, doc: "The preset: ring, bar or text."
      option :model_context_window, :integer, required: true, doc: "The model's context window, in tokens."
      option :usage, ActiveModel::Type::Value.new, doc: "Token usage hash; nothing renders without it."
      option :side, :symbol, default: :top, doc: "Where the tooltip opens: top, right, bottom or left."
      option :open, :boolean, default: false, doc: "Server-renders the tooltip open."

      validates :variant, inclusion: { in: VARIANTS }
      validates :side, inclusion: { in: SIDES }
      validates :model_context_window, numericality: { greater_than: 0 }

      part "assistant-ui-elements-context-display", "The tooltip's root around the trigger, with no box of its own"
      part "context-display-trigger", "The button that shows the meter",
           states: { "data-variant" => { condition: "always", values: %w[ring bar text] } }
      part "context-display-track", "The bar's track, in the trigger and in the tooltip"
      part "context-display-popover", "The tooltip body: percent full, bar and token rows"

      # Renders nothing without usage.
      # @api private
      def render?
        !usage_hash.empty?
      end

      # @api private
      def call
        tip = Poetry::Ui::Tooltip::Component.new(**tooltip_options)
        render(tip) do |t|
          t.with_trigger(compose: true) { |wiring| trigger(wiring) }
          popover_body
        end
      end

      private

      def usage_hash
        @usage_hash ||= usage.respond_to?(:to_h) ? usage.to_h.symbolize_keys : {}
      end

      def tooltip_options
        options = { side:, side_offset: 8, open:, identity: self.class.component_title, class: css(:tooltip),
                    content_class: css(:popover), label: "Context usage: #{percent.round}% full, #{count(shown_total)} of #{count(model_context_window)} tokens",
                    data: { slot: root_slot } }
        stable_key ? options.merge(key: stable_key) : options
      end

      def trigger(wiring)
        attrs = Poetry::Core::HTML::Attributes.merged(
          { type: "button", "aria-label": "Context usage", class: css(variant), data: { slot: "context-display-trigger", variant: } },
          html_attributes
        )
        helpers.tag.button(**Poetry::Core::HTML::Attributes.merged(attrs, wiring).symbolize_keys) { visual }
      end

      def visual
        case variant
        when :ring then ring_visual + helpers.tag.span(percent.round.to_s + "%", class: css(:ring_label))
        when :bar then bar_visual
        else "#{count(total)} / #{count(model_context_window)}".html_safe
        end
      end

      def ring_visual
        c = RING_SIZE / 2.0
        circle = { cx: c, cy: c, r: RING_RADIUS, fill: "none", "stroke-width": RING_STROKE }
        helpers.tag.svg("aria-hidden": "true", width: RING_SIZE, height: RING_SIZE, viewBox: "0 0 #{RING_SIZE} #{RING_SIZE}", class: css(:ring_svg)) do
          helpers.tag.circle(**circle, class: css(:ring_track)) +
            helpers.tag.circle(**circle, "stroke-linecap": "round", "stroke-dasharray": RING_CIRCUMFERENCE.round(3),
                               "stroke-dashoffset": (RING_CIRCUMFERENCE - (percent / 100) * RING_CIRCUMFERENCE).round(3),
                               class: css(:ring_value), data: { severity: })
        end
      end

      def bar_visual
        helpers.tag.div(class: css(:bar_wrap)) do
          helpers.tag.div(class: "#{css(:track)} h-1.5 w-16", data: { slot: "context-display-track" }) do
            helpers.tag.div("", class: css(:fill), style: "width: #{percent.round(2)}%", data: { severity: })
          end + helpers.tag.span("#{count(total)} (#{percent.round}%)", class: css(:bar_label))
        end
      end

      def popover_body
        helpers.tag.div(class: "text-xs") do
          head = helpers.tag.div(class: "flex items-baseline justify-between gap-6 whitespace-nowrap") do
            helpers.tag.span("#{percent.round}% full", class: css(:percent), data: { severity: }) +
              helpers.tag.span("#{count(shown_total)} / #{count(model_context_window)}", class: "font-mono tabular-nums")
          end
          track = helpers.tag.div(class: "#{css(:track)} mt-2.5 h-1", data: { slot: "context-display-track" }) do
            helpers.tag.div("", class: "#{css(:fill)} #{"min-w-1" if total.positive?}".strip, style: "width: #{percent.round(2)}%", data: { severity: })
          end
          head + track + segment_rows
        end
      end

      def segment_rows
        return "".html_safe if segments.empty?
        helpers.tag.div(class: "mt-3 grid gap-1.5") do
          helpers.safe_join(segments.map do |label, tokens|
            helpers.tag.div(class: "flex items-baseline justify-between gap-6") do
              helpers.tag.span(label, class: "text-muted-foreground") + helpers.tag.span(count(tokens), class: "font-mono tabular-nums")
            end
          end)
        end
      end

      # The segments with tokens, in the original's order.
      def segments
        SEGMENTS.filter_map { |label, key| [ label, usage_hash[key].to_i ] if usage_hash[key].to_i.positive? }
      end

      def total = usage_hash[:total_tokens].to_i.clamp(0..)

      def shown_total = [ total, model_context_window ].min

      def percent
        @percent ||= total.zero? ? 0.0 : [ (total.to_f / model_context_window) * 100, 100.0 ].min
      end

      def severity
        if percent > 85 then "critical"
        elsif percent >= 65 then "warning"
        else "normal"
        end
      end

      # 950, 48.2k, 1M: one decimal in the first unit that keeps it under a thousand.
      def count(tokens)
        return tokens.to_s if tokens < 1_000
        label = ""
        UNITS.each do |size, suffix|
          value = (tokens.to_f / size * 10).round / 10.0
          label = "#{value == value.to_i ? value.to_i : value}#{suffix}"
          break if value < 1_000
        end
        label
      end
    end
  end
end
