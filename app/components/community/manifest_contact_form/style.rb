# frozen_string_literal: true

module Community
  module ManifestContactForm
    # Style dictionary for the contact form: a padded card, two-column
    # name and contact rows (the contact row stacks in a narrow card), a
    # message box fixed at four rows, and an actions row that stacks full
    # width below the sm container mark.
    class Style < Poetry::Core::Style
      base "@container/contact-form w-full min-w-0 rounded-xl bg-card p-6 text-card-foreground"

      element :header, "mb-6"
      element :title, "text-xl font-semibold text-foreground"
      element :subtitle, "mt-1 text-sm text-muted-foreground"
      element :form, "space-y-4"
      element :names, "grid grid-cols-2 gap-4"
      element :contact_row, "grid grid-cols-1 gap-4 @md/contact-form:grid-cols-2"
      element :phone_field, "flex min-w-0 flex-col gap-2"
      element :phone, "flex min-w-0 gap-2"
      element :country, "w-auto gap-1.5"
      # The original's one small chevron, after the flag and dialling code.
      element :country_chevron, "size-3.5 shrink-0 text-muted-foreground"
      element :country_name, "flex-1"
      element :country_code, "text-muted-foreground"
      element :phone_input, "flex-1"
      # The original's message box: four rows, no resize handle, no growing.
      element :message, "field-sizing-fixed resize-none"
      element :actions, "flex flex-col gap-2 @sm/contact-form:flex-row @sm/contact-form:items-center @sm/contact-form:justify-between"
      element :file, "sr-only"
      element :button, "w-full @sm/contact-form:w-auto"
      element :chip, "flex w-full items-center justify-center gap-2 rounded-lg bg-muted px-3 py-2 @sm/contact-form:w-auto"
      element :chip_icon, "size-4 shrink-0 text-muted-foreground"
      element :chip_name, "max-w-[150px] truncate text-sm text-foreground"
    end
  end
end
