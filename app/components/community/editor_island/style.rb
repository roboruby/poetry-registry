# frozen_string_literal: true

module Community
  module EditorIsland
    # Style dictionary for the editor island: the island's bordered box,
    # which the shell and the mounted editor share, a toolbar row, and room
    # for the content.
    class Style < Poetry::Core::Style
      base "w-full"

      element :island, "rounded-xl border bg-card p-3 text-sm"
      element :toolbar, "flex items-center gap-2 pb-2"
      element :content, "min-h-24"
    end
  end
end
