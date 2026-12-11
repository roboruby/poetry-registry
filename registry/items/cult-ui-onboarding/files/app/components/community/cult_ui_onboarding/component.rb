# frozen_string_literal: true

module Community
  module CultUiOnboarding
    # A multi-step onboarding card: a centred header with the step's title,
    # its description and a row of dots (or pills) for the steps, the step's
    # own content, and Back and Next along the foot, Next reading the
    # complete label on the last step. A step holds what with_step's block
    # renders, and the component's parts build the usual content: a feature
    # carousel (tabs beside a picture that follows the chosen tab, each tab
    # a sub-step Next walks before it leaves the step), questions (titled
    # choice groups, one shown at a time), a choice group alone, and a
    # numbered tips list beside a picture.
    #
    # The server renders every step, the current one shown and the rest
    # hidden, with Back disabled on the first step's first tab and Next
    # disabled while a required choice is not made. The controller moves
    # between steps and tabs, keeps the dots, the buttons and the questions
    # in step, moves a choice that advances on after 0.3 s (to the next
    # question, or to the next step), and points the dialog it sits in at
    # the shown step's title. Next dispatches community--cult-ui-onboarding:
    # change with { step, subStep }; the complete button dispatches
    # community--cult-ui-onboarding:complete and closes the Poetry dialog,
    # sheet or drawer the card sits in, which brings it back to its first
    # step for the next opening.
    #
    # Adapted from cult-ui's onboarding (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The original
    # is a set of headless primitives (Onboarding with Step, StepIndicator,
    # Header and Navigation, FeatureCarousel, ChoiceGroup, TipsList) that a
    # page lays out and wires with callbacks; here one component renders the
    # header, the indicator and the navigation itself, the parts carry the
    # look the original's demo gives them, a choice's advance and Next's
    # gate are options in place of the demo's own state, and the callbacks
    # are the change and complete events.
    #
    # @example A two-step onboarding in a dialog
    #   <%= poetry_dialog(show_close_button: false) do |dialog| %>
    #     <% dialog.with_trigger(variant: :outline) { "Get started" } %>
    #     <% dialog.with_title { "Welcome" } %>
    #     <%= cult_ui_onboarding(complete_label: "Done") do |onboarding| %>
    #       <% onboarding.with_step(title: "Welcome", description: "What you can do here") do %>
    #         <%= onboarding.feature_carousel([
    #               { icon: :"book-open", title: "Read", description: "Every guide in one place.", image: image_url("read.png") },
    #               { icon: :download, title: "Export", description: "Take it with you.", image: image_url("export.png") }
    #             ]) %>
    #       <% end %>
    #       <% onboarding.with_step(title: "About you", description: "So we can tailor it") do %>
    #         <%= onboarding.questions([
    #               { title: "What do you do?", name: "role", label: "Select your role",
    #                 choices: [ { value: "design", label: "Design", icon: :palette }, { value: "code", label: "Code" } ] },
    #               { title: "What do you want?", name: "goal", label: "Select your goal", required: true,
    #                 choices: [ { value: "learn", label: "Learn" }, { value: "ship", label: "Ship" } ] }
    #             ]) %>
    #       <% end %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_onboarding

      CONTROLLER = :"community--cult-ui-onboarding"
      # The indicator's looks.
      INDICATORS = %i[dots pills].freeze
      # The grids a choice group lays its choices out in.
      COLUMNS = [ 2, 3 ].freeze
      # Marks a choice group whose choice moves on after 0.3 s.
      ADVANCE = "data-cult-ui-onboarding-advance"
      # Marks a choice group Next waits for.
      REQUIRED = "data-cult-ui-onboarding-required"

      AGENT_RULES = [
        "Each with_step(title:, description:) { ... } is a step; its block is the step's content, usually one of " \
        "the parts: feature_carousel(features), questions(list), choice_group(...) or tips(items, image:).",
        "feature_carousel takes [{ icon:, title:, description:, image:, alt: }]: its tabs are the step's sub-steps, " \
        "which Next walks before it leaves the step and Back returns to from the step after.",
        "questions takes [{ title:, name:, label:, choices:, value:, required:, columns: }], one shown at a time; a " \
        "choice moves on after 0.3 s, the last question's to the next step. A choice is { value:, label:, icon: }.",
        "required: true on a choice group (or a question) keeps Next disabled on its step until something is chosen.",
        "Put it in poetry_dialog(show_close_button: false): the step's title names the dialog, the dialog's own " \
        "header is not drawn, and the complete button closes it.",
        "Listen for community--cult-ui-onboarding:change ({ step, subStep }) and :complete; a choice is a native " \
        "radio, so its change event bubbles and a surrounding form posts it under name:."
      ].freeze

      REQUIRED_SLOTS = { step: "at least one step" }.freeze

      renders_many :steps,
                   doc: "One step: title: and description: head it while it shows; the block is its content. " \
                        "class: and other attributes land on the step's element.",
                   renders: lambda { |title: nil, description: nil, **attributes, &block|
                     number = step_records.size + 1
                     step_records << { title: title, description: description, gated: false }
                     @rendering_step = number
                     inner = block ? block.call : ""
                     @rendering_step = nil
                     element_tag(:div, inner, **step_attributes(number, attributes))
                   }

      use_stimulus do
        on :root do
          controller(CONTROLLER) { register }
        end
        %i[heading indicator dot step image question].each do |part|
          on part do
            controller(CONTROLLER) { target part }
          end
        end
        on :tab do
          controller CONTROLLER do
            target :tab
            action :select, on: :click
            action :key, on: :keydown
          end
        end
        on :group do
          controller CONTROLLER do
            target :group
            action :choose, on: :change
          end
        end
        on :question_back do
          controller(CONTROLLER) { action :previous_question, on: :click }
        end
        on :back do
          controller CONTROLLER do
            target :back
            action :back, on: :click
          end
        end
        on :next do
          controller CONTROLLER do
            target :next
            action :next, on: :click
          end
        end
        on :complete do
          controller CONTROLLER do
            target :complete
            action :complete, on: :click
          end
        end
      end

      option :step, :integer, default: 1, doc: "The step shown when the page arrives, from 1."
      option :sub_step, :integer, default: 0,
                                  doc: "The tab of that step's feature carousel shown when the page arrives, from 0."
      option :indicator, :symbol, default: :dots, doc: "The step indicator: :dots or :pills."
      option :back_label, :string, doc: "The back button's words; \"Back\" when blank."
      option :next_label, :string, doc: "The next button's words; \"Next\" when blank."
      option :complete_label, :string, doc: "The last step's button's words; \"Start Creating\" when blank."

      validates :indicator, inclusion: { in: INDICATORS }

      part "cult-ui-onboarding", "The root: a bordered card on the background",
           states: { "data-state" => "the step shown, step-1, step-2 and on (written by the controller)" }
      part "cult-ui-onboarding-header", "The centred header: the steps' headings over the indicator"
      part "cult-ui-onboarding-heading", "One step's title and description, hidden unless it is the step shown"
      part "cult-ui-onboarding-title", "A step's title"
      part "cult-ui-onboarding-description", "A step's description"
      part "cult-ui-onboarding-indicator-frame", "The room above the indicator"
      part "cult-ui-onboarding-indicator", "The step indicator, a progress bar of the steps"
      part "cult-ui-onboarding-dot", "A step's dot or pill",
           states: { "data-state" => { condition: "always", values: %w[active completed inactive] } }
      part "cult-ui-onboarding-steps", "The room the steps take, 280 px tall at least"
      part "cult-ui-onboarding-step", "One step's content, hidden unless it is the step shown",
           states: { "data-state" => { condition: "always", values: %w[active inactive] } }
      part "cult-ui-onboarding-navigation", "The back button and the next or complete button"
      part "cult-ui-onboarding-feature", "feature_carousel: the tabs beside the picture"
      part "cult-ui-onboarding-tabs", "The feature tabs"
      part "cult-ui-onboarding-tab", "A feature's tab: its icon, its title and, while chosen, its description",
           states: { "data-state" => { condition: "always", values: %w[active inactive] } }
      part "cult-ui-onboarding-tab-icon", "A tab's icon"
      part "cult-ui-onboarding-tab-text", "A tab's title and description"
      part "cult-ui-onboarding-tab-title", "A tab's title"
      part "cult-ui-onboarding-tab-description", "A tab's description, shown while the tab is chosen"
      part "cult-ui-onboarding-stage", "The column the picture sits in"
      part "cult-ui-onboarding-frame", "The picture's 4:3 frame"
      part "cult-ui-onboarding-image", "A feature's picture, hidden unless its tab is chosen"
      part "cult-ui-onboarding-question", "questions: one question, hidden unless it is the one shown"
      part "cult-ui-onboarding-question-head", "A question's number and title"
      part "cult-ui-onboarding-question-number", "A question's number"
      part "cult-ui-onboarding-question-title", "A question's title"
      part "cult-ui-onboarding-question-foot", "The way back to the question before, and where the question is"
      part "cult-ui-onboarding-question-note", "\"Question 1 of 2\""
      part "cult-ui-onboarding-group", "choice_group: the choices, a radio group in a grid"
      part "cult-ui-onboarding-choice", "A choice: a label round its hidden radio",
           states: { "data-state" => { condition: "always", values: %w[selected unselected] } }
      part "cult-ui-onboarding-choice-input", "A choice's radio, visually hidden"
      part "cult-ui-onboarding-choice-icon", "A choice's icon"
      part "cult-ui-onboarding-choice-label", "A choice's words"
      part "cult-ui-onboarding-tips", "tips: the list beside the picture"
      part "cult-ui-onboarding-tips-body", "The column the list sits in"
      part "cult-ui-onboarding-tips-list", "The list and its title"
      part "cult-ui-onboarding-tips-title", "The list's title"
      part "cult-ui-onboarding-tips-items", "The numbered list"
      part "cult-ui-onboarding-tip", "A tip"
      part "cult-ui-onboarding-tip-number", "A tip's number"
      part "cult-ui-onboarding-tip-text", "A tip's words"
      part "cult-ui-onboarding-tips-stage", "The column the tips' picture sits in"
      part "cult-ui-onboarding-tips-frame", "The tips' picture's frame, 16:9 and 4:3 from 768 px"
      part "cult-ui-onboarding-tips-image", "The tips' picture"

      # Checks the steps.
      # @api private
      def before_render
        raise ArgumentError, "CultUiOnboarding requires a with_step block" if steps.empty?
      end

      # A feature carousel: the features as tabs beside the chosen one's
      # picture. Its tabs are the step's sub-steps.
      #
      # @param features [Array<Hash>] each { icon:, title:, description:, image:, alt: }; alt: defaults to the title
      # @param label [String, nil] the tabs' name; "Features" when blank
      # @return [ActiveSupport::SafeBuffer] the carousel
      def feature_carousel(features, label: nil)
        list = Array(features).map { _1.to_h.transform_keys(&:to_sym) }
        raise ArgumentError, "CultUiOnboarding feature_carousel takes at least one feature" if list.empty?

        chosen = carousel_index(list.size)
        tabs = list.each_with_index.map { |feature, index| feature_tab(feature, index, index == chosen) }
        name = label.presence || t("community.cult_ui_onboarding.features", default: "Features")
        parts = [ element_tag(:div, safe_join(tabs), **element_attributes(:tabs, { "role" => "tablist", "aria-label" => name })) ]
        if list.any? { _1[:image].present? }
          images = list.each_with_index.filter_map do |feature, index|
            next if feature[:image].blank?

            element_tag(:img, **element_attributes(:image, { "src" => feature[:image], "alt" => (feature[:alt] || feature[:title]).to_s,
                                                             "data-index" => index, "hidden" => (true unless index == chosen) }.compact))
          end
          parts << element_tag(:div, element_tag(:div, safe_join(images), **element_attributes(:frame)), **element_attributes(:stage))
        end
        element_tag(:div, safe_join(parts), **element_attributes(:feature))
      end

      # Questions, one shown at a time: each a numbered title over a choice
      # group, with where it is under it and, after the first, a way back.
      # A choice moves on after 0.3 s, the last question's to the next step.
      # The step opens on its first question, or on its last when that one
      # is answered.
      #
      # @param list [Array<Hash>] each { title:, name:, label:, choices:, value:, required:, columns:, advance: }
      # @return [ActiveSupport::SafeBuffer] the questions
      def questions(list)
        list = Array(list).map { _1.to_h.transform_keys(&:to_sym) }
        raise ArgumentError, "CultUiOnboarding questions takes at least one question" if list.empty?

        shown = list.last[:value].present? ? list.size - 1 : 0
        safe_join(list.each_with_index.map { |question, index| question(question, index, list.size, index == shown) })
      end

      # A choice group: radios a person picks one of, each a bordered card
      # with an optional icon, two to a row (three from 768 px with
      # columns: 3).
      #
      # @param name [String] the radios' form name
      # @param choices [Array<Hash>] each { value:, label:, icon: }
      # @param label [String, nil] the group's accessible name; name: when blank
      # @param value [String, nil] the choice picked when the page arrives
      # @param required [Boolean] keeps Next disabled on the step until something is picked
      # @param columns [Integer] 2, or 3 from 768 px
      # @param advance [Boolean] a choice moves on after 0.3 s
      # @return [ActiveSupport::SafeBuffer] the group
      def choice_group(name:, choices:, label: nil, value: nil, required: false, columns: 2, advance: false)
        raise ArgumentError, "CultUiOnboarding choice_group columns: is 2 or 3" unless COLUMNS.include?(columns)

        picked = value.presence&.to_s
        step_records[@rendering_step - 1][:gated] = true if required && picked.nil? && @rendering_step
        cards = Array(choices).map { |choice| choice(choice.to_h.transform_keys(&:to_sym), name, picked) }
        attributes = { "role" => "radiogroup", "aria-label" => (label.presence || name).to_s,
                       "class" => classnames(css(:group), (css(:group_wide) if columns == 3)),
                       ADVANCE => ("" if advance), REQUIRED => ("" if required), "aria-required" => ("true" if required) }
        element_tag(:div, safe_join(cards), **element_attributes(:group, attributes.compact))
      end

      # A numbered tips list, titled, beside a picture when image: is given.
      #
      # @param items [Array<String>] the tips, numbered from 1
      # @param title [String, nil] the list's title; "Tips" when blank
      # @param image [String, nil] the picture's address
      # @param alt [String] the picture's alternative text
      # @return [ActiveSupport::SafeBuffer] the tips
      def tips(items, title: nil, image: nil, alt: "")
        heading = title.presence || t("community.cult_ui_onboarding.tips", default: "Tips")
        title_id = "#{instance_id}-tips-#{@rendering_step || 0}"
        rows = Array(items).each_with_index.map do |text, index|
          element_tag(:li, **element_attributes(:tip)) do
            safe_join([ element_tag(:span, (index + 1).to_s, **element_attributes(:tip_number, { "aria-hidden" => "true" })),
                        element_tag(:p, text.to_s, **element_attributes(:tip_text)) ])
          end
        end
        list = element_tag(:div, **element_attributes(:tips_list)) do
          safe_join([ element_tag(:p, heading, **element_attributes(:tips_title, { "id" => title_id })),
                      element_tag(:ol, safe_join(rows), **element_attributes(:tips_items, { "aria-labelledby" => title_id })) ])
        end
        parts = [ element_tag(:div, list, **element_attributes(:tips_body)) ]
        if image.present?
          picture = element_tag(:img, **element_attributes(:tips_image, { "src" => image, "alt" => alt.to_s }))
          parts << element_tag(:div, element_tag(:div, picture, **element_attributes(:tips_frame)), **element_attributes(:tips_stage))
        end
        element_tag(:div, safe_join(parts), **element_attributes(:tips))
      end

      # The step shown when the page arrives.
      # @api private
      def current_step = step.to_i.clamp(1, [ steps.size, 1 ].max)

      # The root: its id, and the step it shows.
      def root_attributes
        super({ "id" => instance_id, "data-state" => "step-#{current_step}" })
      end

      # What each step was given: its title, description and whether a
      # required choice is still to be made.
      # @api private
      def step_records = @step_records ||= []

      # A step's heading: its title and description.
      # @api private
      def heading(record, number)
        element_tag(:div, **element_attributes(:heading, { "data-step" => number, "hidden" => (true unless number == current_step) }.compact)) do
          parts = []
          parts << element_tag(:h2, record[:title].to_s, **element_attributes(:title, { "id" => "#{instance_id}-step-#{number}-title" })) if record[:title].present?
          if record[:description].present?
            parts << element_tag(:p, record[:description].to_s, **element_attributes(:description, { "id" => "#{instance_id}-step-#{number}-description" }))
          end
          safe_join(parts)
        end
      end

      # The step indicator: a progress bar of the steps, a dot each.
      # @api private
      def step_indicator
        total = steps.size
        dots = (1..total).map do |number|
          state = if number == current_step then "active" elsif number < current_step then "completed" else "inactive" end
          element_tag(:div, "", **element_attributes(:dot, { "data-state" => state, "aria-current" => ("step" if state == "active"),
                                                              "data-label" => step_label(number, total),
                                                              "class" => classnames(css(:dot), css(:"dot_#{indicator}")) }.compact))
        end
        element_tag(:div, safe_join(dots), **element_attributes(:indicator, { "role" => "progressbar", "aria-valuemin" => 1, "aria-valuemax" => total,
                                                                                "aria-valuenow" => current_step,
                                                                                "aria-label" => step_label(current_step, total),
                                                                                "data-variant" => indicator.to_s }))
      end

      # Back: disabled on the first step's first tab.
      # @api private
      def back_button
        first = current_step == 1 && (@first_carousel_index || 0).zero?
        render(Poetry::Ui::Button::Component.new(variant: :outline, disabled: first, class: css(:back), **stimulus_attributes_for(:back))) do
          back_label.presence || t("community.cult_ui_onboarding.back", default: "Back")
        end
      end

      # Next: hidden on the last step, disabled while the step's required
      # choice is not made.
      # @api private
      def next_button
        last = current_step == steps.size
        gated = step_records[current_step - 1]&.fetch(:gated)
        render(Poetry::Ui::Button::Component.new(disabled: gated || false, hidden: last, class: css(:next), **stimulus_attributes_for(:next))) do
          next_label.presence || t("community.cult_ui_onboarding.next", default: "Next")
        end
      end

      # The complete button: shown on the last step.
      # @api private
      def complete_button
        last = current_step == steps.size
        render(Poetry::Ui::Button::Component.new(hidden: !last, class: css(:next), **stimulus_attributes_for(:complete))) do
          complete_label.presence || t("community.cult_ui_onboarding.complete", default: "Start Creating")
        end
      end

      # The navigation's name.
      # @api private
      def navigation_attributes
        element_attributes(:navigation, { "aria-label" => t("community.cult_ui_onboarding.navigation", default: "Onboarding navigation") })
      end

      private

      def instance_id = @instance_id ||= poetry_instance_id("cult-ui-onboarding")

      def step_attributes(number, attributes)
        attributes = attributes.dup
        given = attributes.delete(:class) || attributes.delete("class")
        current = number == current_step
        own = { "data-step" => number, "data-state" => (current ? "active" : "inactive"), "hidden" => (true unless current),
                "class" => classnames(css(:step), given) }.compact
        element_attributes(:step, own.merge(attributes.transform_keys(&:to_s)))
      end

      def step_label(number, total)
        t("community.cult_ui_onboarding.step_of", default: "Step %{current} of %{total}", current: number, total: total)
      end

      # The tab a carousel shows first: sub_step: in the step shown, the
      # first elsewhere.
      def carousel_index(count)
        index = @rendering_step == current_step ? sub_step.to_i.clamp(0, count - 1) : 0
        @first_carousel_index = index if @rendering_step == current_step
        index
      end

      def feature_tab(feature, index, chosen)
        attributes = { "type" => "button", "role" => "tab", "aria-selected" => chosen.to_s, "tabindex" => (chosen ? 0 : -1),
                       "data-index" => index, "data-state" => (chosen ? "active" : "inactive") }
        element_tag(:button, **element_attributes(:tab, attributes)) do
          parts = []
          parts << render(Poetry::Ui::Icon::Component.new(name: feature[:icon], class: css(:tab_icon))) if feature[:icon].present?
          text = safe_join([ element_tag(:span, feature[:title].to_s, **element_attributes(:tab_title)),
                             element_tag(:span, feature[:description].to_s, **element_attributes(:tab_description)) ])
          parts << element_tag(:span, text, **element_attributes(:tab_text))
          safe_join(parts)
        end
      end

      def question(question, index, count, shown)
        number = index + 1
        head = element_tag(:div, **element_attributes(:question_head)) do
          safe_join([ element_tag(:span, number.to_s, **element_attributes(:question_number, { "aria-hidden" => "true" })),
                      element_tag(:span, question[:title].to_s, **element_attributes(:question_title)) ])
        end
        group = choice_group(name: question[:name], choices: question[:choices], label: question[:label] || question[:title],
                             value: question[:value], required: question[:required] || false, columns: question[:columns] || 2,
                             advance: question.fetch(:advance, true))
        note = element_tag(:p, t("community.cult_ui_onboarding.question_of", default: "Question %{number} of %{total}", number: number, total: count),
                           **element_attributes(:question_note))
        foot = if index.zero?
                 note
        else
                 element_tag(:div, safe_join([ question_back(number - 1), note ]), **element_attributes(:question_foot))
        end
        element_tag(:div, safe_join([ head, group, foot ]),
                    **element_attributes(:question, { "data-index" => index, "hidden" => (true unless shown) }.compact))
      end

      def question_back(number)
        render(Poetry::Ui::Button::Component.new(variant: :ghost, size: :sm, class: css(:question_back), **stimulus_attributes_for(:question_back))) do
          safe_join([ render(Poetry::Ui::Icon::Component.new(name: :"arrow-left", class: css(:question_back_icon))),
                      t("community.cult_ui_onboarding.back_to_question", default: "Back to question %{number}", number: number) ])
        end
      end

      def choice(choice, name, picked)
        value = choice[:value].to_s
        checked = picked == value
        input = element_tag(:input, **element_attributes(:choice_input, { "type" => "radio", "name" => name.to_s, "value" => value,
                                                                          "checked" => (true if checked) }.compact))
        parts = [ input ]
        parts << render(Poetry::Ui::Icon::Component.new(name: choice[:icon], class: css(:choice_icon))) if choice[:icon].present?
        parts << element_tag(:span, choice[:label].to_s, **element_attributes(:choice_label))
        element_tag(:label, safe_join(parts), **element_attributes(:choice, { "data-state" => (checked ? "selected" : "unselected") }))
      end
    end
  end
end
