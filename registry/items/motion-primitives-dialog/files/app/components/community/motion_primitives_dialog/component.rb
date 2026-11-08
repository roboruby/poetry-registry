# frozen_string_literal: true

module Community
  module MotionPrimitivesDialog
    # Motion-Primitives' dialog treatment for poetry_dialog: around any
    # dialog in its block, the panel scales up from 0.9 while it fades in
    # (200 ms, ease-out), the backdrop blurs the page behind it, the title
    # and description read at the base size, and the corner close button
    # is a quiet X that brightens on hover. Everything else, the native
    # <dialog>, focus trap, Esc, backdrop dismissal and scroll lock, is
    # Poetry's own Dialog, composed rather than rebuilt.
    #
    # Adapted from Motion-Primitives' dialog (MIT, Copyright (c) 2024
    # ibelick), https://github.com/ibelick/motion-primitives.
    #
    # @example A waitlist dialog
    #   <%= motion_primitives_dialog do %>
    #     <%= poetry_dialog do |dialog| %>
    #       <% dialog.with_trigger { "Join the waitlist" } %>
    #       <% dialog.with_title { "Join the waitlist" } %>
    #       ...
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_dialog

      AGENT_RULES = [
        "Wrap a poetry_dialog (or several) in the block: the treatment applies to every dialog inside, and the dialog's slots and options stay Poetry's.",
        "duration:, scale: and easing: tune the entrance the way the original's transition and variants props do; leave them for the original's 200 ms ease-out from 0.9."
      ].freeze

      option :duration, :integer, doc: "The entrance and exit length in milliseconds (200 when unset)."
      option :scale, :float, doc: "The scale the panel grows from, 0 to 1 (0.9 when unset)."
      option :easing, :string, doc: "Any CSS easing for the entrance, such as ease-in-out or a cubic-bezier() (ease-out when unset)."

      validates :scale, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }, allow_nil: true
      validates :duration, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

      part "motion-primitives-dialog", "The scope around the dialogs it treats; the dialogs keep their own data-slot names"

      def call
        element_tag(:div, content, **root_attributes(style_attribute))
      end

      private

      # Only the knobs a caller turned; the item's CSS holds the defaults.
      def style_attribute
        vars = {
          "--motion-primitives-dialog-duration" => (duration && "#{duration}ms"),
          "--motion-primitives-dialog-scale" => scale,
          "--motion-primitives-dialog-easing" => easing.presence&.gsub(/[;{}<>]/, "")
        }.compact
        vars.empty? ? {} : { "style" => vars.map { |name, value| "#{name}: #{value}" }.join("; ") }
      end
    end
  end
end
