# frozen_string_literal: true

module Community
  module CultUiFeatureStickySection
    # The section's classes: a row of a narrow column and a wide one, a list
    # that sticks near the top of the window while the panels scroll past
    # it, triggers that turn to the primary colour while active, and bordered
    # cards whose minimum height is a custom property.
    class Style < Poetry::Core::Style
      base "flex gap-8"

      element :aside, "w-44 shrink-0"
      element :list, "sticky top-6 flex flex-col gap-1"
      element :item, ""
      element :trigger, "w-full cursor-pointer rounded-md px-3 py-2 text-left text-sm transition-colors " \
                        "hover:bg-muted focus-visible:ring-ring focus-visible:ring-2 focus-visible:outline-none " \
                        "data-[state=active]:bg-primary data-[state=active]:text-primary-foreground"
      element :content, "min-w-0 flex-1 space-y-24"
      element :panel, "border-border bg-card min-h-(--cult-ui-feature-sticky-section-panel-min-height,50vh) rounded-lg border p-6 wrap-anywhere"
      element :title, "mb-2 text-lg font-semibold"
      element :body, "text-muted-foreground"
    end
  end
end
