# frozen_string_literal: true

module Community
  module LiquidGlassDialog
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component do |dialog|
          dialog.with_trigger { "Archive" }
          dialog.with_title { "Archive this board?" }
          dialog.with_description { "It leaves the sidebar. You can bring it back from Settings." }
          dialog.with_close { "Cancel" }
          dialog.with_close(variant: :solid, value: "archive") { "Archive" }
        end
      end

      def alert
        render_component(alert: true) do |dialog|
          dialog.with_trigger(icon: :trash, icon_position: :start) { "Delete" }
          dialog.with_title { "Delete this board?" }
          dialog.with_description { "Its cards go with it. You can't undo this." }
          dialog.with_close { "Cancel" }
          dialog.with_close(variant: :solid, value: "confirm") { "Delete" }
        end
      end

      def three_answers
        render_component(alert: false, dismissible: false) do |dialog|
          dialog.with_trigger { "Close Draft" }
          dialog.with_title { "Save the changes to “Spring launch”?" }
          dialog.with_description { "If you don’t, they will be lost." }
          dialog.with_close { "Cancel" }
          dialog.with_close(variant: :destructive, value: "discard") { "Don’t Save" }
          dialog.with_close(variant: :solid, value: "save") { "Save" }
        end
      end
    end
  end
end
