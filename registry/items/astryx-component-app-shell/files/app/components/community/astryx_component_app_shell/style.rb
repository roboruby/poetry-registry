# frozen_string_literal: true

module Community
  module AstryxComponentAppShell
    # The shell's classes: its scope class, which the item's stylesheet
    # reads for the variant's paint, the phone form and the drawer, and
    # main's padding step. The step classes are written out whole so the
    # stylesheet build finds every one.
    class Style < Poetry::Core::Style
      base "astryx-component-app-shell"

      element :toggle, "astryx-component-app-shell-toggle"

      # Each spacing step's padding on main.
      PADDING = {
        0 => "p-0",
        0.5 => "p-0.5",
        1 => "p-1",
        1.5 => "p-1.5",
        2 => "p-2",
        3 => "p-3",
        4 => "p-4",
        5 => "p-5",
        6 => "p-6",
        8 => "p-8",
        10 => "p-10"
      }.freeze
    end
  end
end
