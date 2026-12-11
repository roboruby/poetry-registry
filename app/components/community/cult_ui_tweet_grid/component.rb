# frozen_string_literal: true

module Community
  module CultUiTweetGrid
    # A masonry-style grid of tweet cards laid out with CSS columns: cards
    # fill the first column from the top, then the next. Each id in tweets:
    # becomes a placeholder card that shows the id; no tweet is fetched.
    # The column count steps in at a breakpoint (2 columns from sm, 3 from
    # md, 4 from lg, 5 from xl), and spacing: sets the gap under each card.
    #
    # Adapted from cult-ui's tweet-grid (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example Three columns of placeholder cards
    #   <%= cult_ui_tweet_grid(tweets: %w[1742983975340327184 1743049700583116812]) %>
    # @example Two columns with wide spacing
    #   <%= cult_ui_tweet_grid(tweets: %w[1742983975340327184 1743049700583116812], columns: 2, spacing: :lg) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_tweet_grid

      # The column counts the grid supports.
      COLUMNS = [ 1, 2, 3, 4, 5 ].freeze
      # The gaps under a card.
      SPACINGS = %i[sm md lg].freeze

      AGENT_RULES = [
        "The cards are placeholders that print the tweet id; the component never loads a tweet."
      ].freeze

      option :tweets, ActiveModel::Type::Value.new, default: [].freeze, doc: "The tweet ids, one placeholder card each, in reading order down the columns."
      option :columns, :integer, default: 3, doc: "How many columns at the widest: 1 to 5, each stepping in at its own breakpoint."
      option :spacing, :symbol, default: :md, doc: "The gap under each card: :sm, :md or :lg."

      validates :columns, inclusion: { in: COLUMNS }
      validates :spacing, inclusion: { in: SPACINGS }

      part "cult-ui-tweet-grid", "The grid; class: and other attributes land here",
           states: { "data-columns" => { condition: "always - the column count", values: COLUMNS.map(&:to_s) } }
      part "cult-ui-tweet-grid-item", "One card's cell, kept whole inside its column"
      part "cult-ui-tweet-grid-card", "The placeholder card"
      part "cult-ui-tweet-grid-avatar", "The round avatar with its initial"

      # The root's attributes: the column count over the core default.
      def root_attributes
        super("data-columns" => columns)
      end

      # The ids as strings.
      def ids
        Array(tweets).map(&:to_s)
      end
    end
  end
end
