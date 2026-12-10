# frozen_string_literal: true

module Community
  module CultUiExpandable
    class Preview < Poetry::Core::Preview::Base
      # The default sizes: 320 by 211, opening to 480 wide and its content's height.
      def default
        render_component(label: "Release notes") do |expandable|
          safe_join([
            expandable.card_header { tag.h3("Release 2.4", class: "text-lg font-semibold") },
            expandable.card_content do
              safe_join([
                tag.p("Shipped on Monday.", class: "text-muted-foreground text-sm"),
                expandable.region(preset: :slide_up) do
                  tag.p("Faster search, a new export and forty fixes.", class: "text-muted-foreground pt-2 text-sm")
                end
              ])
            end
          ])
        end
      end

      def expanded_on_hover
        render_component(expanded: true, expand_direction: :both, hover_to_expand: true, expand_delay: 200,
                         collapse_delay: 500, label: "Team",
                         collapsed_size: { width: 300, height: 180 }, expanded_size: { width: 420, height: 320 }) do |expandable|
          safe_join([
            expandable.card_header { tag.h3("Team", class: "text-lg font-semibold") },
            expandable.card_content do
              expandable.region(preset: :blur_sm, stagger: true, stagger_children: 0.2) do
                safe_join(%w[Alice Bob Charlie].map { |name| tag.p(name, class: "text-sm") })
              end
            end
          ])
        end
      end
    end
  end
end
