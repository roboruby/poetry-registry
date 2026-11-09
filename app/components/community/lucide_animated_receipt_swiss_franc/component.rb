# frozen_string_literal: true

module Community
  module LucideAnimatedReceiptSwissFranc
    # The Lucide receipt-swiss-franc icon, animated: the franc glyph draws on
    # stroke by stroke while the receipt outline stays put. It renders at
    # rest and animates with CSS on hover or keyboard focus, or while a host
    # element marked data-lucide-animated-host is hovered or focused
    # (trigger: :host), or while a script sets data-animate="true".
    # Decorative: hidden from assistive technology, so the link or button
    # around it carries the label.
    #
    # Adapted from lucide-animated/receipt-swiss-franc (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons.
    #
    # @example In a button that runs it on hover and focus
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_receipt_swiss_franc(size: 20, trigger: :host) %> Pay in francs
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_receipt_swiss_franc

      AGENT_RULES = [
        "The icon is decorative: label the link or button around it.",
        "trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused."
      ].freeze

      option :size, :integer, default: 28, doc: "Width and height in px."
      option :stroke_width, :float, default: 2.0, doc: "The stroke width in viewBox units."
      option :trigger, :symbol, default: :self,
                                doc: ":self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused."

      part "lucide-animated-receipt-swiss-franc", "The inline root holding the svg"
    part "lucide-animated-receipt-swiss-franc-bar-11", "The bar 11 stroke, which draws on half a second later"
    part "lucide-animated-receipt-swiss-franc-stroke", "The stroke stroke, which draws on at once"
    part "lucide-animated-receipt-swiss-franc-bar-15", "The bar 15 stroke, which draws on half a second later"

      private

      def root_attributes
        super("data-slot" => "lucide-animated-receipt-swiss-franc", "data-trigger" => trigger_name)
      end

      def trigger_name = trigger.to_s == "host" ? "host" : "self"

      def stroke = stroke_width % 1 == 0 ? stroke_width.to_i : stroke_width
    end
  end
end
