# frozen_string_literal: true

module Community
  module MagicuiConfetti
    # Confetti for a moment worth celebrating. trigger: :load is the
    # original's Confetti: a box whose canvas fills it, bursting once over
    # its content when it renders. trigger: :click is its ConfettiButton:
    # the control in the block bursts confetti over the page when pressed.
    # The burst is Poetry's own confetti motion (the canvas-confetti
    # kernel), so the content renders finished on the server and reduced
    # motion bursts nothing. colors:, shapes:, scalar:, origin: and z_index:
    # are canvas-confetti's own options.
    #
    # Adapted from Magic UI's confetti (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example A burst over a heading
    #   <%= magicui_confetti(class: "h-96 rounded-lg border") do %>
    #     <span class="text-6xl font-semibold">Confetti</span>
    #   <% end %>
    # @example A button
    #   <%= magicui_confetti(trigger: :click) do %>
    #     <%= poetry_button { "Confetti 🎉" } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :magicui_confetti

      TRIGGERS = %i[load click].freeze

      AGENT_RULES = [
        "Confetti decorates a moment the user caused; say what happened in text beside it.",
        "trigger: :click wraps one real button; trigger: :load wraps the content the box shows."
      ].freeze

      requires_content "the content of the box, or the control that bursts"

      option :trigger, :symbol, default: :load, doc: "load bursts once inside the box; click bursts from the control."
      option :count, :integer, default: 50, doc: "How many pieces per burst."
      option :spread, :integer, default: 45, doc: "The burst's spread, in degrees."
      option :colors, :list, default: [], doc: "The pieces' colors, as hex; canvas-confetti's own when left out."
      option :shapes, :list, default: [], doc: "The pieces' shapes: square, circle, star; squares and circles when left out."
      option :scalar, :float, default: 1.0, doc: "How large the pieces are, 1 their usual size."
      option :origin, ActiveModel::Type::Value.new,
             doc: "Where a burst starts, { x:, y: } as fractions of the box (load) or of the page (click). Left out, the " \
                  "middle of the box or of the control, as the original's."
      option :z_index, :integer, doc: "The canvas's z-index."
      option :animate, :boolean, default: true, doc: "Turns the burst off; the content renders the same."

      validates :trigger, inclusion: { in: TRIGGERS }

      part "magicui-confetti", "The box the burst fills (load), or the wrapper around the control (click)",
           states: { "data-trigger" => { condition: "always - when it bursts", values: %w[load click] } }

      def before_render
        ensure_content!
      end

      def call
        confetti = Poetry::Motion::Confetti::Component.new(
          trigger:, count:, spread:, animate:, colors:, shapes:, scalar:, z_index:,
          origin: origin || (trigger == :load ? { x: 0.5, y: 0.5 } : :center), class: css(:"#{trigger}_effect")
        )
        tag.public_send(trigger == :load ? :div : :span, **box_attributes) { render(confetti) { content } }
      end

      private

      # The root's attributes, its trigger's classes beneath the caller's.
      def box_attributes
        attributes = root_attributes("data-trigger" => trigger.to_s)
        attributes.merge("class" => classnames(css(trigger), attributes["class"]))
      end
    end
  end
end
