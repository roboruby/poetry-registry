# frozen_string_literal: true

module Community
  module MagicuiScrollBasedVelocity
    # Rows of text (or images) that loop sideways and speed up while the
    # page scrolls: the faster the scroll, the faster every row runs, up to
    # six times its base speed, and scrolling up turns each row around
    # until the scroll goes down again. Each row is a poetry_marquee
    # (poetry-motion), so the loop is CSS, the copies after the first are
    # aria-hidden and inert, and reduced motion stops it with the first
    # copy showing. A Stimulus controller reads the scroll's velocity
    # through a spring and sets each row's playback rate. One button under
    # the rows pauses them all (WCAG 2.2.2).
    #
    # Adapted from Magic UI's scroll-based-velocity (MIT, Copyright (c)
    # Magic UI), https://github.com/magicuidesign/magicui.
    #
    # @example Two rows running opposite ways
    #   <%= magicui_scroll_based_velocity(class: "text-4xl font-bold tracking-[-0.02em] md:text-7xl") do |velocity| %>
    #     <% velocity.with_row(base_velocity: 20) { "Velocity Scroll" } %>
    #     <% velocity.with_row(base_velocity: 20, direction: -1) { "Velocity Scroll" } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :magicui_scroll_based_velocity

      AGENT_RULES = [
        "Each with_row block is one row's content, repeated end to end with no gap: give it its own spacing " \
        "(a trailing px-4 or mx-2 on the items) and no ids or controls a reader needs.",
        "base_velocity: is the share of the row's own width it travels per second at rest (5 = 5%); " \
        "direction: -1 runs it the other way."
      ].freeze

      # The required slot, stated statically so checks can flag it unrendered.
      REQUIRED_SLOTS = { row: "at least one row" }.freeze

      # with_row needs its content block, stated statically.
      SLOT_REQUIRED_CONTENT = { row: "the row's content" }.freeze

      # Which way a row runs: 1 left, -1 right, as the original.
      DIRECTIONS = [ 1, -1 ].freeze

      use_stimulus do
        on :root do
          controller :"community--magicui-scroll-based-velocity" do
            register
          end
        end
        on :row do
          controller(:"community--magicui-scroll-based-velocity") { target :row }
        end
        on :toggle do
          controller :"community--magicui-scroll-based-velocity" do
            target :toggle
            action :toggle, on: :click
          end
        end
      end

      renders_many :rows,
                   doc: "One looping row, its content as the block. base_velocity: (5) is the percent of the row's " \
                        "width it travels each second, direction: 1 runs left and -1 right, scroll_reactivity: " \
                        "false keeps it at its base speed, repeat: (6, 2 to 6) the copies the server renders, " \
                        "label: the row's accessible name.",
                   renders: lambda { |base_velocity: 5, direction: 1, scroll_reactivity: true, repeat: 6, label: nil, &block|
                     raise ArgumentError, "MagicuiScrollBasedVelocity with_row requires a content block" unless block
                     raise ArgumentError, "MagicuiScrollBasedVelocity base_velocity: must be greater than 0" unless base_velocity.to_f.positive?
                     raise ArgumentError, "MagicuiScrollBasedVelocity direction: must be 1 or -1" unless DIRECTIONS.include?(direction)

                     row_specs << { base_velocity: base_velocity.to_f, direction:, scroll_reactivity:, repeat:, label:, block: }
                     nil
                   }

      option :pause_label, :string, doc: "The pause button's accessible name; defaults to \"Pause animation\"."
      option :play_label, :string, doc: "The same button's name while paused; defaults to \"Play animation\"."

      part "magicui-scroll-based-velocity", "The root, holding the rows and the pause button; set the type size here",
           states: { "data-paused" => "the pause button holds every row still" }
      part "magicui-scroll-based-velocity-row", "One row, a poetry_marquee (its marquee parts are inside)",
           states: { "data-scroll-reactivity" => "\"false\" when the row ignores the scroll" }
      part "magicui-scroll-based-velocity-toggle", "The pause and play button under the rows"

      # Enforces at least one row.
      # @api private
      def before_render
        raise ArgumentError, "MagicuiScrollBasedVelocity requires at least one with_row" unless rows?
      end

      def call
        element_tag(:div, **root_attributes) do
          safe_join(row_specs.map { row(_1) } + [ toggle ])
        end
      end

      private

      def row_specs
        @row_specs ||= []
      end

      # One row: the marquee runs one copy's width in 100 / base_velocity
      # seconds, as the original's base_velocity% of its width per second.
      # The marquee takes whole seconds, so the rest of the exact speed
      # rides along as the controller's base rate.
      def row(spec)
        exact = 100.0 / spec[:base_velocity]
        seconds = exact.round.clamp(1, 600)
        marquee = Poetry::Motion::Marquee::Component.new(
          direction: spec[:direction] == -1 ? :right : :left, duration: seconds, repeat: spec[:repeat],
          label: spec[:label], pausable: false, class: css(:marquee)
        )
        attrs = element_attributes(:row, { "data-base-rate" => format("%g", (seconds / exact).round(4)),
                                           "data-scroll-reactivity" => spec[:scroll_reactivity].to_s })
        tag.div(**attrs) { render(marquee.with_content(capture(&spec[:block]))) }
      end

      # The one pause control for every row; the rows' own are left off.
      def toggle
        pause = pause_label.presence || t("community.magicui_scroll_based_velocity.pause", default: "Pause animation")
        play = play_label.presence || t("community.magicui_scroll_based_velocity.play", default: "Play animation")
        button = Poetry::Ui::Button::Component.new(variant: :ghost, size: :"icon-sm", label: pause, class: css(:toggle),
                                                   "aria-pressed": "false", "data-pause-label": pause, "data-play-label": play,
                                                   **stimulus_attributes_for(:toggle))
        render(button) do
          safe_join([ render(Poetry::Ui::Icon::Component.new(name: :pause, class: css(:pause_icon))),
                      render(Poetry::Ui::Icon::Component.new(name: :play, class: css(:play_icon))) ])
        end
      end
    end
  end
end
