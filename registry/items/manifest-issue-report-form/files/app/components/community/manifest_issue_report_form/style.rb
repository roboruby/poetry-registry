# frozen_string_literal: true

module Community
  module ManifestIssueReportForm
    # Style dictionary for the issue report form: a card of tight two-column
    # field grids (four columns once the card is wide), bordered collapsible
    # sections with a muted header bar, pill chips for the actions already
    # tried, and the attach and submit row.
    class Style < Poetry::Core::Style
      base "@container/issue-report community-manifest-issue-report-form w-full min-w-0 rounded-xl bg-card p-4 text-card-foreground"

      element :header, "mb-4 flex items-center gap-2"
      element :title, "text-lg font-semibold text-foreground"
      element :form, "flex flex-col gap-3"
      element :pair, "grid grid-cols-2 gap-2"
      element :quad, "grid grid-cols-2 gap-2 @2xl/issue-report:grid-cols-4"
      element :cell, "min-w-0"
      element :trigger, "w-full"
      element :subcategories, "min-w-0"
      element :sections, "flex flex-col gap-3"
      element :section, "community-manifest-issue-report-form-section overflow-hidden rounded-lg border last:border-b"
      element :context, "flex flex-col gap-3"
      element :chips, "flex flex-wrap gap-1.5"
      element :chip, "inline-flex cursor-pointer items-center rounded-md border border-border bg-background px-2 py-1 " \
                     "text-xs text-foreground transition-colors select-none hover:border-primary " \
                     "has-checked:border-primary has-checked:bg-primary has-checked:text-primary-foreground " \
                     "has-focus-visible:ring-[3px] has-focus-visible:ring-ring/50"
      element :checkbox, "sr-only"
      element :stack, "flex flex-col gap-2"
      element :actions, "community-manifest-issue-report-form-actions flex flex-col gap-2 pt-2 " \
                        "@md/issue-report:flex-row @md/issue-report:flex-wrap @md/issue-report:items-center " \
                        "@md/issue-report:justify-between"
      element :submit, "w-full @md/issue-report:w-auto"
    end
  end
end
