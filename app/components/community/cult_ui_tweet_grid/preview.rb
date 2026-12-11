# frozen_string_literal: true

module Community
  module CultUiTweetGrid
    class Preview < Poetry::Core::Preview::Base
      IDS = %w[1742983975340327184 1743049700583116812 1754067409366073443 1753968111059861648].freeze

      def default = render_component(tweets: IDS)
      def two_columns = render_component(tweets: IDS, columns: 2, spacing: :lg)
      def single_column = render_component(tweets: IDS, columns: 1, spacing: :sm)
    end
  end
end
