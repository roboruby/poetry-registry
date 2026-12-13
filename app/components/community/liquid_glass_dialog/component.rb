# frozen_string_literal: true

module Community
  module LiquidGlassDialog
    # A pane of liquid glass that rises over the whole page. The page dims
    # and waits behind it; the pane comes up in the middle of the screen, a
    # little past its size, then settles, in a card's glass frosted further,
    # so what is on it reads over a page of text, and its rim bends the page
    # it covers. Closing lets it sink back, faster than it came.
    #
    # Inside, it is laid out as an alert is on Apple platforms: the title and
    # the message 22 px in from the edge, the answers 14 px, as 48 px
    # capsules of one width side by side with the main one trailing; three of
    # them, or two that do not fit, stack, the main one on top and Cancel at
    # the bottom. The pane's corners are the capsules' corners grown by the
    # space around them (14 + 24 = 38 px).
    #
    # Poetry's dialog owns the behaviour (the native modal <dialog>: the top
    # layer, the inert page, the focus trap, Escape, the press outside, the
    # scroll lock, ARIA), and Poetry's alert dialog with alert: true, which a
    # press outside never closes. The trigger is a liquid glass button and
    # the pane's glass is a liquid glass card. The server renders the
    # finished dialog; without WebGL2 the pane is a plain frosted panel.
    #
    # Adapted from Liquid Glass's GlassDialog (MIT, Copyright (c) 2026 Bilal
    # Abdullah Gürşen), https://github.com/bilalgursen/liquid-glass.
    #
    # @example A form in the pane: the main answer submits it, and the form closes the pane
    #   <%= liquid_glass_dialog do |dialog| %>
    #     <% dialog.with_trigger(size: :lg, icon: :pencil, icon_position: :start) { "Spring launch" } %>
    #     <% dialog.with_title { "Rename Board" } %>
    #     <% dialog.with_description { "Everyone on the team will see the new name." } %>
    #     <form method="dialog" id="rename-board">
    #       <%= poetry_input(name: "name", value: "Spring launch", required: true, aria: { label: "Board name" }) %>
    #     </form>
    #     <% dialog.with_close { "Cancel" } %>
    #     <% dialog.with_close(variant: :solid, submit: "rename-board") { "Save" } %>
    #   <% end %>
    # @example An alert dialog with an icon over its title
    #   <%= liquid_glass_dialog(alert: true) do |dialog| %>
    #     <% dialog.with_trigger(icon: :trash, icon_position: :start) { "Empty Trash" } %>
    #     <% dialog.with_icon { poetry_icon(name: :trash) } %>
    #     <% dialog.with_title { "Empty the trash?" } %>
    #     <% dialog.with_description { "Three boards will be deleted for good. You can't undo this." } %>
    #     <% dialog.with_close { "Cancel" } %>
    #     <% dialog.with_close(variant: :solid, value: "confirm") { "Empty Trash" } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :liquid_glass_dialog

      CARD = Community::LiquidGlassCard::Component
      BUTTON = Community::LiquidGlassButton::Component
      # The action of Poetry's dialog controller, which its dialog and its alert dialog share.
      CLOSE = "poetry--core--dialog#close"
      VARIANTS = %i[quiet solid destructive].freeze
      DIM = 0.3
      TINT = 0.6
      BLUR = 10.25

      # The pane's own glass, tuned over a page of text: a frost that lets 11%
      # of the sharp page through and is a little heavier at the rim, a bend
      # that stays close to the edge, and a 0.3 px line, black at 8% on light
      # glass and white at 79% on dark glass, which is tinted black.
      PANE_OPTICS = { border_color: "#000000", border_alpha: 0.08, border_width: 0.3, frost_mix: 0.89,
                      frost_edge: 1.15, bend_depth: 0.7, bend_curve: 12 }.freeze
      PANE_DARK = { tint_color: "#000000", border_color: "#ffffff", border_alpha: 0.79 }.freeze

      AGENT_RULES = [
        "The trigger is a liquid glass button: dialog.with_trigger(size:, icon:, icon_position:) { \"Label\" }; " \
        "with_trigger(compose: true) { |wiring| ... } opens it from a control of your own.",
        "with_title is required; with_description too when alert: true. The block is the pane's content (a form, a checkbox).",
        "Answers are with_close, written in a row's order, Cancel first: variant: :solid for the main one, " \
        ":destructive for one that destroys what the visitor did not set out to destroy. An alert takes exactly two.",
        "A form in the pane is <form method=\"dialog\" id=\"...\"> (it closes the pane once valid) or a form that posts " \
        "through Turbo (a successful submit closes it); the answer that submits it passes submit: \"<form id>\"."
      ].freeze

      REQUIRED_SLOTS = { title: "the dialog's accessible name" }.freeze

      use_stimulus do
        on :root do
          controller(:"community--liquid-glass-dialog") { register }
        end
      end

      renders_one :trigger,
                  doc: "The button that opens the dialog: a liquid glass button, with its options (material:, size:, " \
                       "icon:, icon_position:, tint:, pull:, class:) and its label as the block. compose: true yields " \
                       "the dialog's wiring to the block instead, for a control of your own.",
                  renders: lambda { |**options, &block|
                    @trigger_given = [ options, block ]
                    nil
                  }
      renders_one :icon, doc: "An icon over the title, at its leading edge: the app's mark or a symbol of the question."
      renders_one :title, doc: "Names the dialog (an h2): what happened, in two lines at most."
      renders_one :description, doc: "Says what the title cannot, in short whole sentences (required for an alert)."
      renders_many :closes,
                   doc: "An answer that closes the dialog, at the end of the pane: Cancel first, the main answer " \
                        "last. variant: :quiet (the default), :solid (the main answer) or :destructive; value: is " \
                        "the <dialog>'s returnValue once it closes; submit: \"<form id>\" makes it that form's " \
                        "submit button instead. Other keywords go to Poetry's button.",
                   renders: lambda { |variant: :quiet, submit: nil, **options, &block|
                     unless VARIANTS.include?(variant.to_sym)
                       raise ArgumentError, "with_close variant: must be one of #{VARIANTS.join(", ")}"
                     end

                     (@closes_given ||= []) << [ variant.to_sym, submit, options, block ]
                     nil
                   }

      option :alert, :boolean, default: false,
                               doc: "An alert dialog, for a question that must be answered: a press outside does not " \
                                    "close it, the pane is narrower (20rem) and focus starts on its first answer."
      option :open, :boolean, default: false,
                              doc: "Opens the dialog when the page arrives with it (Poetry's open:, the server's word)."
      option :dismissible, :boolean, default: true,
                                     doc: "A press outside closes the dialog (Escape always does). An alert is never " \
                                          "closed by a press outside."
      option :dim, :float, default: DIM, doc: "How dark the page goes behind the pane, 0 to 1; 0 leaves it as it is."
      option :tint, :float, default: TINT,
                            doc: "The pane's glass: how much tint covers the page, 0 to 1 (white on a light page, " \
                                 "black on a dark one)."
      option :blur, :float, default: BLUR, doc: "The pane's glass: how much the page is frosted, in px like CSS blur()."
      option :optics, ActiveModel::Type::Value.new,
             doc: "Fine tuning of the pane's glass, the original's GlassOptics with snake_case keys, merged over the " \
                  "pane's own (a line colour or opacity applies to dark glass too)."
      option :stack, :boolean,
             doc: "true stacks the answers always, false keeps three in a row; unset, three stack and two that do " \
                  "not fit side by side wrap."
      option :content_class, :string,
             doc: "Classes for the pane, the <dialog> (a width, a maximum height, other padding)."

      validates :dim, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }
      validates :tint, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }
      validates :blur, numericality: { greater_than_or_equal_to: 0 }

      part "liquid-glass-dialog", "The root, around Poetry's dialog: the trigger and the pane",
           states: {
             "data-alert" => { condition: "alert: true" },
             "data-stack" => { condition: "the answers stack (three, or stack: true)" }
           }
      part "liquid-glass-dialog-shadow", "The pane's deeper shadow, under the glass"
      part "liquid-glass-dialog-icon", "The icon over the title"
      part "liquid-glass-dialog-close", "An answer: Poetry's button, a capsule that closes the dialog"

      # Something to name the dialog, and what an alert asks for.
      # @api private
      def before_render
        raise ArgumentError, "liquid_glass_dialog requires with_title (the accessible name)" unless title?
        return unless alert
        raise ArgumentError, "an alert liquid_glass_dialog requires with_description" unless description?
        return if closes_given.size == 2

        raise ArgumentError, "an alert liquid_glass_dialog takes two with_close answers: the one that loses " \
                             "nothing first, then the one that agrees"
      end

      # The root: whether it is an alert, whether its answers stack, and a
      # dim of the caller's as the custom property the backdrop reads.
      def root_attributes
        super({ "data-alert" => ("" if alert), "data-stack" => ("" if stacked?),
                "style" => ("--liquid-glass-dialog-dim: #{(dim.clamp(0, 1) * 100).round(2)}%" unless dim == DIM) }.compact)
      end

      private

      # Poetry's dialog, or its alert dialog: the pane is its <dialog>.
      def pane
        @pane ||= if alert
                    Poetry::Ui::AlertDialog::Component.new(open:, content_class: pane_class)
        else
                    Poetry::Ui::Dialog::Component.new(open:, dismissible:, show_close_button: false,
                                                      content_class: pane_class)
        end
      end

      def pane_class = css(alert ? :alert_pane : :pane, class: content_class)

      def closes_given = @closes_given || []

      def stacked? = stack.nil? ? closes_given.size > 2 : stack

      # The title, the description, the trigger and the answers, given to
      # Poetry's dialog from inside its own render (a composed trigger is
      # rendered as it is given, which needs the dialog's view).
      def prepare_pane
        pane.with_title_content(title.to_s)
        pane.with_description_content(description.to_s) if description?
        prepare_trigger
        if alert then prepare_alert_answers
        elsif closes_given.any?
          pane.with_footer { safe_join(closes_given.map { |given| render(close_button(*given.first(3)), &given.last) }) }
        end
        nil
      end

      # The trigger: a liquid glass button that carries the dialog's wiring,
      # or the caller's own control, handed the wiring.
      def prepare_trigger
        return unless @trigger_given

        options, block = @trigger_given
        return pane.with_trigger(compose: true, &block) if options.delete(:compose)

        pane.with_trigger(compose: true) do |wiring|
          data = (options[:data] || {}).merge(wiring.fetch(:data, {})) { |_key, mine, wired| "#{wired} #{mine}" }
          render(BUTTON.new(**options, **wiring.except(:data), data: data), &block)
        end
      end

      # An alert's two answers are Poetry's cancel (it takes the first focus) and its action.
      def prepare_alert_answers
        cancel, action = closes_given
        pane.with_cancel(**answer_options(*cancel.first(3)), &cancel.last)
        pane.with_action(**answer_options(*action.first(3)).merge(submit: action[1]).compact, &action.last)
      end

      # One answer of a dialog: Poetry's button, which closes it unless it submits a form.
      def close_button(variant, submit, options)
        answer = answer_options(variant, submit, options)
        answer = answer.merge(type: :submit, form: submit) if submit
        answer[:data][:action] = [ CLOSE, answer[:data][:action] ].compact.join(" ") unless submit
        Poetry::Ui::Button::Component.new(**answer)
      end

      # An answer's look and markers: the capsule of its variant, picked
      # (a press lights the glass where it lands), under the item's slot.
      def answer_options(variant, _submit, options)
        data = (options[:data] || {}).merge(liquid_glass_pick: "")
        data[:slot] = "liquid-glass-dialog-close" unless alert
        options.except(:data, :class).merge(
          variant: :ghost, size: :default, data: data,
          class: [ css(:close), css(:"close_#{variant}"), options[:class] ].compact_blank.join(" ")
        )
      end

      # The pane's glass, a liquid glass card behind the content, with the
      # pane's optics merged under the caller's, and its deeper shadow inside it.
      def glass_tag
        given = (optics || {}).to_h.symbolize_keys
        dark = PANE_DARK.merge(given.slice(:border_color, :border_alpha)).merge(given[:dark].to_h.symbolize_keys)
        card = CARD.new(tint:, blur:, optics: PANE_OPTICS.merge(given.except(:dark)).merge(dark: dark),
                        class: css(:glass))
        render(card) { element_tag(:span, "", **element_attributes(:shadow, { "aria-hidden" => "true" })) }
      end

      def icon_tag
        return unless icon?

        element_tag(:div, icon, **element_attributes(:icon, { "aria-hidden" => "true" }))
      end
    end
  end
end
