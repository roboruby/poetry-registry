# frozen_string_literal: true

module Community
  module ReuiStepper
    # A stepper: a row (or column) of numbered steps over the panel of the
    # current one. The block yields the stepper and its parts, each
    # rendered where it is written, so the steps can be arranged freely:
    # nav holds the steps as a tablist; item(step:) is one step; inside an
    # item, trigger is its tab button, indicator its round badge, separator
    # the line to the next step, title and description its words; panel
    # holds a step_content(value:) for each step, the current one shown.
    #
    # value: is the current step. Each item's state follows from it:
    # completed before it (or with completed: true), active on it, inactive
    # after it, written as data-state on the item and on its trigger,
    # indicator, separator, title and description, so a class keyed on
    # group-data-[state=completed]/step or data-[state=active] styles a part
    # by its step's state. loading: true marks the active step as loading
    # (data-loading). indicators: replaces an indicator's children by state
    # (completed, active, inactive, loading): every view is rendered on the
    # server and the stylesheet shows the one for the state.
    #
    # In the browser a click, Enter or Space on a step's tab makes it the
    # current step; the arrows move focus along the tabs, wrapping, and
    # Home and End go to the ends, without choosing (manual activation). A
    # person's pick dispatches community--reui-stepper:change with
    # { value }. A button's command "--next" or "--previous" (commandfor:
    # the stepper's id) moves it by one and dispatches change too, and such
    # a button is disabled where there is no step to move to. A value
    # written by a script or a morph repaints with no event.
    #
    # Adapted from ReUI's stepper (MIT, Copyright (c) 2025 Keenthemes Inc),
    # https://github.com/keenthemes/reui. The React parts are the yielded
    # stepper's methods (StepperContent is step_content, as content is the
    # block). The tablist role sits on nav rather than the root, so the
    # panels and the page's buttons are not inside it; tab and panel ids
    # come from the stepper's id and each panel is a tabpanel labelled by
    # its tab.
    #
    # @example Four numbered steps over their panels
    #   <%= reui_stepper(value: 2, class: "max-w-md space-y-8") do |stepper| %>
    #     <%= stepper.nav do %>
    #       <% (1..4).each do |step| %>
    #         <%= stepper.item(step: step) do %>
    #           <%= stepper.trigger { stepper.indicator { step.to_s } } %>
    #           <%= stepper.separator(class: "group-data-[state=completed]/step:bg-primary") if step < 4 %>
    #         <% end %>
    #       <% end %>
    #     <% end %>
    #     <%= stepper.panel(class: "text-sm") do %>
    #       <% (1..4).each do |step| %>
    #         <%= stepper.step_content(value: step) { "Step #{step} content" } %>
    #       <% end %>
    #     <% end %>
    #   <% end %>
    # @example Titled steps with a check once done, moved from Next
    #   <%= reui_stepper(value: 1, id: "signup", indicators: { completed: :check, loading: :"loader-circle" }) do |stepper| %>
    #     <%= stepper.nav do %>
    #       <% [ "Account", "Profile" ].each.with_index(1) do |title, step| %>
    #         <%= stepper.item(step: step, class: "relative flex-1 items-start") do %>
    #           <%= stepper.trigger(class: "flex flex-col gap-2.5") do %>
    #             <%= stepper.indicator { step.to_s } %>
    #             <%= stepper.title { title } %>
    #           <% end %>
    #         <% end %>
    #       <% end %>
    #     <% end %>
    #   <% end %>
    #   <%= poetry_button(variant: :outline, command: "--next", commandfor: "signup") { "Next" } %>
    class Component < Poetry::Core::Component
      helper :reui_stepper

      IDENTIFIER = :"community--reui-stepper"
      ORIENTATIONS = %i[horizontal vertical].freeze
      # The states an indicators: view may stand for, loading last.
      INDICATOR_STATES = %i[completed active inactive loading].freeze

      AGENT_RULES = [
        "The block yields the stepper: write stepper.nav with a stepper.item(step:) for each step, and inside each " \
        "item its stepper.trigger, stepper.indicator, stepper.separator, stepper.title and stepper.description.",
        "Write stepper.panel with a stepper.step_content(value:) for each step; only the current step's shows.",
        "value: is the current step; steps before it read completed, after it inactive. Style a part by its " \
        "step's state with group-data-[state=completed]/step: or data-[state=active]: classes.",
        "Give the stepper an id: and move it from a button with command: \"--next\" or \"--previous\" and " \
        "commandfor: that id; listen for community--reui-stepper:change (detail { value }) to act on a pick.",
        "indicators: { completed: :check, loading: :\"loader-circle\" } replaces an indicator's children by state; " \
        "a Lucide name is drawn as a 14px icon, markup is used as given."
      ].freeze

      requires_content "the parts: stepper.nav with a stepper.item(step:) for each step, and stepper.panel " \
                       "with a stepper.step_content(value:) for each"

      use_stimulus do
        on :root do
          controller IDENTIFIER do
            register
            value :value
            action :command, on: :command
          end
        end
        on(:nav) { controller(IDENTIFIER) { target :nav } }
        on(:item) { controller(IDENTIFIER) { target :item } }
        on :trigger do
          controller IDENTIFIER do
            target :trigger
            action :pick, on: :click
            action :navigate, on: :keydown
          end
        end
        on(:panel) { controller(IDENTIFIER) { target :panel } }
        on(:content) { controller(IDENTIFIER) { target :content } }
      end

      option :value, :integer, default: 1, doc: "The current step, by the step: number its item was given."
      option :orientation, :symbol, default: :horizontal,
                                    doc: "horizontal (the default) lays the steps in a row, vertical in a column."
      option :indicators, ActiveModel::Type::Value.new, default: {},
                                                        doc: "What an indicator shows in place of its children, by " \
                                                             "state: { completed:, active:, inactive:, loading: }, " \
                                                             "each a Lucide name or markup."

      validates :orientation, inclusion: { in: ORIENTATIONS }
      validate :indicator_states_known

      part "reui-stepper", "The stepper: the nav, the panel and anything else the block writes",
           states: { "data-orientation" => { condition: "always", values: ORIENTATIONS.map(&:to_s) } }
      part "reui-stepper-nav", "stepper.nav: the tablist holding the steps (group/stepper-nav)",
           states: { "data-orientation" => { condition: "always", values: ORIENTATIONS.map(&:to_s) },
                     "data-state" => "the current step's number" }
      part "reui-stepper-item", "stepper.item: one step (group/step)",
           states: { "data-state" => { condition: "always", values: %w[completed active inactive] },
                     "data-step" => "the step's number",
                     "data-loading" => "the step is loading and current",
                     "data-reui-stepper-completed" => "completed: true",
                     "data-reui-stepper-loading" => "loading: true" }
      part "reui-stepper-trigger", "stepper.trigger: the step's tab button",
           states: { "data-state" => { condition: "always", values: %w[completed active inactive] },
                     "data-loading" => { condition: "always", values: %w[true false] } }
      part "reui-stepper-indicator", "stepper.indicator: the round badge holding the number or a view",
           states: { "data-state" => { condition: "always", values: %w[completed active inactive] },
                     "data-loading" => "the step is loading and current" }
      part "reui-stepper-indicator-children", "The indicator's children, read but not shown while a view stands in"
      part "reui-stepper-indicator-view", "One indicators: view, shown in its state",
           states: { "data-view" => { condition: "always", values: INDICATOR_STATES.map(&:to_s) } }
      part "reui-stepper-separator", "stepper.separator: the line to the next step",
           states: { "data-state" => { condition: "always", values: %w[completed active inactive] } }
      part "reui-stepper-title", "stepper.title: the step's heading",
           states: { "data-state" => { condition: "always", values: %w[completed active inactive] } }
      part "reui-stepper-description", "stepper.description: a line under the title",
           states: { "data-state" => { condition: "always", values: %w[completed active inactive] } }
      part "reui-stepper-panel", "stepper.panel: the panels' container",
           states: { "data-state" => "the current step's number" }
      part "reui-stepper-content", "stepper.step_content: one step's tabpanel, hidden unless current",
           states: { "data-state" => "the current step's number", "data-step" => "the step it belongs to" }

      # One step, as stepper.item declared it.
      Item = Data.define(:step, :completed, :disabled, :loading)

      # Raises without a block.
      # @api private
      def before_render
        ensure_content!
      end

      # The stepper: the block's parts in a div.
      # @api private
      def call
        element_tag(:div, content.to_s, **root_attributes)
      end

      # The root: its orientation.
      def root_attributes
        super("data-orientation" => orientation.to_s)
      end

      # The steps' tablist.
      #
      # @param attributes [Hash] the nav's own attributes; class: merges after its own
      # @return [ActiveSupport::SafeBuffer] the nav
      def nav(**attributes, &block)
        own = { "role" => "tablist", "aria-orientation" => orientation.to_s,
                "data-orientation" => orientation.to_s, "data-state" => value.to_s }
        part_tag(:nav, :nav, own, attributes, &block)
      end

      # One step. Its trigger, indicator, separator, title and description
      # are written in its block.
      #
      # @param step [Integer] the step's number, which value: names
      # @param completed [Boolean] reads completed whatever the current step
      # @param disabled [Boolean] its tab cannot be chosen or focused
      # @param loading [Boolean] while current, the step is loading
      # @param attributes [Hash] the div's own attributes; class: merges after its own
      # @return [ActiveSupport::SafeBuffer] the item
      def item(step:, completed: false, disabled: false, loading: false, **attributes, &block)
        raise ArgumentError, "reui_stepper: stepper.item cannot sit inside another item" if @current_item

        @current_item = Item.new(step: Integer(step), completed: completed ? true : false,
                         disabled: disabled ? true : false, loading: loading ? true : false)
        own = { "data-step" => @current_item.step.to_s, "data-state" => state_of(@current_item) }
        own["data-loading"] = "true" if loading_now?(@current_item)
        own["data-reui-stepper-completed"] = "" if @current_item.completed
        own["data-reui-stepper-loading"] = "" if @current_item.loading
        part_tag(:div, :item, own, attributes, &block)
      ensure
        @current_item = nil
      end

      # The step's tab: a button that makes it the current step.
      #
      # @param attributes [Hash] the button's own attributes; class: merges after its own
      # @return [ActiveSupport::SafeBuffer] the trigger
      def trigger(**attributes, &block)
        item = item_for!(:trigger)
        selected = item.step == value
        own = { "type" => "button", "role" => "tab", "id" => tab_id(item.step), "aria-selected" => selected.to_s,
                "aria-controls" => panel_id(item.step), "tabindex" => selected ? "0" : "-1",
                "data-state" => state_of(item), "data-loading" => loading_now?(item).to_s }
        own["disabled"] = true if item.disabled
        part_tag(:button, :trigger, own, attributes, &block)
      end

      # The step's round badge: the block's children, and a view for each
      # state indicators: names, the one for the step's state shown.
      #
      # @param attributes [Hash] the div's own attributes; class: merges after its own
      # @return [ActiveSupport::SafeBuffer] the indicator
      def indicator(**attributes, &block)
        item = item_for!(:indicator)
        own = { "data-state" => state_of(item) }
        own["data-loading"] = "" if loading_now?(item)
        children = element_tag(:div, block ? helpers.capture(&block) : "", **element_attributes(:indicator_children))
        views = INDICATOR_STATES.filter_map { |state| indicator_view(state) if indicator_views.key?(state) }
        element_tag(:div, safe_join([ children, *views ]), **part_attributes(:indicator, own, attributes))
      end

      # The line from this step to the next.
      #
      # @param attributes [Hash] the div's own attributes; class: merges after its own
      # @return [ActiveSupport::SafeBuffer] the separator
      def separator(**attributes)
        item = item_for!(:separator)
        element_tag(:div, "", **part_attributes(:separator, { "data-state" => state_of(item) }, attributes))
      end

      # The step's heading (an h3).
      #
      # @return [ActiveSupport::SafeBuffer] the title
      def title(**attributes, &block)
        part_tag(:h3, :title, { "data-state" => state_of(item_for!(:title)) }, attributes, &block)
      end

      # A line under the step's title.
      #
      # @return [ActiveSupport::SafeBuffer] the description
      def description(**attributes, &block)
        part_tag(:div, :description, { "data-state" => state_of(item_for!(:description)) }, attributes, &block)
      end

      # The container of the steps' panels.
      #
      # @return [ActiveSupport::SafeBuffer] the panel
      def panel(**attributes, &block)
        part_tag(:div, :panel, { "data-state" => value.to_s }, attributes, &block)
      end

      # One step's panel: a tabpanel labelled by the step's tab, hidden
      # unless it is the current step.
      #
      # @param value [Integer] the step it belongs to
      # @param attributes [Hash] the div's own attributes; class: merges after its own
      # @return [ActiveSupport::SafeBuffer] the panel
      def step_content(value:, **attributes, &block)
        step = Integer(value)
        own = { "role" => "tabpanel", "id" => panel_id(step), "aria-labelledby" => tab_id(step),
                "data-step" => step.to_s, "data-state" => current_step.to_s }
        own["hidden"] = true unless step == current_step
        part_tag(:div, :content, own, attributes, &block)
      end

      private

      def current_step = value

      # A step's state: completed before the current step or when marked,
      # active on it, inactive after it.
      def state_of(item)
        return "completed" if item.completed || item.step < value

        item.step == value ? "active" : "inactive"
      end

      def loading_now?(item) = item.loading && item.step == value

      # The ids a step's tab and panel share a stem with: the stepper's id.
      def stem = @stem ||= poetry_instance_id("reui-stepper")
      def tab_id(step) = "#{stem}-tab-#{step}"
      def panel_id(step) = "#{stem}-panel-#{step}"

      def item_for!(part)
        @current_item || raise(ArgumentError, "reui_stepper: stepper.#{part} goes inside a stepper.item")
      end

      # indicators:, with symbol keys.
      def indicator_views = @indicator_views ||= (indicators || {}).to_h.transform_keys(&:to_sym)

      # One view of the indicator, for a state: a Lucide name drawn as an
      # icon (the loading one spinning), or the markup as given.
      def indicator_view(state)
        given = indicator_views[state]
        inner = if given.is_a?(Symbol)
                  spin = state == :loading ? :indicator_spinner : :indicator_icon
                  render(Poetry::Ui::Icon::Component.new(name: given, class: css(spin)))
        else
                  given.to_s
        end
        element_tag(:div, inner, **element_attributes(:indicator_view, { "data-view" => state.to_s }))
      end

      # The block's markup in the part's element.
      def part_tag(name, part, own, attributes, &block)
        inner = block ? helpers.capture(&block) : ""
        element_tag(name, inner, **part_attributes(part, own, attributes))
      end

      # A part's attributes: its slot and classes, the caller's classes
      # merged after its own, its state, then the caller's other attributes.
      def part_attributes(part, own, attributes)
        attributes = attributes.transform_keys(&:to_s)
        given = attributes.delete("class")
        element_attributes(part, { "class" => classnames(css(part), given) }.merge(own).merge(attributes))
      end

      def indicator_states_known
        stray = indicator_views.keys - INDICATOR_STATES
        errors.add(:indicators, "takes #{INDICATOR_STATES.join(", ")}, not #{stray.join(", ")}") if stray.any?
      end
    end
  end
end
