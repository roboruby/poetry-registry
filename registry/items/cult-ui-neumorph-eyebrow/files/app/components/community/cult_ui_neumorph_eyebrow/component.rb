# frozen_string_literal: true

module Community
  module CultUiNeumorphEyebrow
    # A small raised pill for a line of text above a heading: a pale fill, a
    # fine border, a darker line along the bottom edge and a soft glow all
    # round, in one of three colours. The colours are the item's own, the
    # same in light and dark. It sizes to its text (fit-content, 24px high)
    # and keeps an 8px margin under it.
    #
    # Adapted from cult-ui's neumorph-eyebrow (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example The three intents
    #   <%= cult_ui_neumorph_eyebrow { "A milestone in scraping" } %>
    #   <%= cult_ui_neumorph_eyebrow(intent: :primary) { "Primary variant" } %>
    #   <%= cult_ui_neumorph_eyebrow(intent: :secondary) { "Secondary variant" } %>
    class Component < Poetry::Core::Component
      helper :cult_ui_neumorph_eyebrow

      requires_content "the eyebrow's text"

      INTENTS = %i[default primary secondary].freeze

      AGENT_RULES = [
        "The text is the content block: cult_ui_neumorph_eyebrow(intent: :primary) { \"New\" }.",
        "It is a plain div; centre it in a column with flex flex-col items-center, or let it sit at the start of a block."
      ].freeze

      style :intent, default: :default, required: true, variants: INTENTS,
                     doc: "The colour: :default (warm grey), :primary (blue) or :secondary (green)."

      part "cult-ui-neumorph-eyebrow", "The pill",
           states: { "data-intent" => { condition: "always - intent:", values: INTENTS.map(&:to_s) } }

      def root_attributes
        super("data-intent" => intent.to_s)
      end
    end
  end
end
