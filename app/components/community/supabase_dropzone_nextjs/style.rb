# frozen_string_literal: true

module Community
  module SupabaseDropzoneNextjs
    # Style dictionary: the card, the Upload files row (shown while the
    # FileInput root carries data-populated and no data-rejected: one
    # variant names both states, so no later rule decides between them) and
    # the success line. The dropzone's own border and fill are the item's css.
    class Style < Poetry::Core::Style
      base "group/supabase-dropzone w-full min-w-0 text-foreground"

      element :form, "flex w-full min-w-0 flex-col rounded-lg border-2 border-dashed bg-card p-6 text-center " \
                     "transition-colors duration-300"
      element :actions, "mt-2 hidden justify-center " \
                        "group-has-[[data-populated]:not([data-rejected])]/supabase-dropzone:flex"
      element :success, "flex flex-row items-center justify-center gap-x-2 rounded-lg border-2 border-solid " \
                        "bg-card p-6"
      element :success_icon, "size-4 text-success"
      element :success_text, "text-sm text-success"
    end
  end
end
