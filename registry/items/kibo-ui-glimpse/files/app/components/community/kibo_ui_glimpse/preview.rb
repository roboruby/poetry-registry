# frozen_string_literal: true

module Community
  module KiboUiGlimpse
    class Preview < Poetry::Core::Preview::Base
      REPOSITORY = {
        href: "https://github.com/haydenbleasel/ultracite",
        title: "GitHub - haydenbleasel/ultracite: The linter and formatter for agentic development.",
        description: "The linter and formatter for agentic development. Contribute to haydenbleasel/ultracite " \
                     "development by creating an account on GitHub.",
        image: "https://opengraph.githubassets.com/f364626dfc37c9f7ad1c5a60e0640b928f40c2a4359181ebcd9065ebf7082df5/" \
               "haydenbleasel/ultracite"
      }.freeze

      def default
        render_component(**REPOSITORY, open: true) { "Kibo UI" }
      end

      def custom
        render_component(**REPOSITORY, open: true, content_class: "bg-secondary", image_class: "shadow-lg",
                                       title_class: "line-clamp-2 text-lg") { "Kibo UI" }
      end
    end
  end
end
