# frozen_string_literal: true

module Community
  module CultUiNeumorphButton
    # A soft, raised button in one of four colours: a solid face with a
    # darker line along its bottom edge and a glow under it in the face's
    # own hue. Hovering lightens the face, deepens the line and the glow
    # and grows the button to 1.02 on an underdamped spring; pressing
    # shrinks it to 0.98. Disabled, it is paler, flat and half opaque;
    # loading: disables it, shows a spinner before the label and dims the
    # label. It is Poetry's button, so href: makes it a link. The colours
    # are the item's own, the same in light and dark; the motion is CSS,
    # and under reduced motion the button does not grow or shrink.
    #
    # Adapted from cult-ui's neumorph-button (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example The four intents
    #   <%= cult_ui_neumorph_button { "Default" } %>
    #   <%= cult_ui_neumorph_button(intent: :primary) { "Primary" } %>
    #   <%= cult_ui_neumorph_button(intent: :secondary) { "Secondary" } %>
    #   <%= cult_ui_neumorph_button(intent: :danger) { "Danger" } %>
    # @example A large submit button across its form
    #   <%= cult_ui_neumorph_button(intent: :primary, size: :large, full_width: true, type: :submit) { "Create account" } %>
    # @example While the server works
    #   <%= cult_ui_neumorph_button(intent: :primary, loading: true) { "Saving..." } %>
    class Component < Poetry::Core::Component
      helper :cult_ui_neumorph_button

      INTENTS = %i[default primary secondary danger].freeze
      SIZES = %i[small medium large].freeze
      TYPES = %i[button submit reset].freeze
      # Poetry's button size named like each of the item's sizes.
      BUTTON_SIZES = { small: :sm, medium: :default, large: :lg }.freeze

      AGENT_RULES = [
        "The visible text is the content block: cult_ui_neumorph_button(intent: :primary) { \"Save\" }.",
        "Show a pending action with loading: true, set by the server; never a disabled button with a hand-made spinner.",
        "Navigation passes href: (a real link); a form's submit passes type: :submit. Never inline JavaScript."
      ].freeze

      style :intent, default: :default, required: true, variants: INTENTS,
                     doc: "The colour: :default (dark brown), :primary (blue), :secondary (white) or :danger (red)."
      style :size, default: :medium, required: true, variants: SIZES,
                   doc: ":small (36px), :medium (44px, upper case) or :large (56px)."

      option :full_width, :boolean, default: false, doc: "Spans the width of its container."
      option :loading, :boolean, default: false,
                                 doc: "Pending: disabled and aria-busy, a spinner before the label, the label dimmed."
      option :disabled, :boolean, default: false, doc: "Disables the button: paler, flat and half opaque."
      option :type, :symbol, default: :button, doc: "The native button type; ignored when the button is a link."
      option :href, :string, doc: "The link target; renders an <a> in place of the <button>."

      validates :type, inclusion: { in: TYPES }

      part "cult-ui-neumorph-button", "The button (or link): Poetry's, wearing the face, the edge, the glow and the motion",
           states: {
             "data-intent" => { condition: "always - intent:", values: INTENTS.map(&:to_s) },
             "data-full-width" => { condition: "full_width: is set" },
             "data-loading" => { condition: "loading: is set (aria-busy rides along)" }
           }
      part "cult-ui-neumorph-button-label", "The label: the content block, dimmed while loading"

      # The root: the intent the stylesheet's palette keys on, and the full
      # width flag. Every keyword the caller passed rides along.
      def root_attributes
        super({ "data-intent" => intent.to_s, "data-full-width" => ("true" if full_width) }.compact)
      end

      private

      # Poetry's button rendered as this item's root: its slot, its classes
      # and the caller's attributes, and this item's name through the
      # identity: seam. The ghost variant brings the least of Poetry's own
      # look; every colour, shadow and size is this item's.
      def button_options
        root_attributes.except("data-component").symbolize_keys.merge(
          identity: self.class.component_title, variant: :ghost, size: BUTTON_SIZES.fetch(size),
          type: type, href: href.presence, disabled: disabled, loading: loading
        )
      end
    end
  end
end
