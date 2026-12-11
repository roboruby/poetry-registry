# frozen_string_literal: true

module Community
  module CultUiFeaturePoll
    # A poll: a heading, a list of options a person picks one of (or several,
    # with multiple:), an optional footer with the vote count, and a submit
    # button that stays disabled until something is picked. Each option is a
    # bordered row with a round (or, with multiple:, square) indicator that
    # fills and checks while it is chosen. With show_results: every row
    # shows its share of the votes as a percentage, a bar behind it and,
    # with progress:, a small track, from the first paint; without it they
    # appear once the person votes. The vote turns every option to its voted
    # look and locks it. The footer counts the votes and says "You voted"
    # once the person has. The server renders the state it is given (value:,
    # voted:) and every percentage; the controller selects, counts, disables
    # the rest at max:, and turns the poll to voted. Arrow keys, Home and End
    # move between the options, wrapping.
    #
    # Adapted from cult-ui's feature-poll (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The original
    # is a compound of parts with value and vote callbacks; this one is one
    # component with an option slot, a submit button of its own, change and
    # vote events, and url: for a form that records the vote.
    #
    # @example A poll that posts its vote and shows the results
    #   <%= cult_ui_feature_poll(votes: { "speed" => 42, "docs" => 30 }, show_results: true, progress: true,
    #                            footer: true, submit: "Submit Vote", url: "/polls/1/votes", name: "feature") do |poll| %>
    #     <% poll.with_option(value: "speed", label: "Faster builds") %>
    #     <% poll.with_option(value: "docs", label: "Clearer docs") %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_feature_poll

      IDENTIFIER = "community--cult-ui-feature-poll"
      TITLE_TAGS = %i[h1 h2 h3 h4 h5 h6].freeze

      AGENT_RULES = [
        "Options via with_option(value:, label:, description:, disabled:) with an optional block for a leading " \
        "mark; value: is what the poll selects and posts.",
        "votes: is a Hash of option value => count; the server renders each option's percentage of the total. " \
        "show_results: shows the percentages and bars at once (progress: adds a small track); without it they " \
        "appear once the person votes. footer: adds the vote count, and \"You voted\" after the vote.",
        "submit: renders a full-width submit button, disabled until something is chosen; with multiple: it reads " \
        "\"<submit> (n selected)\". max: disables the options not chosen once that many are.",
        "Record the vote with url: (a form that posts name: (single) or name[] (multiple)), or listen for " \
        "community--cult-ui-feature-poll:vote (detail.value); :change fires on every selection."
      ].freeze

      REQUIRED_SLOTS = { option: "at least one option" }.freeze

      renders_many :options,
                   doc: "One choice: value: (what the poll selects), label:, description: (a muted line under it), " \
                        "disabled: (never selectable); the block is a leading mark; class: lands on the option.",
                   renders: lambda { |value:, label:, description: nil, disabled: false, **attrs, &block|
                     choices << { value: value.to_s, label: label, description: description, disabled: disabled,
                                  attrs: attrs, body: block }
                     nil
                   }

      use_stimulus do
        on :root do
          controller IDENTIFIER.to_sym do
            register
            value :value, from: :selected_values
            value :multiple
            value :max, if: -> { !max.nil? }
            value :voted
            value :results, from: :show_results
            value :disabled
            value :name, from: :input_name, if: -> { url.present? }
            value :submit_label, from: :submit, if: -> { submit.present? }
            value :counted_label, if: -> { submit.present? && multiple }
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
        on :percentage do
          controller(IDENTIFIER.to_sym) { target :percentage }
        end
        on :track do
          controller(IDENTIFIER.to_sym) { target :track }
        end
        on :confirmation do
          controller(IDENTIFIER.to_sym) { target :confirmation }
        end
        on :submit do
          controller(IDENTIFIER.to_sym) do
            target :submit
            action :vote, on: :click
          end
        end
        on :inputs do
          controller(IDENTIFIER.to_sym) { target :inputs }
        end
      end

      option :title, :string, doc: "The poll's heading; leave it out where a card's title names the poll."
      option :description, :string, doc: "A muted line under the title."
      option :title_tag, :symbol, default: :h3, doc: "The title's heading element."
      option :label, :string, doc: "The option list's accessible name; the title when left out."
      option :value, ActiveModel::Type::Value.new, doc: "The value (or, with multiple:, the values) chosen on load."
      option :multiple, :boolean, default: false, doc: "Lets a person choose several options; square indicators."
      option :max, :integer, doc: "With multiple:, how many may be chosen; the rest are disabled at that count."
      option :votes, ActiveModel::Type::Value.new, default: {}, doc: "Vote counts by option value, for the results."
      option :show_results, :boolean, default: false,
                                      doc: "Shows each option's percentage and bar at once; without it they appear once voted."
      option :progress, :boolean, default: false, doc: "With the results, a small progress track on each row."
      option :footer, :boolean, default: false, doc: "A footer with the vote count, and \"You voted\" after the vote."
      option :voted, :boolean, default: false, doc: "Renders the poll already voted: options locked, results shown."
      option :disabled, :boolean, default: false, doc: "Locks every option."
      option :submit, :string, doc: "The submit button's words; no button when left out."
      option :url, :string, doc: "Where the vote posts: the poll becomes a form and the submit button submits it."
      option :form_method, :string, default: "post", doc: "The form's method, with url:."
      option :name, :string, default: "feature", doc: "The field the chosen value posts as (name[] with multiple:)."

      validates :title_tag, inclusion: { in: TITLE_TAGS }

      part "cult-ui-feature-poll", "The poll's column: header, options, footer and submit",
           states: { "data-multiple" => "present with multiple:",
                     "data-voted" => "present once the person has voted",
                     "data-results" => "present while the results show (show_results: or voted)" }
      part "cult-ui-feature-poll-header", "The title and description"
      part "cult-ui-feature-poll-title", "The heading (title_tag:)"
      part "cult-ui-feature-poll-description", "The muted line under the title"
      part "cult-ui-feature-poll-options", "The role=listbox column of options; arrow keys move between them"
      part "cult-ui-feature-poll-option", "One role=option button",
           states: { "data-state" => { condition: "always", values: %w[idle selected voted] },
                     "data-selected" => "present while chosen (aria-selected follows)", "data-disabled" => "present while it cannot be chosen" },
           vars: { "--cult-ui-feature-poll-percentage" => "its share of the votes, the bar's and the track's width" }
      part "cult-ui-feature-poll-progress", "The bar behind the option, its width the option's share while the results show"
      part "cult-ui-feature-poll-indicator", "The round (square with multiple:) mark that fills and checks while chosen"
      part "cult-ui-feature-poll-label", "The option's words"
      part "cult-ui-feature-poll-option-description", "The muted line under the option's words"
      part "cult-ui-feature-poll-percentage", "The option's share of the votes, hidden until the results show"
      part "cult-ui-feature-poll-track", "The small track beside the percentage (progress:), hidden until the results show"
      part "cult-ui-feature-poll-track-fill", "The fill inside the track, its width the option's share"
      part "cult-ui-feature-poll-footer", "The total votes and, once voted, \"You voted\" (footer:)"
      part "cult-ui-feature-poll-confirmation", "\"You voted\" and its check, hidden until the person has voted"
      part "cult-ui-feature-poll-submit", "The row holding the submit button, gone once voted"
      part "cult-ui-feature-poll-inputs", "The hidden fields a url: form posts"

      # Enforces at least one option and a max: only beside multiple:.
      # @api private
      def before_render
        raise ArgumentError, "CultUiFeaturePoll requires at least one with_option" unless options?
        raise ArgumentError, "max: needs multiple: true and a count above 0" if max && !(multiple && max.positive?)
      end

      # The root's attributes: what kind of poll it is and where it stands.
      def root_attributes
        super({ "data-multiple" => (multiple ? "" : nil), "data-voted" => (voted ? "" : nil),
                "data-results" => (results? ? "" : nil), "data-disabled" => (disabled ? "" : nil) }.compact)
      end

      # The chosen values: strings, one at most without multiple:.
      # @api private
      def selected_values
        @selected_values ||= begin
          given = Array(value).map(&:to_s).compact_blank.uniq
          multiple ? given.first(max || given.size) : given.first(1)
        end
      end

      # The field name the hidden inputs post as.
      # @api private
      def input_name = name.to_s

      # The submit button's words with the count, for the controller to fill in.
      # @api private
      def counted_label
        t("community.cult_ui_feature_poll.counted", label: submit, count: "%{count}", default: "%{label} (%{count} selected)")
      end

      # Whether the results show on load: asked for, or already voted.
      # @api private
      def results? = show_results || voted

      # The header, when there is a title or a description.
      # @api private
      def poll_header
        return if title.blank? && description.blank?

        element_tag(:div, **element_attributes(:header)) do
          safe_join([
            (element_tag(title_tag, title, **element_attributes(:title, { "id" => title_id })) if title.present?),
            (element_tag(:p, description, **element_attributes(:description)) if description.present?)
          ].compact)
        end
      end

      # The options, the footer, the submit row and the hidden inputs.
      # @api private
      def poll_body
        safe_join([ options_list, poll_footer, submit_row, hidden_inputs ].compact)
      end

      private

      # The options in declaration order.
      def choices
        @choices ||= []
      end

      def title_id = @title_id ||= "#{poetry_instance_id("cult-ui-feature-poll")}-title"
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
      def full? = multiple && max && selected_values.size >= max

      def locked?(choice)
        disabled || choice[:disabled] || voted || (full? && !chosen?(choice))
      end

      def state(choice)
        return "voted" if voted

        chosen?(choice) ? "selected" : "idle"
      end

      def options_list
        named = if label.present? then { "aria-label" => label }
        elsif title.present? then { "aria-labelledby" => title_id }
        else { "aria-label" => t("community.cult_ui_feature_poll.label", default: "Options") }
        end
        attributes = { "role" => "listbox", "aria-multiselectable" => (multiple ? "true" : nil),
                       "class" => css(:options) }.merge(named).compact
        element_tag(:div, **element_attributes(:options, attributes)) do
          safe_join(choices.map { |choice| option_tag(choice) })
        end
      end

      def option_tag(choice)
        attrs = choice[:attrs].transform_keys(&:to_s)
        classes = [ css(:option), attrs.delete("class") ].compact.join(" ")
        on = chosen?(choice)
        locked = locked?(choice)
        markup = { "type" => "button", "role" => "option", "class" => classes, "aria-selected" => on.to_s,
                   "data-state" => state(choice), "data-value" => choice[:value],
                   "data-percentage" => percentage(choice).to_s, "data-selected" => (on ? "" : nil),
                   "data-disabled" => (locked ? "" : nil), "disabled" => (locked ? true : nil),
                   "data-poetry-collection-item" => "",
                   "data-cult-ui-feature-poll-held" => (choice[:disabled] ? "" : nil),
                   "style" => "--cult-ui-feature-poll-percentage: #{percentage(choice)}%" }
        element_tag(:button, **element_attributes(:option, markup.merge(attrs).compact)) do
          safe_join([
            element_tag(:span, "", **element_attributes(:progress, { "aria-hidden" => "true" })),
            element_tag(:span, class: css(:content)) do
              safe_join([ indicator, (capture(&choice[:body]) if choice[:body]), text_column(choice),
                          percentage_tag(choice), track_tag ].compact)
            end
          ])
        end
      end

      def indicator
        shape = multiple ? "rounded-md" : "rounded-full"
        element_tag(:span, **element_attributes(:indicator, { "aria-hidden" => "true", "class" => "#{css(:indicator)} #{shape}" })) do
          render(Poetry::Ui::Icon::Component.new(name: :check, class: css(:check)))
        end
      end

      def text_column(choice)
        element_tag(:span, class: css(:text)) do
          safe_join([
            element_tag(:span, choice[:label], **element_attributes(:label)),
            (element_tag(:span, choice[:description], **element_attributes(:option_description)) if choice[:description].present?)
          ].compact)
        end
      end

      def percentage_tag(choice)
        element_tag(:span, "#{percentage(choice)}%", **element_attributes(:percentage, { "hidden" => (results? ? nil : true) }.compact))
      end

      # The small track, its fill as wide as the option's share.
      def track_tag
        return unless progress

        element_tag(:span, **element_attributes(:track, { "aria-hidden" => "true", "hidden" => (results? ? nil : true) }.compact)) do
          element_tag(:span, "", **element_attributes(:track_fill))
        end
      end

      def poll_footer
        return unless footer

        element_tag(:div, **element_attributes(:footer)) do
          safe_join([
            content_tag(:span, votes_text),
            element_tag(:span, **element_attributes(:confirmation, { "class" => css(:voted), "hidden" => (voted ? nil : true) }.compact)) do
              safe_join([ render(Poetry::Ui::Icon::Component.new(name: :check, class: css(:voted_icon))),
                          content_tag(:span, t("community.cult_ui_feature_poll.voted", default: "You voted")) ])
            end
          ])
        end
      end

      def submit_row
        return if submit.blank?

        button = Poetry::Ui::Button::Component.new(type: url.present? ? :submit : :button, class: css(:button),
                                                   disabled: selected_values.empty? || disabled || voted)
        element_tag(:div, **element_attributes(:submit, { "hidden" => (voted ? true : nil) }.compact)) do
          render(button) { content_tag(:span, submit_text, "data-slot": "cult-ui-feature-poll-submit-label") }
        end
      end

      # "677 votes", or "1 vote".
      def votes_text
        count = helpers.number_with_delimiter(total)
        return t("community.cult_ui_feature_poll.vote", count: count, default: "%{count} vote") if total == 1

        t("community.cult_ui_feature_poll.votes", count: count, default: "%{count} votes")
      end

      def submit_text
        return submit unless multiple && selected_values.any?

        counted_label.sub("%{count}", selected_values.size.to_s)
      end

      def hidden_inputs
        return if url.blank?

        element_tag(:div, **element_attributes(:inputs, { "hidden" => true })) do
          if multiple
            safe_join([ hidden_field_tag("#{input_name}[]", "", id: nil),
                        *selected_values.map { |chosen| hidden_field_tag("#{input_name}[]", chosen, id: nil) } ])
          else
            hidden_field_tag(input_name, selected_values.first.to_s, id: nil)
          end
        end
      end
    end
  end
end
