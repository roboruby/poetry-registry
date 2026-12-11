# frozen_string_literal: true

module Community
  module CultUiSecurityCheckpoint
    class Preview < Poetry::Core::Preview::Base
      def default = render_component
      def words = render_component(title: "Acme", subtitle: "Human check", message: "One moment while we look at your connection.")
      def three_lines = render_component(lines: %i[blue red blue])
    end
  end
end
