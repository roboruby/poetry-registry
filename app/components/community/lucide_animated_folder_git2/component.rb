# frozen_string_literal: true

module Community
  module LucideAnimatedFolderGit2
    # Lucide's folder-git-2 icon whose branch node, line and end node redraw in sequence while hovered.
    # Hovered, the branch node, the curved branch line and the end node redraw one after another and fade in. The server renders the icon at rest; the motion is CSS
    # keyframes from this item's stylesheet and holds still under reduced
    # motion.
    #
    # Adapted from lucide-animated/folder-git-2 (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons. The original drives the
    # paths with motion/react variants.
    #
    # @example On its own hover
    #   <%= lucide_animated_folder_git_2 %>
    # @example Driven by the button around it
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_folder_git_2(size: 16, trigger: :host) %> Create branch
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_folder_git_2

      TRIGGERS = %i[self host].freeze

      AGENT_RULES = [
        "A decorative icon: it is aria-hidden, so the link or button around it carries the words.",
        "trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host " \
        "element is hovered or focused; data-animate=\"true\" set by a script starts it."
      ].freeze

      option :size, :integer, default: 28, doc: "Width and height in pixels."
      option :stroke_width, :float, default: 2, doc: "The stroke width in the 24-unit viewBox."
      option :trigger, :symbol, default: :self,
                                doc: "What starts the animation: :self its own hover, :host the nearest " \
                                     "data-lucide-animated-host element's hover or focus."

      validates :trigger, inclusion: { in: TRIGGERS }

      part "lucide-animated-folder-git2", "The inline root holding the icon"
      part "lucide-animated-folder-git2-start", "The branch's start node: redraws and fades in"
      part "lucide-animated-folder-git2-branch", "The branch line: redraws from its end and fades in"
      part "lucide-animated-folder-git2-end", "The branch's end node: redraws and fades in"

      # The stroke width as the SVG attribute: 2, not 2.0.
      def stroke_width_attribute
        width = stroke_width.to_f
        width == width.round ? width.round : width
      end

      # The root: which trigger starts the animation.
      def root_attributes
        super("data-trigger" => trigger)
      end
    end
  end
end
