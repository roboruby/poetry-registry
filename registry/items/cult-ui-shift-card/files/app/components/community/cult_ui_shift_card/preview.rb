# frozen_string_literal: true

module Community
  module CultUiShiftCard
    class Preview < Poetry::Core::Preview::Base
      # A heading on top, a line in the middle that moves to the corner while
      # open, and a panel of text and a button rising from the foot.
      def default
        render_component do |card|
          card.with_top_content { tag.h3("Release 2.4", class: "rounded-md bg-accent p-4 text-lg text-foreground") }
          card.with_top_animate_content do
            tag.span("New", class: "absolute top-1.5 right-2 rounded-sm bg-primary px-2 py-1 text-primary-foreground",
                            data: { cult_ui_shift_card_layout_id: "badge" })
          end
          card.with_middle_content do
            tag.span("New", class: "rounded-lg bg-primary px-6 py-4 text-2xl text-primary-foreground",
                            data: { cult_ui_shift_card_layout_id: "badge" })
          end
          card.with_bottom_content do
            tag.div(class: "flex flex-col gap-2 rounded-t-xs bg-primary/90 px-4 pt-1.5 pb-6 text-primary-foreground") do
              safe_join([ tag.p("What changed", class: "font-medium"),
                          tag.p("Faster search, a new export and forty fixes.", class: "text-primary-foreground/90"),
                          render(Poetry::Ui::Button::Component.new(variant: :secondary)) { "Read the notes" } ])
            end
          end
        end
      end
    end
  end
end
