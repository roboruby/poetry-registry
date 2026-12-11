# frozen_string_literal: true

module Community
  module CultUiIntroDisclosure
    # A feature tour that walks a person through a few steps, in Poetry's
    # dialog on a screen 768 px wide or more and in Poetry's drawer below
    # (force_variant: pins one). The dialog's header reads "Feature Tour";
    # on its left the steps are tabs, a done step marked with a small
    # check, over the step's action, Skip all, Previous, Next (Done on the
    # last step) and "Don't show this again"; on its right the step's
    # picture fills the pane under a dark scrim with its title and full
    # description, or the title and description sit centred when the step
    # has no picture. A step change slides the left column's controls and
    # the picture out and the next ones in. The drawer stacks a progress
    # bar, the step's title, the tabs in two columns, the picture, the
    # short description and the action, with the buttons along its foot; a
    # horizontal swipe of more than 100 px goes to the next step (left) or
    # the previous one (right).
    #
    # The server renders every step, all but the first hidden, and the
    # tour closed. A button's command opens it (--open on the root's id)
    # unless the person chose "Don't show this again", which is kept in
    # localStorage under feature_<feature_id>_<desktop|mobile>, as the
    # original keeps it. Focus goes to Next when it opens and on every step;
    # the arrow keys move between steps; Escape closes it and focus returns
    # to the button that opened it. Done dispatches
    # community--cult-ui-intro-disclosure:complete and Skip all
    # community--cult-ui-intro-disclosure:skip.
    #
    # Adapted from cult-ui's intro-disclosure (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The React
    # version is a controlled component (open and setOpen) with onComplete
    # and onSkip callbacks; here a command opens it, open: opens it when
    # the page arrives, and the callbacks are the complete and skip events.
    #
    # @example A tour a button opens
    #   <%= poetry_button(command: "--open", commandfor: "product-tour") { "Take the tour" } %>
    #   <%= cult_ui_intro_disclosure(id: "product-tour", feature_id: "onboarding", steps: [
    #         { title: "Welcome", short_description: "What is new",
    #           full_description: "A quick look at what changed this month.",
    #           media: { type: :image, src: image_url("tour/welcome.png"), alt: "The new dashboard" } },
    #         { title: "Themes", short_description: "Make it yours",
    #           full_description: "Pick a theme in the settings.",
    #           action: { label: "Open settings", href: settings_path } }
    #       ]) %>
    # @example Opened when the page arrives, until the person turns it off
    #   <%= cult_ui_intro_disclosure(feature_id: "billing", open: true, show_progress_bar: false, steps: steps) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_intro_disclosure

      CONTROLLER = :"community--cult-ui-intro-disclosure"
      # The two presentations, and the force_variant: values.
      VARIANTS = %i[desktop mobile].freeze

      AGENT_RULES = [
        "steps: is an array of { title:, short_description:, full_description: }, each with an optional " \
        "action: { label:, href: } and media: { type: :image or :video, src:, alt: }.",
        "feature_id: names the localStorage key feature_<id>_<desktop|mobile> that \"Don't show this again\" sets.",
        "Open it with a button's command: poetry_button(command: \"--open\", commandfor: \"<its id>\"); open: true " \
        "opens it when the page arrives. Neither opens it once the person chose \"Don't show this again\"; " \
        "command: \"--forget\" clears that choice (value: \"desktop\" or \"mobile\" clears one).",
        "It is a dialog at 768 px and wider and a drawer below; force_variant: :desktop or :mobile pins one.",
        "Done dispatches community--cult-ui-intro-disclosure:complete, Skip all :skip, and an action with no " \
        "href: :action with { step }."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :feature_id
            value :variant, from: :forced_variant, if: -> { force_variant.present? }
            value :server_open, from: :open, if: :open
            action :command, on: :command
          end
        end
        on :panel do
          controller CONTROLLER do
            target :panel
            action :key, on: :keydown
            action :remember, on: :"poetry:checkbox:change"
          end
        end
        on :tab do
          controller CONTROLLER do
            target :tab
            action :select, on: :click
          end
        end
        on :block do
          controller(CONTROLLER) { target :block }
        end
        on :heading do
          controller(CONTROLLER) { target :heading }
        end
        %i[action spacer preview card title].each do |part|
          on part do
            controller(CONTROLLER) { target :step }
          end
        end
        on :next do
          controller CONTROLLER do
            target :next
            action :next, on: :click
          end
        end
        on :previous do
          controller CONTROLLER do
            target :previous
            action :previous, on: :click
          end
        end
        on :skip do
          controller(CONTROLLER) { action :skip, on: :click }
        end
        on :act do
          controller(CONTROLLER) { action :act, on: :click }
        end
      end

      option :steps, ActiveModel::Type::Value.new, required: true,
                                                    doc: "The steps, each { title:, short_description:, " \
                                                         "full_description:, action: { label:, href: }, media: " \
                                                         "{ type: :image or :video, src:, alt: } }; action and media " \
                                                         "are optional."
      option :feature_id, :string, required: true,
                                   doc: "Names the localStorage key feature_<id>_<desktop|mobile> that \"Don't show " \
                                        "this again\" sets to false."
      option :show_progress_bar, :boolean, default: true, doc: "Shows the bar of the steps done (in the dialog's " \
                                                                "header and above the drawer's title)."
      option :open, :boolean, default: false,
                              doc: "Opens the tour when the page arrives, unless the person chose \"Don't show this " \
                                   "again\"."
      option :force_variant, :symbol, doc: ":desktop for the dialog or :mobile for the drawer at every width; " \
                                           "by the window's width (768 px) when blank."

      validates :force_variant, inclusion: { in: VARIANTS }, allow_nil: true

      part "cult-ui-intro-disclosure", "The root: no box of its own; it holds the dialog and the drawer",
           states: { "data-feature-hidden" => { condition: "the person chose \"Don't show this again\": the " \
                                                           "variants turned off, space-separated (written by " \
                                                           "the controller)",
                                                values: [ "desktop", "mobile", "desktop mobile" ] } }
      part "cult-ui-intro-disclosure-panel", "One presentation: Poetry's dialog or Poetry's drawer",
           states: { "data-variant" => { condition: "always", values: VARIANTS.map(&:to_s) },
                     "data-swiping" => "a horizontal swipe is following the pointer" },
           vars: { "--cult-ui-intro-disclosure-swipe" => "how far a swipe has moved the drawer's content " \
                                                          "(written by the controller)" }
      part "cult-ui-intro-disclosure-band", "The dialog's progress bar, under its title on the muted header"
      part "cult-ui-intro-disclosure-body", "The dialog's two columns"
      part "cult-ui-intro-disclosure-aside", "The left column"
      part "cult-ui-intro-disclosure-column", "The left column's stack: the tabs over the step's controls"
      part "cult-ui-intro-disclosure-tabs-frame", "The room round the dialog's tabs"
      part "cult-ui-intro-disclosure-tabs", "The step tabs; in the dialog they rise in as it opens"
      part "cult-ui-intro-disclosure-tab", "A step's tab: it goes to the step",
           states: { "data-active" => "the step shown", "data-completed" => "the step is done: its check shows" }
      part "cult-ui-intro-disclosure-tab-title", "A tab's title"
      part "cult-ui-intro-disclosure-tab-description", "A tab's short description, from 768 px"
      part "cult-ui-intro-disclosure-check", "A done tab's check, at its top right"
      part "cult-ui-intro-disclosure-check-dot", "The check's round mark"
      part "cult-ui-intro-disclosure-check-icon", "The check's glyph"
      part "cult-ui-intro-disclosure-block", "The dialog's step controls; they slide out and in on a step change",
           states: { "data-transition" => { condition: "while a step change runs", values: %w[leaving entering] },
                     "data-direction" => { condition: "while a step change runs", values: %w[forward back] } }
      part "cult-ui-intro-disclosure-actions", "Holds each step's action"
      part "cult-ui-intro-disclosure-action", "A step's action, hidden unless it is the step shown"
      part "cult-ui-intro-disclosure-spacer", "The room a step with no action keeps in the dialog"
      part "cult-ui-intro-disclosure-action-label", "A link action's words and its glyph"
      part "cult-ui-intro-disclosure-nav", "Skip all, then Previous and Next"
      part "cult-ui-intro-disclosure-moves", "Previous and Next"
      part "cult-ui-intro-disclosure-next-label", "Next's words, hidden on the last step"
      part "cult-ui-intro-disclosure-done-label", "Done's words, shown on the last step"
      part "cult-ui-intro-disclosure-remember", "The dialog's \"Don't show this again\" checkbox and its label"
      part "cult-ui-intro-disclosure-foot-remember", "The drawer's \"Don't show this again\" checkbox and its label"
      part "cult-ui-intro-disclosure-remember-label", "The checkbox's label"
      part "cult-ui-intro-disclosure-stage", "The dialog's right column, where the step's picture shows"
      part "cult-ui-intro-disclosure-preview", "A step's picture and words, hidden unless it is the step shown",
           states: { "data-transition" => { condition: "while it comes or goes", values: %w[leaving entering] },
                     "data-direction" => { condition: "while it comes or goes", values: %w[forward back] } }
      part "cult-ui-intro-disclosure-media", "A picture's dark pane"
      part "cult-ui-intro-disclosure-rise", "The picture's box; it rises into place after a step comes in"
      part "cult-ui-intro-disclosure-image", "A step's image, covering the pane"
      part "cult-ui-intro-disclosure-video", "A step's video, covering the pane"
      part "cult-ui-intro-disclosure-scrim", "The dark gradient over the picture"
      part "cult-ui-intro-disclosure-caption", "The title and full description over the picture; they rise in " \
                                               "with it"
      part "cult-ui-intro-disclosure-caption-title", "The step's title over the picture"
      part "cult-ui-intro-disclosure-caption-text", "The full description over the picture, from 768 px"
      part "cult-ui-intro-disclosure-plain", "A step with no picture: its words centred"
      part "cult-ui-intro-disclosure-plain-words", "The centred words; they rise in after a step comes in"
      part "cult-ui-intro-disclosure-plain-title", "The centred title"
      part "cult-ui-intro-disclosure-plain-text", "The centred full description"
      part "cult-ui-intro-disclosure-frame", "The drawer's content, 768 px at most and centred"
      part "cult-ui-intro-disclosure-head", "The drawer's progress bar and title"
      part "cult-ui-intro-disclosure-heading", "The drawer's title, the step's; it names the drawer"
      part "cult-ui-intro-disclosure-title", "One step's title in the drawer's heading, hidden unless shown"
      part "cult-ui-intro-disclosure-scroller", "The drawer's scrolling middle"
      part "cult-ui-intro-disclosure-sheet", "The drawer's tabs, picture and step card"
      part "cult-ui-intro-disclosure-grid", "The drawer's tabs, two to a row"
      part "cult-ui-intro-disclosure-window", "The drawer's 16:9 frame round the picture"
      part "cult-ui-intro-disclosure-card", "A step's short description and action in the drawer"
      part "cult-ui-intro-disclosure-card-text", "The card's short description"
      part "cult-ui-intro-disclosure-foot", "The drawer's buttons and checkbox along its foot"
      part "cult-ui-intro-disclosure-foot-nav", "The drawer's Skip all, then Previous and Next"

      # Checks the steps.
      # @api private
      def before_render
        raise ArgumentError, "steps: takes at least one step" unless steps.is_a?(Array) && steps.any?
        raise ArgumentError, "feature_id: is required" if feature_id.blank?

        step_list.each_with_index do |step, index|
          raise ArgumentError, "steps: step #{index + 1} needs a title:" if step[:title].blank?
          raise ArgumentError, "steps: step #{index + 1}'s action needs a label:" if step[:action] && step[:action][:label].blank?
          raise ArgumentError, "steps: step #{index + 1}'s media needs a src:" if step[:media] && step[:media][:src].blank?
        end
      end

      # The steps with symbol keys, action and media as hashes or nil.
      #
      # @return [Array<Hash>]
      def step_list
        @step_list ||= steps.map do |given|
          step = given.to_h.transform_keys(&:to_sym)
          step[:action] = step[:action]&.to_h&.transform_keys(&:to_sym)
          step[:media] = step[:media]&.to_h&.transform_keys(&:to_sym)
          step
        end
      end

      # Whether the dialog is rendered.
      # @api private
      def desktop? = force_variant.nil? || force_variant == :desktop

      # Whether the drawer is rendered.
      # @api private
      def mobile? = force_variant.nil? || force_variant == :mobile

      # The root: its id is what a button's commandfor names.
      def root_attributes
        super({ "id" => instance_id })
      end

      # A presentation's wrapper.
      # @api private
      def panel_attributes(variant)
        element_attributes(:panel, { "data-variant" => variant.to_s })
      end

      # Poetry's dialog, which the root renders on a wide screen.
      # @api private
      def dialog
        Poetry::Ui::Dialog::Component.new(content_class: css(:dialog_content), id: "#{instance_id}-dialog")
      end

      # Poetry's drawer, which the root renders below 768 px.
      # @api private
      def drawer
        Poetry::Ui::Drawer::Component.new(direction: :down, show_swipe_handle: true, id: "#{instance_id}-drawer")
      end

      # The dialog's name, and the drawer's before its script names it by
      # the step.
      # @api private
      def tour_title = t("community.cult_ui_intro_disclosure.title", default: "Feature Tour")

      # The bar of the steps done, at the first step.
      # @api private
      def progress_bar(part)
        render(Poetry::Ui::Progress::Component.new(value: 1, max: step_list.size, show_label: false, show_value: false,
                                                   label: t("community.cult_ui_intro_disclosure.progress",
                                                            default: "Tour progress"),
                                                   class: css(part)))
      end

      # A step's tab: the first is shown and done.
      # @api private
      def tab(step, index)
        title = step[:title].to_s
        done = t("community.cult_ui_intro_disclosure.completed", default: "%{title} (completed)", title: title)
        attributes = { "type" => "button", "data-index" => index, "data-label" => title, "data-done-label" => done,
                       "aria-label" => index.zero? ? done : title, "aria-current" => ("step" if index.zero?),
                       "data-active" => ("" if index.zero?), "data-completed" => ("" if index.zero?) }
        element_tag(:button, **element_attributes(:tab, attributes.compact)) do
          parts = [ element_tag(:span, title, **element_attributes(:tab_title)) ]
          parts << element_tag(:span, step[:short_description].to_s, **element_attributes(:tab_description))
          parts << check
          safe_join(parts)
        end
      end

      # The dialog's action for a step, or the room it keeps without one.
      # @api private
      def desktop_action(step, index)
        action = step[:action]
        return element_tag(:div, "", **step_attributes(:spacer, index)) unless action

        button = if action[:href].present?
                   link_button(action, variant: :link, size: :sm, class: css(:action_link))
        else
                   act_button(action, index, variant: :secondary, size: :sm, class: css(:action_button))
        end
        element_tag(:div, button, **step_attributes(:action, index))
      end

      # The drawer's card for a step: its short description and action.
      # @api private
      def card(step, index)
        parts = [ element_tag(:p, step[:short_description].to_s, **element_attributes(:card_text)) ]
        if (action = step[:action])
          parts << if action[:href].present?
                     link_button(action, variant: :outline, class: css(:card_link))
          else
                     act_button(action, index, class: css(:card_button))
          end
        end
        element_tag(:div, safe_join(parts), **step_attributes(:card, index))
      end

      # A step's picture, or its words centred when it has none.
      # @api private
      def preview(step, index)
        element_tag(:div, step[:media] ? media_pane(step) : plain_pane(step), **step_attributes(:preview, index))
      end

      # One step's title in the drawer's heading.
      # @api private
      def heading_title(step, index)
        element_tag(:span, step[:title].to_s, **step_attributes(:title, index))
      end

      # The drawer's heading: the step's title, which names the drawer.
      # @api private
      def heading_attributes
        element_attributes(:heading, { "id" => "#{instance_id}-heading" })
      end

      # Skip all: closes the tour and dispatches skip.
      # @api private
      def skip_button
        render(Poetry::Ui::Button::Component.new(variant: :ghost, class: css(:skip), **stimulus_attributes_for(:skip))) do
          t("community.cult_ui_intro_disclosure.skip", default: "Skip all")
        end
      end

      # Previous: hidden on the first step.
      # @api private
      def previous_button
        render(Poetry::Ui::Button::Component.new(variant: :ghost, size: :sm, class: css(:previous), hidden: true,
                                                 **stimulus_attributes_for(:previous))) do
          t("community.cult_ui_intro_disclosure.previous", default: "Previous")
        end
      end

      # Next, which reads Done on the last step.
      # @api private
      def next_button
        last = step_list.size == 1
        render(Poetry::Ui::Button::Component.new(size: :sm, class: css(:next), **stimulus_attributes_for(:next))) do
          safe_join([
                      element_tag(:span, t("community.cult_ui_intro_disclosure.next", default: "Next"),
                                  **element_attributes(:next_label, { "hidden" => (true if last) }.compact)),
                      element_tag(:span, t("community.cult_ui_intro_disclosure.done", default: "Done"),
                                  **element_attributes(:done_label, { "hidden" => (true unless last) }.compact))
                    ])
        end
      end

      # "Don't show this again": a checkbox and its label.
      # @api private
      def remember(variant)
        id = "#{instance_id}-#{variant}-remember"
        element_tag(:div, **element_attributes(variant == :desktop ? :remember : :foot_remember)) do
          safe_join([
                      render(Poetry::Ui::Checkbox::Component.new(id: id)),
                      element_tag(:label, t("community.cult_ui_intro_disclosure.remember", default: "Don't show this again"),
                                  **element_attributes(:remember_label, { "for" => id }))
                    ])
        end
      end

      private

      def instance_id = @instance_id ||= poetry_instance_id("cult-ui-intro-disclosure")

      def forced_variant = force_variant.to_s

      # A part that belongs to one step: only the first step's shows.
      def step_attributes(part, index)
        element_attributes(part, { "data-index" => index, "hidden" => (true unless index.zero?) }.compact)
      end

      def check
        element_tag(:span, **element_attributes(:check, { "aria-hidden" => "true" })) do
          element_tag(:span, **element_attributes(:check_dot)) do
            render(Poetry::Ui::Icon::Component.new(name: :check, class: css(:check_icon)))
          end
        end
      end

      def link_button(action, **options)
        render(Poetry::Ui::Button::Component.new(href: action[:href], target: "_blank", rel: "noopener noreferrer",
                                                 **options)) do
          element_tag(:span, **element_attributes(:action_label)) do
            safe_join([ action[:label].to_s, render(Poetry::Ui::Icon::Component.new(name: :"external-link",
                                                                                   class: css(:action_icon))) ])
          end
        end
      end

      def act_button(action, index, **options)
        render(Poetry::Ui::Button::Component.new(**options, "data-index" => index, **stimulus_attributes_for(:act))) do
          action[:label].to_s
        end
      end

      def media_pane(step)
        media = step[:media]
        shown = if media[:type].to_s == "video"
                  element_tag(:video, "", **element_attributes(:video, { "src" => media[:src], "controls" => true }))
        else
                  element_tag(:img, **element_attributes(:image, { "src" => media[:src], "alt" => media[:alt].to_s, "draggable" => "false" }))
        end
        caption = element_tag(:div, **element_attributes(:caption)) do
          safe_join([ element_tag(:h3, step[:title].to_s, **element_attributes(:caption_title)),
                      element_tag(:p, step[:full_description].to_s, **element_attributes(:caption_text)) ])
        end
        element_tag(:div, **element_attributes(:media)) do
          safe_join([ element_tag(:div, shown, **element_attributes(:rise)), element_tag(:div, "", **element_attributes(:scrim)),
                      caption ])
        end
      end

      def plain_pane(step)
        element_tag(:div, **element_attributes(:plain)) do
          element_tag(:div, **element_attributes(:plain_words)) do
            safe_join([ element_tag(:h3, step[:title].to_s, **element_attributes(:plain_title)),
                        element_tag(:p, step[:full_description].to_s, **element_attributes(:plain_text)) ])
          end
        end
      end
    end
  end
end
