# frozen_string_literal: true

module Community
  module MotionPrimitivesToolbarDynamic
    # A small toolbar that widens in place: a disabled profile button and a
    # search button, which open into a back button and a search field.
    # Outside clicks and Back fold it away again. The server renders the
    # folded toolbar; the controller opens it and CSS animates the width.
    #
    # Adapted from motion-primitives/toolbar-dynamic (MIT, Copyright (c) 2024
    # ibelick), https://github.com/ibelick/motion-primitives.
    #
    # @example
    #   <%= motion_primitives_toolbar_dynamic(placeholder: "Search notes") %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_toolbar_dynamic

      use_stimulus do
        on :root do
          controller :"community--motion-primitives-toolbar-dynamic" do
            register
          end
        end
        on :search do
          controller :"community--motion-primitives-toolbar-dynamic" do
            target :search
            action :open, on: :click
          end
        end
        on :back do
          controller :"community--motion-primitives-toolbar-dynamic" do
            action :close, on: :click
          end
        end
        on :input do
          controller :"community--motion-primitives-toolbar-dynamic" do
            target :input
          end
        end
        on :folded do
          controller :"community--motion-primitives-toolbar-dynamic" do
            target :folded
          end
        end
        on :unfolded do
          controller :"community--motion-primitives-toolbar-dynamic" do
            target :unfolded
          end
        end
      end

      option :placeholder, :string, default: "Search notes", doc: "The search field's placeholder, also the search button's name."
      option :open, :boolean, default: false, doc: "Renders the toolbar already open."

      part "motion-primitives-toolbar-dynamic", "The toolbar root; data-open is set while it is open"
      part "motion-primitives-toolbar-dynamic-bar", "The bordered bar that changes width"
      part "motion-primitives-toolbar-dynamic-folded", "The profile and search buttons"
      part "motion-primitives-toolbar-dynamic-unfolded", "The back button and the search field"
    end
  end
end
