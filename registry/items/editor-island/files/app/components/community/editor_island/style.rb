# frozen_string_literal: true

module Community
  module EditorIsland
    # Style dictionary for the editor island: a bordered box the shell and
    # the mounted editor share, a toolbar row, and room for the content.
    class Style < Poetry::Core::Style
      base "relative w-full rounded-xl border bg-card p-3 text-sm"

      element :shell, "grid gap-2"
      element :toolbar, "flex items-center gap-2"
      element :content, "min-h-24"
    end
  end
end
