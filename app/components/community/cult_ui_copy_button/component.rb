# frozen_string_literal: true

module Community
  module CultUiCopyButton
    # An icon button that copies a value to the clipboard. On a successful
    # copy the copy glyph shrinks and blurs away while a check grows in, the
    # button's name becomes "Copied to clipboard" and a polite live region
    # says "Copied"; two seconds later it returns to rest. :inline sits in
    # the flow beside text; :overlay pins it to the top right corner of a
    # positioned parent, such as a code panel.
    #
    # Adapted from cult-ui's copy-button (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example Beside an install command
    #   <%= cult_ui_copy_button(value: "gem install poetry-ui") %>
    # @example In the corner of a code panel
    #   <div class="relative">
    #     <%= poetry_code_block(code: snippet, language: "ruby", copy: false) %>
    #     <%= cult_ui_copy_button(value: snippet, layout: :overlay) %>
    #   </div>
    class Component < Poetry::Core::Component
      helper :cult_ui_copy_button

      LAYOUTS = %i[inline overlay].freeze
      SIZES = %i[icon icon-xs icon-sm icon-lg].freeze

      AGENT_RULES = [
        "value: is the exact text that lands on the clipboard.",
        "layout: :overlay needs a positioned parent (relative) and sits in its top right corner; :inline sits beside text."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-copy-button" do
            register
            value :text, from: :value
            value :label, from: :copy_label
            value :copied_label, from: :copied_label
            value :message, from: :copied_message
            action :copy, on: :click
          end
        end
        on :status do
          controller(:"community--cult-ui-copy-button") { target :status }
        end
      end

      option :value, :string, required: true, doc: "The text the button copies."
      option :variant, :symbol, default: :ghost, doc: "The Button variant: ghost, outline, secondary, default, destructive or link."
      option :size, :symbol, default: :icon, doc: "The Button icon size: icon, icon-xs, icon-sm or icon-lg."
      style :layout, default: :inline, variants: LAYOUTS,
                     doc: "inline sits in the flow beside text; overlay pins to the top right of a positioned parent."

      validates :variant, inclusion: { in: Poetry::Ui::Button::Component::VARIANTS }
      validates :size, inclusion: { in: SIZES }

      part "cult-ui-copy-button", "The Button itself - the controller rides here",
           states: { "data-copied" => { condition: "always - true for two seconds after a copy", values: %w[true false] } }
      part "cult-ui-copy-button-status", "The polite live region that says Copied"
      part "cult-ui-copy-button-icons", "The 16px box the copy and check glyphs stack in"
      part "cult-ui-copy-button-copy", "The copy glyph, shown at rest"
      part "cult-ui-copy-button-check", "The check glyph, shown after a copy"

      # The composed Button, wearing this component's root markup (Button keeps its own data-component).
      # @api private
      def button
        Poetry::Ui::Button::Component.new({ variant:, size:, label: copy_label, "data-copied" => "false" }.merge(root_attributes.except("data-component")))
      end

      private

      def copy_label = t("community.cult_ui_copy_button.copy", default: "Copy to clipboard")
      def copied_label = t("community.cult_ui_copy_button.copied", default: "Copied to clipboard")
      def copied_message = t("community.cult_ui_copy_button.message", default: "Copied")

      private :button
    end
  end
end
