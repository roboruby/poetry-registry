# frozen_string_literal: true

module Community
  module CultUiWizardExpandable
    # A step wizard that grows out of its own step rail: a row of numbered
    # step tabs that scrolls sideways when the steps outrun its width, and a
    # panel that springs open under it to the pressed step's title,
    # description, content and a Back and Next (Finish on the last step)
    # footer. A forward move is allowed only when the step being left is
    # valid: every field in it passes the browser's constraint validation
    # (required, type, pattern, minlength), a field marked
    # aria-required="true" is not blank, and a field with
    # data-cult-ui-wizard-expandable-min-words holds that many words. A
    # blocked move focuses the step's first invalid field, and Next stays
    # disabled while the step is invalid, checked again on every input.
    # Back and earlier tabs move without validation. Pressing the open tab,
    # Escape inside the wizard or a press outside it springs the panel
    # shut; any tab opens a closed wizard directly. Every step is rendered
    # on the server, hidden but for the open one, so what is typed stays
    # through a close and a reopen.
    #
    # Moving between open steps fades the old step up and out, then the
    # new step's title, description, content and footer rise in one after
    # another while the panel springs to the new height; the rail glides to
    # show the step beyond the new one in the direction of travel. The tabs
    # are arrow-key, Home and End navigable, moving with the same checks.
    #
    # Events, all on the root: community--cult-ui-wizard-expandable:navigate
    # (cancelable) before a checked move, with { from, to, fromIndex,
    # toIndex }; :blocked when a move is refused, with the same and the
    # first invalid field (cancel it to keep the focus where it is);
    # :complete when Finish is pressed on a valid last step; :change on every
    # open, close and step change, with { expanded, active }. Inside a step,
    # an element with data-cult-ui-wizard-expandable-echo set to a field's
    # id shows that field's value, or its -blank word when the field is
    # empty; children with -case show only the one whose value the field
    # holds. Elements with -when="complete" or "incomplete" show only in that
    # state. Page buttons drive it by its id with command/commandfor:
    # --toggle, --open (value: a step), --reset, --next, --back, --complete.
    #
    # Adapted from cult-ui's wizard-expandable (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The original
    # takes its steps as an array and its navigation check, blocked and
    # complete handlers as callbacks; here each step is a with_step slot
    # (value:, title:, description:, its content as the block), validation
    # is the fields' own constraint attributes, and the handlers are
    # events. Its spring (bounce 0, 0.25 s) is a linear() height transition,
    # and the rail is Poetry's scroll area with its scrollbar hidden.
    #
    # @example A two-step sign-up wizard
    #   <%= cult_ui_wizard_expandable(id: "signup", badge: "SIGN UP") do |wizard| %>
    #     <% wizard.with_step(value: "account", title: "Account",
    #                         description: "Your sign-in details.") do %>
    #       <%= poetry_label(for_id: "signup-email") { "Email" } %>
    #       <%= poetry_input(id: "signup-email", type: "email", required: true) %>
    #     <% end %>
    #     <% wizard.with_step(value: "review", title: "Review",
    #                         description: "Confirm your answers before finishing.") do %>
    #       <div data-cult-ui-wizard-expandable-echo="signup-email" data-cult-ui-wizard-expandable-blank="—">—</div>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_wizard_expandable

      CONTROLLER = :"community--cult-ui-wizard-expandable"

      AGENT_RULES = [
        "Each with_step takes value: (the step's key, what active: and the events name), title: (the tab's label " \
        "and the step's heading), description: and a block, the step's content above its Back and Next footer.",
        "Validation is the step's own fields: required, type, pattern and minlength on inputs, aria-required=\"true\" " \
        "on a select, data-cult-ui-wizard-expandable-min-words on a textarea. Moving forward from an invalid step " \
        "focuses its first invalid field; Back never checks.",
        "Listen for community--cult-ui-wizard-expandable:complete (Finish), :navigate (cancelable, before a checked " \
        "move), :blocked and :change ({ expanded, active }).",
        "data-cult-ui-wizard-expandable-echo: a field id shows that field's value (a review step); -when: complete " \
        "or incomplete shows an element only in that state.",
        "Page buttons drive it with command: and commandfor: its id: --toggle, --open (value: a step's value), " \
        "--reset, --next, --back and --complete."
      ].freeze

      REQUIRED_SLOTS = { step: "at least one step" }.freeze

      renders_many :steps,
                   doc: "One step: value: (its key), title:, description:; the block is the step's content above " \
                        "its footer.",
                   renders: lambda { |value:, title:, description: nil, &block|
                     entries << { value: value.to_s, title: title, description: description, body: block }
                     nil
                   }

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :invalid, from: :invalid_message
            value :validate_back
            action :command, on: :command
          end
        end
        on :shell do
          controller CONTROLLER do
            target :shell
            action :keydown, on: :keydown
            action :check, on: :input
            action :check, on: :change
          end
        end
        %i[rail panel inner step].each do |part|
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
        on :back do
          controller(CONTROLLER) { action :back, on: :click }
        end
        on :next do
          controller CONTROLLER do
            target :next
            action :next, on: :click
          end
        end
        on :finish do
          controller CONTROLLER do
            target :finish
            action :complete, on: :click
          end
        end
      end

      option :active, :string, doc: "The value of the step rendered open; blank renders the wizard closed."
      option :badge, :string, doc: "The words of the outline badge above the wizard; none when blank."
      option :label, :string, doc: "The step tabs' accessible name; \"Wizard steps\" when blank."
      option :navigation, :boolean, default: true, doc: "Renders each step's Back and Next (or Finish) footer."
      option :back_label, :string, doc: "Back's words; \"Back\" when blank."
      option :next_label, :string, doc: "Next's words; \"Next\" when blank."
      option :complete_label, :string, doc: "The last step's button words; \"Finish\" when blank."
      option :validate_back, :boolean, default: false,
                                       doc: "Checks the step being left on backward moves too; they move freely " \
                                            "by default."

      part "cult-ui-wizard-expandable", "The wizard with its badge above",
           states: { "data-open" => "a step's panel is showing", "data-closed" => "only the step rail shows",
                     "data-complete" => "Finish has been pressed" }
      part "cult-ui-wizard-expandable-shell", "The rounded, shadowed box: the step rail above the panel"
      part "cult-ui-wizard-expandable-rail", "The step rail: Poetry's scroll area under the edge fades",
           states: { "data-fade-left" => "more steps lie to the left", "data-fade-right" => "more steps lie to the right" }
      part "cult-ui-wizard-expandable-fade", "The aria-hidden layer whose edges fade the rail"
      part "cult-ui-wizard-expandable-list", "The tablist of step tabs inside the scroll area"
      part "cult-ui-wizard-expandable-tab", "One step's tab: its number and title",
           states: { "data-active" => "the step the wizard shows, or showed before a collapse" }
      part "cult-ui-wizard-expandable-number", "The step's round number chip, tinted while its step is active"
      part "cult-ui-wizard-expandable-label", "The step's title in its tab"
      part "cult-ui-wizard-expandable-panel", "The clipping panel whose height springs open, between steps and shut"
      part "cult-ui-wizard-expandable-inner", "The padded box the panel measures"
      part "cult-ui-wizard-expandable-well", "The muted well that holds the open step"
      part "cult-ui-wizard-expandable-step", "One step's tabpanel; only the open step's shows",
           states: { "data-leaving" => "the step is fading out before the next one shows",
                     "data-entering" => "the step's parts are rising in" }
      part "cult-ui-wizard-expandable-intro", "The step's title and description"
      part "cult-ui-wizard-expandable-title", "The step's title"
      part "cult-ui-wizard-expandable-description", "The step's description"
      part "cult-ui-wizard-expandable-content", "The step's own content"
      part "cult-ui-wizard-expandable-nav", "The step's footer"
      part "cult-ui-wizard-expandable-buttons", "The footer's fieldset holding Back and Next or Finish"
      # The badge and the footer's buttons keep Poetry's own data-slots (badge, button), and the rail's scroll
      # area its own.

      def before_render
        raise ArgumentError, "CultUiWizardExpandable requires at least one with_step" unless steps?
      end

      def root_attributes
        attributes = { "id" => instance_id, "data-#{open? ? 'open' : 'closed'}" => "" }
        super(attributes)
      end

      # The words a field's custom validity carries when a rule of the wizard's fails.
      def invalid_message = t("community.cult_ui_wizard_expandable.invalid", default: "Complete this field.")

      private

      def entries = @entries ||= []
      def open? = entries.any? { |entry| active?(entry) }
      def active?(entry) = active.present? && entry[:value] == active.to_s
      def active_index = entries.index { |entry| active?(entry) }
      def instance_id = @instance_id ||= poetry_instance_id("cult-ui-wizard-expandable")
      def tab_id(index) = "#{instance_id}-tab-#{index}"
      def step_id(index) = "#{instance_id}-step-#{index}"
      def steps_label = label.presence || t("community.cult_ui_wizard_expandable.label", default: "Wizard steps")
      def entry_body(entry) = entry[:body] ? capture(&entry[:body]) : ""

      def badge_tag
        return "".html_safe if badge.blank?

        render(Poetry::Ui::Badge::Component.new(variant: :outline, class: css(:badge))) { badge }
      end

      def panel_attributes
        attributes = {}
        attributes["hidden"] = true unless open?
        element_attributes(:panel, attributes)
      end

      def step_attributes(entry, index)
        attributes = { "id" => step_id(index), "role" => "tabpanel", "aria-labelledby" => tab_id(index),
                       "data-value" => entry[:value] }
        attributes["hidden"] = true unless active?(entry)
        element_attributes(:step, attributes)
      end

      # The rail: Poetry's scroll area holding the tablist, and the layer
      # that fades its edges.
      def rail_tag
        list = element_tag(:div, **element_attributes(:list, { "role" => "tablist", "aria-label" => steps_label })) do
          safe_join(entries.each_with_index.map { |entry, index| tab_tag(entry, index) })
        end
        element_tag(:div, **element_attributes(:rail)) do
          safe_join([
            render(Poetry::Ui::ScrollArea::Component.new(label: steps_label, class: css(:scroll))) { list },
            element_tag(:div, "", **element_attributes(:fade, { "aria-hidden" => "true" }))
          ])
        end
      end

      # A step's tab; the open step's (or the first, when none is open) is
      # the rail's one tab stop.
      def tab_tag(entry, index)
        stop = (active_index || 0) == index
        attributes = { "type" => "button", "role" => "tab", "id" => tab_id(index), "aria-controls" => step_id(index),
                       "aria-selected" => active?(entry).to_s, "tabindex" => stop ? "0" : "-1",
                       "data-value" => entry[:value] }
        attributes["data-active"] = "" if active?(entry)
        element_tag(:button, **element_attributes(:tab, attributes)) do
          safe_join([
            element_tag(:span, (index + 1).to_s, **element_attributes(:number)),
            element_tag(:span, entry[:title], **element_attributes(:label))
          ])
        end
      end

      # The step's footer: Back, then Next, or Finish on the last step.
      def navigation_tag(index)
        last = index == entries.size - 1
        element_tag(:div, **element_attributes(:nav)) do
          element_tag(:fieldset, **element_attributes(:buttons, { "aria-label" => navigation_label })) do
            safe_join([ back_button(index), last ? finish_button : next_button ])
          end
        end
      end

      def navigation_label = t("community.cult_ui_wizard_expandable.navigation", default: "Wizard navigation")

      def back_button(index)
        render(Poetry::Ui::Button::Component.new(variant: :outline, disabled: index.zero?, class: css(:button),
                                                 **stimulus_attributes_for(:back))) do
          back_label.presence || t("community.cult_ui_wizard_expandable.back", default: "Back")
        end
      end

      def next_button
        render(Poetry::Ui::Button::Component.new(class: css(:button), **stimulus_attributes_for(:next))) do
          next_label.presence || t("community.cult_ui_wizard_expandable.next", default: "Next")
        end
      end

      def finish_button
        render(Poetry::Ui::Button::Component.new(class: css(:button), **stimulus_attributes_for(:finish))) do
          complete_label.presence || t("community.cult_ui_wizard_expandable.complete", default: "Finish")
        end
      end
    end
  end
end
