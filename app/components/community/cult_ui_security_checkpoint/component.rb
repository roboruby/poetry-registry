# frozen_string_literal: true

module Community
  module CultUiSecurityCheckpoint
    # A browser check card over rows of light: a 300px card with a title, a
    # subtitle and a message, centred in a 444 by 200 box. Blue lines run the
    # full width behind the card; red lines stop at the card's left edge, each
    # ending in a glowing dot. The lines draw themselves in one after another
    # while the card fades in and settles; reduced motion shows the finished
    # picture. Everything is drawn by the server in CSS: the card's left edge
    # is the box's middle less half the card's width, so nothing is measured
    # in the browser.
    #
    # Adapted from cult-ui's security-checkpoint (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example The checkpoint with its own words and three lines
    #   <%= cult_ui_security_checkpoint(title: "Acme", subtitle: "Human check", lines: [ :blue, :red, :blue ]) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_security_checkpoint

      # The original's six lines, blue first, alternating.
      DEFAULT_LINES = %i[blue red blue red blue red].freeze
      COLORS = %i[blue red].freeze

      AGENT_RULES = [
        "lines: is an array of :blue and :red, one per row from top to bottom; a blue row runs the full width, a red row stops at the card.",
        "The blue and red of the lines, the red dots and the card's accent bar are the item's own colours; the rest follows the theme."
      ].freeze

      option :title, :string, default: "Vercel", doc: "The bold name at the start of the card's heading."
      option :subtitle, :string, default: "Security Checkpoint", doc: "The words after the title."
      option :message, :string, default: "To ensure a smooth and safe experience, we're taking a few moments to verify your browser.",
                              doc: "The sentence under the heading."
      option :lines, ActiveModel::Type::Value.new, default: DEFAULT_LINES,
                                                   doc: "The rows from top to bottom: an array of :blue and :red."

      part "cult-ui-security-checkpoint", "The 444 by 200 box that holds the lines and the card"
      part "cult-ui-security-checkpoint-blue-lines", "The layer of blue rows, each running the full width under the card"
      part "cult-ui-security-checkpoint-blue-row", "One row of the blue layer; a red position leaves it empty"
      part "cult-ui-security-checkpoint-blue-fill", "A blue line"
      part "cult-ui-security-checkpoint-red-lines", "The layer of red rows, each ending at the card's left edge"
      part "cult-ui-security-checkpoint-red-row", "One row of the red layer; a blue position leaves it empty"
      part "cult-ui-security-checkpoint-red-fill", "A red line"
      part "cult-ui-security-checkpoint-glow", "The soft light round the end of a red line"
      part "cult-ui-security-checkpoint-dot", "The dot at the end of a red line"
      part "cult-ui-security-checkpoint-card", "The 300px card"
      part "cult-ui-security-checkpoint-header", "The card's heading row"
      part "cult-ui-security-checkpoint-accent", "The blue bar before the heading"
      part "cult-ui-security-checkpoint-title", "The heading: the title in bold and the subtitle"
      part "cult-ui-security-checkpoint-dots", "The three dots at the heading's end"
      part "cult-ui-security-checkpoint-message", "The message, set off by a line on its left"

      # The rows as :blue or :red; anything else counts as blue.
      #
      # @return [Array<Symbol>]
      def line_colors
        Array(lines).map { |line| COLORS.include?(line.to_s.to_sym) ? line.to_s.to_sym : :blue }
      end
    end
  end
end
