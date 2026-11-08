# frozen_string_literal: true

module Community
  module AssistantUiTooltipIconButton
    # A small ghost icon button that names itself in a tooltip. The
    # tooltip's text is the button's accessible name and the bubble that
    # opens at once on hover and on keyboard focus, below the button
    # unless side: says otherwise; the button presses in a little while
    # held. Chat surfaces use it for copy, retry, edit, the branch arrows,
    # attach and send.
    #
    # Adapted from assistant-ui's tooltip-icon-button (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A copy action under a reply
    #   <%= assistant_ui_tooltip_icon_button(tooltip: "Copy", data: { action: "clipboard#copy" }) do %>
    #     <%= poetry_icon(name: :copy) %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_tooltip_icon_button

      SIDES = %i[top right bottom left].freeze

      AGENT_RULES = [
        "tooltip: is the action's short name (Copy, Refresh, Send message): it names the button and fills the bubble.",
        "The block is the icon alone, a poetry_icon. class:, data and aria attributes land on the button, " \
        "and a data-action there joins the tooltip's own wiring."
      ].freeze

      requires_content "the icon, such as a poetry_icon"

      option :tooltip, :string, required: true, doc: "The action's name: the button's accessible name and the bubble's text."
      option :side, :symbol, default: :bottom, doc: "Where the bubble opens: top, right, bottom or left."
      option :variant, :symbol, default: :ghost, doc: "The Button variant."
      option :type, :symbol, default: :button, doc: "The native button type: button, submit or reset."
      option :disabled, :boolean, default: false, doc: "Disables the button."
      option :href, :string, doc: "A link target; the button renders as a link."

      validates :side, inclusion: { in: SIDES }

      part "assistant-ui-tooltip-icon-button", "The tooltip's root around the button and its bubble, with no box of its own"

      # Raises without an icon.
      # @api private
      def before_render
        ensure_content!
      end

      # The Poetry tooltip, opening without delay, around a Poetry button.
      # @api private
      def call
        icon = content
        render(Poetry::Ui::Tooltip::Component.new(**tooltip_options)) do |tip|
          tip.with_trigger(compose: true) do |wiring|
            render(Poetry::Ui::Button::Component.new(**button_options(wiring))) { icon }
          end
          tooltip
        end
      end

      private

      # The tooltip root wears this component's name; delay 0 as the
      # original's own provider sets it, whatever provider is around.
      def tooltip_options
        options = { side:, delay_duration: 0, identity: self.class.component_title,
                    class: css(:tooltip), data: { slot: root_slot } }
        stable_key ? options.merge(key: stable_key) : options
      end

      # The caller's attributes first, the tooltip's wiring over them: its
      # trigger id and slot stay, and Stimulus tokens concatenate.
      def button_options(wiring)
        { variant:, size: :icon, type:, disabled:, href:, label: tooltip }.compact
          .merge(Poetry::Core::HTML::Attributes.merged(html_attributes, wiring).symbolize_keys)
      end
    end
  end
end
