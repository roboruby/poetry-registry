# frozen_string_literal: true

module Community
  module ManifestPostList
    # Blog posts in one of four layouts, each built from manifest_post_card.
    # list stacks the first three as horizontal cards on a card panel; grid
    # lays the first four out as compact text-only cards; carousel slides
    # compact cards one, two or three to a view with dots and arrows;
    # fullwidth shows every post as a default card in two to four columns.
    #
    # Adapted from manifest/post-list (MIT, Copyright (c) 2026 MNFST, Inc),
    # https://github.com/mnfst/manifest.
    #
    # @example Three posts as a list
    #   <%= manifest_post_list(posts: posts.map { { title: _1.title, excerpt: _1.summary, category: _1.category,
    #         published_at: _1.published_on, cover_image: _1.cover_url, url: post_path(_1) } }) %>
    # @example A carousel
    #   <%= manifest_post_list(posts: posts, variant: :carousel) %>
    class Component < Poetry::Core::Component
      helper :manifest_post_list

      VARIANTS = %i[list grid carousel fullwidth].freeze
      COLUMNS = [ 2, 3, 4 ].freeze

      AGENT_RULES = [
        "Each post is manifest_post_card's post hash: title, excerpt, cover_image, author ({ name:, avatar: }), published_at, read_time, tags, category, url.",
        "list shows the first three posts, grid the first four; carousel and fullwidth show them all.",
        "columns: is 2, 3 or 4 and applies to grid (4 reads as 3, as in the original) and fullwidth."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--manifest-post-list" do
            register
            value :variant, from: :variant_value
            action :reapply, on: :"turbo:morph-element"
          end
        end
      end

      option :posts, ActiveModel::Type::Value.new, default: [].freeze, doc: "The posts: manifest_post_card post hashes."
      option :variant, :symbol, default: :list, doc: "list, grid, carousel or fullwidth."
      option :columns, :integer, default: 2, doc: "Grid and fullwidth columns: 2, 3 or 4."
      option :show_author, :boolean, default: true, doc: "Show the author on each card."
      option :show_category, :boolean, default: true, doc: "Show the category on each card."

      validates :variant, inclusion: { in: VARIANTS }
      validates :columns, inclusion: { in: COLUMNS }

      part "manifest-post-list", "The root, laid out by variant"
      part "manifest-post-list-track", "The carousel's sliding row of cards"
      part "manifest-post-list-dot", "A carousel dot (a button); data-active on the current slide"

      private

      CTL = "community--manifest-post-list"

      def variant_value = variant.to_s

      def variant_root_attributes
        attributes = root_attributes.transform_keys(&:to_s)
        attributes["class"] = class_names(css(variant), attributes["class"])
        attributes
      end

      def items = Array(posts)

      def shown
        case variant
        when :list then items.first(3)
        when :grid then items.first(4)
        else items
        end
      end

      def grid_columns = css(columns == 2 ? :grid_two : :grid_three)

      def fullwidth_columns = css(:"fullwidth_#{columns}")

      def card(post, card_variant, **extra)
        render Community::ManifestPostCard::Component.new(post:, variant: card_variant, show_author:, show_category:, **extra)
      end

      def label(key, default) = t("community.manifest_post_list.#{key}", default:)
    end
  end
end
