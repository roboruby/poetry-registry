# frozen_string_literal: true

module Community
  module CultUiFileIcons
    class Preview < Poetry::Core::Preview::Base
      def github = render_component(name: :github, class: "size-6")
      def language = render_component(language: "tsx")
      def labelled = render_component(name: :npm, label: "npm", class: "size-6")
    end
  end
end
