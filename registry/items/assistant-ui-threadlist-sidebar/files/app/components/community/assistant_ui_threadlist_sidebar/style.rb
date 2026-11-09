# frozen_string_literal: true

module Community
  module AssistantUiThreadlistSidebar
    # Style dictionary for the thread list sidebar: the root only fills its
    # row; Poetry's sidebar dictionary draws the column, its header, content,
    # footer and menu buttons, and the original's own spacing (mb-2 border-b,
    # px-2, border-t, the brand tile) sits in the template beside them.
    class Style < Poetry::Core::Style
      base "w-full min-w-0"
    end
  end
end
