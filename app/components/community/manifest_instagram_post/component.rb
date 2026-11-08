# frozen_string_literal: true

module Community
  module ManifestInstagramPost
    # An Instagram-style post in a bordered card: the author with a story-ring
    # avatar and a verified badge, a menu (report, unfollow, copy link, embed),
    # a square photo, like, comment, share and save icons, the likes, the
    # caption under the author and the age of the post. Parts left out are
    # left off; with no author, image or caption nothing renders.
    #
    # Adapted from manifest's instagram-post (MIT, Copyright (c) 2026 MNFST, Inc),
    # https://github.com/mnfst/manifest-ui.
    #
    # @example A post
    #   <%= manifest_instagram_post(author: "manifest.ui", avatar: "M", image: url, likes: "2,847", caption: "Hello", time: "2h", verified: true) %>
    class Component < Poetry::Core::Component
      helper :manifest_instagram_post

      AGENT_RULES = [
        "likes: and time: are shown as given; format them before passing (\"2,847\", \"2h\").",
        "avatar: is one letter, or an image address (http, https or a path)."
      ].freeze

      option :author, :string, doc: "The author's username."
      option :avatar, :string, doc: "A letter shown in the story ring, or an image address."
      option :image, :string, doc: "The photo's address."
      option :likes, :string, doc: "The formatted like count, like 2,847."
      option :caption, :string, doc: "The caption."
      option :time, :string, doc: "How long ago it was posted, like 2h."
      option :verified, :boolean, default: false, doc: "Shows the verified badge."

      part "manifest-instagram-post", "The bordered card"
      part "manifest-instagram-post-header", "The author row: avatar, name, badge and menu"
      part "manifest-instagram-post-media", "The square photo"
      part "manifest-instagram-post-actions", "The like, comment, share and save icons"

      MENU = [
        [ :flag, "Report" ], [ :"user-minus", "Unfollow" ], :separator, [ :link, "Copy link" ], [ :code, "Embed" ]
      ].freeze

      private

      def render? = author.present? || image.present? || caption.present?

      def header? = author.present? || avatar.present?

      def footer? = likes.present? || caption.present? || time.present?

      def avatar_image? = avatar.to_s.match?(%r{\A(https?://|/)})
    end
  end
end
