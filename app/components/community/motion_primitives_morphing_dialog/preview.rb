# frozen_string_literal: true

module Community
  module MotionPrimitivesMorphingDialog
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(label: "EB27") do |dialog|
          dialog.with_trigger do
            tag.div(class: "flex flex-col px-3 py-2") do
              tag.div("EB27", **dialog.shared(:title)) +
                tag.div("Edouard Wilfrid Buquet", class: "text-muted-foreground", **dialog.shared(:subtitle))
            end
          end
          tag.div(class: "p-6") do
            tag.div("EB27", class: "text-2xl", **dialog.shared(:title)) +
              tag.div("Edouard Wilfrid Buquet", class: "text-muted-foreground", **dialog.shared(:subtitle)) +
              tag.p("A double-arm desk lamp from 1925.", class: "mt-2 text-muted-foreground", **dialog.shared(:description))
          end
        end
      end
    end
  end
end
