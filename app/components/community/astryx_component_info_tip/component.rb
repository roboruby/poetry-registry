# frozen_string_literal: true

module Community
  module AstryxComponentInfoTip
    # A small round "i" button that reveals help about the label, value or
    # metric beside it. Hovering it or giving it keyboard focus shows the
    # help as a preview; a click, a tap, Enter or Space pins it open, and
    # the button reports aria-expanded="true" while it is pinned, so the
    # help stays when the pointer leaves. A second press, Escape, a press
    # outside or focus moving away closes it. A screen reader hears the
    # help once when it pins.
    #
    # The help is Poetry's tooltip, worn in the astryx-component-tooltip
    # restyle above the button with a 4px gap, and the icon is Poetry's info
    # icon in the astryx-component-icon restyle. The button names itself
    # with label: and holds no text.
    #
    # Adapted from Astryx's InfoTip (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx,
    # packages/core/src/InfoTip/InfoTip.tsx at v0.7.22.
    #
    # @example Beside a metric's label
    #   <div class="flex items-center gap-1">
    #     <span class="text-sm font-medium text-muted-foreground">Rolling average</span>
    #     <%= astryx_component_info_tip(label: "About this metric") { "30-day rolling average, recomputed nightly." } %>
    #   </div>
    class Component < Poetry::Core::Component
      helper :astryx_component_info_tip

      SIZES = %i[xsm sm md lg].freeze

      AGENT_RULES = [
        "The block is the help: short, plain text, never a link or a button (use a popover for those).",
        "label: names the button; give each info tip on a page its own (\"About retention\"), the default is \"More information\".",
        "Place it right after the label or value it explains, in a row with gap-1 and items-center."
      ].freeze

      requires_content "the help: short, plain, non-interactive text"

      use_stimulus do
        on :root do
          controller :"community--astryx-component-info-tip" do
            register
            action :sync, on: :"poetry:state-change"
            action :keep_own_press, on: :"poetry--core--dismissable:interact-outside"
            action :morphed, on: :"turbo:morph-element"
          end
        end
        # Written ahead of the tooltip's own trigger actions, so a press on
        # the button while its help shows keeps the help, the click is the
        # pin's alone, and a pinned bubble ignores the pointer leaving and
        # focus leaving for no element.
        on :trigger do
          controller :"community--astryx-component-info-tip" do
            target :trigger
            action :move, on: :pointermove
            action :leave, on: :pointerleave
            action :press, on: :pointerdown
            action :toggle, on: :click
            action :blur, on: :blur
          end
        end
      end

      option :label, :string, doc: "The button's accessible name; the translated \"More information\" when blank."
      option :size, :symbol, default: :sm, doc: "The icon's size: xsm, sm, md or lg (12, 16, 20 or 24px)."

      validates :size, inclusion: { in: SIZES }

      part "astryx-component-info-tip", "The tooltip's root, an inline box round the button and its help",
           states: { "data-popup-open" => "on the button (Poetry's tooltip-trigger slot) while the help shows" }

      # Raises without the help.
      # @api private
      def before_render
        ensure_content!
      end

      # Poetry's tooltip as the root: the button is its trigger and the
      # block its bubble.
      # @api private
      def call
        render(Poetry::Ui::Tooltip::Component.new(**tooltip_options)) do |tooltip|
          tooltip.with_trigger(compose: true) { |wiring| trigger(wiring) }
          content
        end
      end

      private

      # The original's tooltip: above the button, 4px away, after a 200ms
      # rest, in the tooltip restyle. The root takes this component's
      # identity, slot, classes and wiring, and the host's attributes.
      def tooltip_options
        attrs = root_attributes.except("data-component").transform_keys(&:to_sym)
        options = { side: :top, side_offset: 4, delay_duration: 200, content_class: css(:bubble),
                    identity: self.class.component_title, **attrs }
        stable_key ? options.merge(key: stable_key) : options
      end

      # The round button: this controller's actions first, then the
      # tooltip's wiring (its id, slot, anchor and handlers).
      def trigger(wiring)
        own = { type: "button", class: css(:trigger), "aria-label": label.presence || default_label,
                "aria-expanded": "false", **stimulus_attributes_for(:trigger) }
        attrs = Poetry::Core::HTML::Attributes.merged(own, wiring).symbolize_keys
        icon = render(Poetry::Ui::Icon::Component.new(name: :info, class: "astryx-component-icon-#{size}"))
        element_tag(:button, icon, **attrs)
      end

      def default_label = t("community.astryx_component_info_tip.label", default: "More information")
    end
  end
end
