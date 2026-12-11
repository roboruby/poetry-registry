# frozen_string_literal: true

module Community
  module CultUiPollWidget
    # A poll that runs its vote in three places: inline on the page, in a
    # popover opened by a small trigger that counts the votes, or in a modal
    # dialog with Cancel and Submit in its footer. A person picks an option
    # (or several, with multiple:) and submits: the button's words give way
    # to a spinner and "Submitting...", then the results show (each option's
    # share as a percentage, a bar behind every row that grows to it, the
    # total and "You voted"), and after auto_collapse_delay: a thank-you
    # replaces the poll for success_duration:. Inline the poll then returns
    # to its results; a popover or dialog closes and opens again on them.
    # The server renders the state it is given (value:, voted:) and every
    # percentage; the controller picks, counts the person's vote into the
    # totals, and runs the phases. Arrow keys, Home and End move between the
    # options, wrapping.
    #
    # Adapted from cult-ui's poll-widget (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The original
    # is a compound of parts with value, open and vote callbacks; this one is
    # one component with an option slot, Poetry's popover and dialog for its
    # two overlay modes, change and vote events, and url: for a form that
    # records the vote.
    #
    # @example A poll in a popover that posts its vote
    #   <%= cult_ui_poll_widget(mode: :popover, question: "Which feature matters most?",
    #                           votes: { "speed" => 41, "docs" => 30 }, trigger_label: "Open poll",
    #                           url: "/polls/1/votes", name: "feature") do |poll| %>
    #     <% poll.with_option(value: "speed", label: "Faster builds") %>
    #     <% poll.with_option(value: "docs", label: "Clearer docs") %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_poll_widget

      IDENTIFIER = "community--cult-ui-poll-widget"
      MODES = %i[inline popover dialog].freeze
      TITLE_TAGS = %i[h1 h2 h3 h4 h5 h6].freeze
      FIELD = { cult_ui_poll_widget_field: "" }.freeze

      AGENT_RULES = [
        "Options via with_option(value:, label:, description:, disabled:) with an optional block for a leading " \
        "icon; value: is what the poll selects and posts.",
        "mode: :inline (the default) renders the poll in place; :popover and :dialog render a ghost trigger " \
        "(trigger_label:, the vote total in a pill) that opens it in Poetry's popover or dialog.",
        "votes: is a Hash of option value => count before this person's vote; the vote adds one to each pick, " \
        "then the percentages, bars, total and \"You voted\" show. voted: true renders the results at once.",
        "After the vote, auto_collapse_delay: (ms) later the thank-you replaces the poll for success_duration: " \
        "(ms); inline returns to the results, a popover or dialog closes. 0 shows the thank-you at once and keeps it.",
        "Record the vote with url: (a form that posts name:, or name[] with multiple:), or listen for " \
        "community--cult-ui-poll-widget:vote (detail.value) on the root; :change fires on every pick."
      ].freeze

      REQUIRED_SLOTS = { option: "at least one option" }.freeze

      renders_many :options,
                   doc: "One choice: value: (what the poll selects), label:, description: (a muted line under it), " \
                        "disabled: (never selectable); the block is a leading icon; class: lands on the option.",
                   renders: lambda { |value:, label:, description: nil, disabled: false, **attrs, &block|
                     choices << { value: value.to_s, label: label, description: description, disabled: disabled,
                                  attrs: attrs, body: block }
                     nil
                   }

      use_stimulus do
        on :content do
          controller IDENTIFIER.to_sym do
            register
            value :root, from: :root_id
            value :mode, from: :mode_name
            value :value, from: :selected_values
            value :multiple
            value :disabled
            value :voted
            value :auto_collapse_delay
            value :success_duration
            value :labels, from: :count_labels
          end
        end
        on :options do
          behavior :roving_focus, orientation: "both", loop: true, manage_tabindex: false
        end
        on :option do
          controller(IDENTIFIER.to_sym) do
            target :option
            action :select, on: :click
          end
        end
      end

      option :question, :string, required: true, doc: "The poll's question: the heading inline, the overlay's title."
      option :description, :string, doc: "A muted line under the question."
      option :mode, :symbol, default: :inline, doc: "Where the poll runs: :inline, :popover or :dialog."
      option :value, ActiveModel::Type::Value.new, doc: "The value (or, with multiple:, the values) chosen on load."
      option :multiple, :boolean, default: false, doc: "Lets a person choose several options; square indicators."
      option :disabled, :boolean, default: false, doc: "Locks every option and the submit button."
      option :votes, ActiveModel::Type::Value.new, default: {},
                                                   doc: "Vote counts by option value, before this person's vote."
      option :voted, :boolean, default: false, doc: "Renders the poll already voted: options locked, results shown."
      option :open, :boolean, default: false, doc: "With :popover or :dialog, renders the overlay open."
      option :trigger_label, :string, default: "Poll", doc: "The overlay trigger's words, before the vote pill."
      option :submit, :string, default: "Submit Vote", doc: "The submit button's words."
      option :loading_text, :string, default: "Submitting...", doc: "The submit button's words while the vote goes in."
      option :auto_collapse_delay, :integer, default: 2500,
                                             doc: "How long the results show before the thank-you, in ms; 0 shows it at once."
      option :success_duration, :integer, default: 1500, doc: "How long the thank-you shows, in ms."
      option :success_title, :string, default: "Thanks for voting!", doc: "The thank-you's heading."
      option :success_description, :string, default: "Your vote has been recorded", doc: "The thank-you's line."
      option :label, :string, doc: "The option list's accessible name; the question when left out."
      option :title_tag, :symbol, default: :h3, doc: "The inline question's and the thank-you's heading element."
      option :url, :string, doc: "Where the vote posts, once it is recorded: a hidden form beside the poll."
      option :form_method, :string, default: "post", doc: "The form's method, with url:."
      option :name, :string, default: "choice", doc: "The field the chosen value posts as (name[] with multiple:)."

      validates :mode, inclusion: { in: MODES }
      validates :title_tag, inclusion: { in: TITLE_TAGS }

      part "cult-ui-poll-widget", "The root: the inline poll, or the trigger and the overlay that holds it",
           states: { "data-mode" => { condition: "always", values: %w[inline popover dialog] } }
      part "cult-ui-poll-widget-count", "The trigger's pill: the vote total, gone while there are none"
      part "cult-ui-poll-widget-content", "The poll's frame inside the page, popover or dialog; it swaps the poll " \
                                          "for the thank-you",
           states: { "data-phase" => { condition: "always", values: %w[idle voting results success] },
                     "data-voted" => "present once the person has voted (the results show)",
                     "data-multiple" => "present with multiple:" }
      part "cult-ui-poll-widget-poll", "The question (inline), the options, the results row and the submit row"
      part "cult-ui-poll-widget-question", "The inline question and its description"
      part "cult-ui-poll-widget-title", "The inline question's heading (title_tag:)"
      part "cult-ui-poll-widget-description", "The muted line under the inline question"
      part "cult-ui-poll-widget-options", "The role=listbox column of options; arrow keys move between them"
      part "cult-ui-poll-widget-option", "One role=option button",
           states: { "data-state" => { condition: "always", values: %w[idle selected voted] },
                     "data-selected" => "present while chosen (aria-selected follows)",
                     "data-disabled" => "present while it cannot be chosen" },
           vars: { "--cult-ui-poll-widget-percentage" => "its share of the votes, the bar's width (the controller sets it)" }
      part "cult-ui-poll-widget-progress", "The bar behind the option, growing to its share once voted"
      part "cult-ui-poll-widget-row", "The option's indicator, icon, words and percentage"
      part "cult-ui-poll-widget-indicator", "The round (square with multiple:) mark that fills and checks while chosen"
      part "cult-ui-poll-widget-icon", "The option's leading icon, from the slot's block"
      part "cult-ui-poll-widget-label", "The option's words"
      part "cult-ui-poll-widget-option-description", "The muted line under the option's words"
      part "cult-ui-poll-widget-percentage", "The option's share of the votes, shown once voted"
      part "cult-ui-poll-widget-results", "The vote total, and \"You voted\" once voted"
      part "cult-ui-poll-widget-total", "The chart mark and the vote total"
      part "cult-ui-poll-widget-voted", "\"You voted\", shown once voted"
      part "cult-ui-poll-widget-submit", "The inline and popover submit row, gone once voted"
      part "cult-ui-poll-widget-faces", "The submit button's two faces: its words, and the spinner with loading_text:"
      part "cult-ui-poll-widget-face", "One face of the submit button"
      part "cult-ui-poll-widget-spinner", "The ring that turns while the vote goes in"
      part "cult-ui-poll-widget-success", "The thank-you that replaces the poll after the results"
      part "cult-ui-poll-widget-check", "The thank-you's check mark"
      part "cult-ui-poll-widget-success-text", "The thank-you's words"
      part "cult-ui-poll-widget-success-title", "The thank-you's heading (success_title:)"
      part "cult-ui-poll-widget-success-description", "The thank-you's line (success_description:)"
      part "cult-ui-poll-widget-success-choice", "\"You voted for:\" and the chosen options"
      part "cult-ui-poll-widget-success-total", "The total votes under the thank-you"
      part "cult-ui-poll-widget-form", "The hidden form a url: poll posts"

      # Enforces at least one option.
      # @api private
      def before_render
        raise ArgumentError, "CultUiPollWidget requires at least one with_option" unless options?
      end

      # The root's attributes: its id (events and the overlay are found by it) and its mode.
      def root_attributes
        super({ "id" => root_id, "data-mode" => mode_name })
      end

      # The root's id: the caller's, or one of the poll's own.
      # @api private
      def root_id = @root_id ||= poetry_instance_id("cult-ui-poll-widget")

      # The mode, as a string.
      # @api private
      def mode_name = mode.to_s

      # The chosen values: strings, one at most without multiple:.
      # @api private
      def selected_values
        @selected_values ||= begin
          given = Array(value).map(&:to_s).compact_blank.uniq
          multiple ? given : given.first(1)
        end
      end

      # The words the controller counts with, "%{count}" left in.
      # @api private
      def count_labels
        { vote: t("community.cult_ui_poll_widget.vote", count: "%{count}", default: "%{count} vote"),
          votes: t("community.cult_ui_poll_widget.votes", count: "%{count}", default: "%{count} votes"),
          totalVote: t("community.cult_ui_poll_widget.total_vote", count: "%{count}", default: "%{count} total vote"),
          totalVotes: t("community.cult_ui_poll_widget.total_votes", count: "%{count}", default: "%{count} total votes") }
      end

      # Whether the poll runs in a popover.
      # @api private
      def popover? = mode_name == "popover"

      # Whether the poll runs in a dialog.
      # @api private
      def dialog? = mode_name == "dialog"

      # The overlay trigger's insides: the ballot mark, the words and the pill.
      # @api private
      def trigger_content
        safe_join([
          render(Poetry::Ui::Icon::Component.new(name: :vote, class: css(:trigger_icon))),
          trigger_label,
          element_tag(:span, helpers.number_with_delimiter(total), **element_attributes(:count, { "hidden" => (total.zero? ? true : nil) }.compact))
        ])
      end

      # The poll's frame: the poll and the thank-you.
      # @api private
      def poll_content
        markup = { "tabindex" => (voted ? "-1" : nil), "data-mode" => mode_name, "data-phase" => (voted ? "results" : "idle"),
                   "data-voted" => (voted ? "" : nil), "data-multiple" => (multiple ? "" : nil) }
        element_tag(:div, **element_attributes(:content, markup.compact)) do
          safe_join([
            element_tag(:div, **element_attributes(:poll)) do
              safe_join([ (question_block unless popover? || dialog?), options_list, results_row, (submit_row unless dialog?) ].compact)
            end,
            success_block
          ])
        end
      end

      # The submit button: full width inline and in a popover, at least 120 px in the dialog's footer.
      # @api private
      def submit_button
        classes = "#{css(:button)} #{dialog? ? css(:button_dialog) : css(:button_full)}"
        button = Poetry::Ui::Button::Component.new(type: :button, class: classes, disabled: selected_values.empty? || disabled || voted,
                                                   "data-cult-ui-poll-widget-submit": "")
        render(button) { submit_faces }
      end

      # The dialog footer's Cancel.
      # @api private
      def cancel_button
        render(Poetry::Ui::Button::Component.new(variant: :outline, type: :button, data: { action: "poetry--core--dialog#close" })) do
          t("community.cult_ui_poll_widget.cancel", default: "Cancel")
        end
      end

      # The hidden form a url: poll posts, beside the poll so no overlay closes on its answer.
      # @api private
      def vote_form
        return if url.blank?

        form_with(url: url, method: form_method, id: "#{root_id}-form", class: css(:form), data: { slot: "cult-ui-poll-widget-form" }) do
          if multiple
            safe_join([ hidden_field_tag("#{name}[]", "", id: nil, data: FIELD),
                        *selected_values.map { |chosen| hidden_field_tag("#{name}[]", chosen, id: nil, data: FIELD) } ])
          else
            hidden_field_tag(name.to_s, selected_values.first.to_s, id: nil, data: FIELD)
          end
        end
      end

      private

      # The options in declaration order.
      def choices
        @choices ||= []
      end

      def total = @total ||= vote_counts.values.sum

      def vote_counts
        @vote_counts ||= (votes || {}).to_h.to_h { |key, count| [ key.to_s, count.to_i ] }
      end

      # Math.round of the option's share, as the original rounds it.
      def percentage(choice)
        return 0 if total.zero?

        (vote_counts.fetch(choice[:value], 0) * 100.0 / total).round
      end

      def chosen?(choice) = selected_values.include?(choice[:value])
      def locked?(choice) = disabled || choice[:disabled] || voted

      def state(choice)
        return "voted" if voted

        chosen?(choice) ? "selected" : "idle"
      end

      def question_id = @question_id ||= "#{root_id}-question"

      def question_block
        element_tag(:div, **element_attributes(:question)) do
          safe_join([
            element_tag(title_tag, question, **element_attributes(:title, { "id" => question_id })),
            (element_tag(:p, description, **element_attributes(:description)) if description.present?)
          ].compact)
        end
      end

      def options_list
        named = label.present? || popover? || dialog? ? { "aria-label" => label.presence || question } : { "aria-labelledby" => question_id }
        attributes = { "role" => "listbox", "aria-multiselectable" => (multiple ? "true" : nil) }.merge(named).compact
        element_tag(:div, **element_attributes(:options, attributes)) do
          safe_join(choices.map { |choice| option_tag(choice) })
        end
      end

      def option_tag(choice)
        attrs = choice[:attrs].transform_keys(&:to_s)
        on = chosen?(choice)
        locked = locked?(choice)
        markup = { "type" => "button", "role" => "option", "class" => [ css(:option), attrs.delete("class") ].compact.join(" "),
                   "aria-selected" => on.to_s, "data-state" => state(choice), "data-value" => choice[:value],
                   "data-votes" => vote_counts.fetch(choice[:value], 0).to_s, "data-percentage" => percentage(choice).to_s,
                   "data-selected" => (on ? "" : nil), "data-disabled" => (locked ? "" : nil), "disabled" => (locked ? true : nil),
                   "data-poetry-collection-item" => "", "data-cult-ui-poll-widget-held" => (choice[:disabled] ? "" : nil) }
        element_tag(:button, **element_attributes(:option, markup.merge(attrs).compact)) do
          safe_join([
            element_tag(:span, "", **element_attributes(:progress, { "aria-hidden" => "true" })),
            element_tag(:span, **element_attributes(:row)) do
              safe_join([ indicator, option_icon(choice), option_words(choice),
                          element_tag(:span, "#{percentage(choice)}%", **element_attributes(:percentage)) ].compact)
            end
          ])
        end
      end

      def indicator
        element_tag(:span, **element_attributes(:indicator, { "aria-hidden" => "true" })) do
          render(Poetry::Ui::Icon::Component.new(name: :check, class: css(:indicator_check)))
        end
      end

      def option_icon(choice)
        return unless choice[:body]

        element_tag(:span, **element_attributes(:icon, { "aria-hidden" => "true" })) { capture(&choice[:body]) }
      end

      def option_words(choice)
        element_tag(:span, **element_attributes(:label)) do
          safe_join([
            choice[:label],
            (element_tag(:span, choice[:description], **element_attributes(:option_description)) if choice[:description].present?)
          ].compact)
        end
      end

      def results_row
        element_tag(:div, **element_attributes(:results)) do
          safe_join([
            element_tag(:span, **element_attributes(:total)) do
              safe_join([ render(Poetry::Ui::Icon::Component.new(name: :"chart-column", class: css(:results_icon))),
                          content_tag(:span, votes_text(total), "data-cult-ui-poll-widget-total-text": "") ])
            end,
            element_tag(:span, **element_attributes(:voted)) do
              safe_join([ render(Poetry::Ui::Icon::Component.new(name: :check, class: css(:results_icon))),
                          content_tag(:span, t("community.cult_ui_poll_widget.voted", default: "You voted")) ])
            end
          ])
        end
      end

      def submit_row
        element_tag(:div, **element_attributes(:submit)) { submit_button }
      end

      def submit_faces
        element_tag(:span, **element_attributes(:faces)) do
          safe_join([
            element_tag(:span, submit, **element_attributes(:face, { "class" => "#{css(:face)} #{css(:face_words)}", "data-face" => "words" })),
            element_tag(:span, **element_attributes(:face, { "class" => "#{css(:face)} #{css(:face_loading)}", "data-face" => "loading" })) do
              safe_join([ element_tag(:span, "", **element_attributes(:spinner, { "aria-hidden" => "true" })), loading_text ])
            end
          ])
        end
      end

      def success_block
        element_tag(:div, **element_attributes(:success, { "hidden" => true })) do
          element_tag(:div, class: css(:success_body)) do
            safe_join([ element_tag(:span, check_mark, **element_attributes(:check)), success_words ])
          end
        end
      end

      def check_mark
        ring = "M27.6 16C27.6 17.5234 27.3 19.0318 26.717 20.4392C26.1341 21.8465 25.2796 23.1253 24.2025 24.2025C23.1253 " \
               "25.2796 21.8465 26.1341 20.4392 26.717C19.0318 27.3 17.5234 27.6 16 27.6C14.4767 27.6 12.9683 27.3 11.5609 " \
               "26.717C10.1535 26.1341 8.87475 25.2796 7.79759 24.2025C6.72043 23.1253 5.86598 21.8465 5.28302 20.4392C4.70007 " \
               "19.0318 4.40002 17.5234 4.40002 16C4.40002 12.9235 5.62216 9.97301 7.79759 7.79759C9.97301 5.62216 12.9235 " \
               "4.40002 16 4.40002C19.0765 4.40002 22.027 5.62216 24.2025 7.79759C26.3779 9.97301 27.6 12.9235 27.6 16Z"
        element_tag(:svg, xmlns: "http://www.w3.org/2000/svg", viewBox: "0 0 32 32", width: "40", height: "40", fill: "none",
                          "aria-hidden": "true", class: css(:check_svg)) do
          safe_join([
            element_tag(:path, "", d: ring, class: css(:check_fill)),
            element_tag(:path, "", d: "M12.1334 16.9667L15.0334 19.8667L19.8667 13.1#{ring}", class: css(:check_stroke),
                                   "stroke-width": "2.4", "stroke-linecap": "round", "stroke-linejoin": "round")
          ])
        end
      end

      def success_words
        chosen = choices.select { |choice| chosen?(choice) }.map { |choice| choice[:label] }
        element_tag(:div, **element_attributes(:success_text)) do
          safe_join([
            element_tag(title_tag, success_title, **element_attributes(:success_title)),
            element_tag(:p, success_description, **element_attributes(:success_description)),
            element_tag(:p, **element_attributes(:success_choice, { "hidden" => (chosen.empty? ? true : nil) }.compact)) do
              safe_join([ t("community.cult_ui_poll_widget.voted_for", default: "You voted for:"), " ",
                          content_tag(:span, chosen.join(", "), class: css(:success_choice_label), "data-cult-ui-poll-widget-chosen": "") ])
            end,
            element_tag(:p, total_text(total), **element_attributes(:success_total))
          ])
        end
      end

      # "99 votes", or "1 vote".
      def votes_text(count)
        key, default = count == 1 ? [ "vote", "%{count} vote" ] : [ "votes", "%{count} votes" ]
        t("community.cult_ui_poll_widget.#{key}", count: helpers.number_with_delimiter(count), default: default)
      end

      # "100 total votes", or "1 total vote".
      def total_text(count)
        key, default = count == 1 ? [ "total_vote", "%{count} total vote" ] : [ "total_votes", "%{count} total votes" ]
        t("community.cult_ui_poll_widget.#{key}", count: helpers.number_with_delimiter(count), default: default)
      end
    end
  end
end
