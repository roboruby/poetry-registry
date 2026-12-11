# frozen_string_literal: true

module Community
  module CultUiToolbarExpandable
    # A step toolbar: a bar of numbered step buttons, each with its title,
    # that scrolls sideways when the steps outrun its width, with a panel
    # that grows up out of the bar to the pressed step's title and a card
    # holding the step's title, description and content. Pressing another
    # step swaps the content while the panel springs to its new height;
    # pressing the open step again, Escape inside the toolbar or a press
    # outside it springs the panel shut. A tenth of a second after a press
    # the bar glides to centre the pressed step, or the one beyond it in
    # the direction of travel, and its edges fade only on a side that has
    # more to scroll. An optional outline badge sits above the toolbar.
    #
    # The server renders the toolbar closed, or with active: open on one
    # step. Buttons elsewhere on the page drive it by its id with
    # command/commandfor: --toggle expands it on the step it last showed
    # (the first when none) or collapses it keeping that step marked,
    # --open opens the step named by the button's value, --reset closes it
    # and clears the step. Every change dispatches
    # community--cult-ui-toolbar-expandable:change with { expanded, active },
    # and page elements carrying data-cult-ui-toolbar-expandable-for (the
    # toolbar's id) follow it: with -when="expanded" or "collapsed" they show
    # only in that state; with -active they show the open step's value, or
    # their own -active word when there is none.
    #
    # Adapted from cult-ui's toolbar-expandable (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The React
    # version takes a steps array with an icon per step that it never draws,
    # and controlled expanded/activeStep props with change callbacks; here
    # each step is a with_step slot (value:, title:, description:, its
    # content as the block), active: renders a step open, page commands
    # stand in for the controlled props and the change event for the
    # callbacks. Its spring (bounce 0.1, 0.25 s) is a linear() height
    # transition, and the bar is Poetry's scroll area with its scrollbar
    # hidden.
    #
    # @example A two-step download toolbar
    #   <%= cult_ui_toolbar_expandable(id: "download", badge: "DOWNLOAD") do |toolbar| %>
    #     <% toolbar.with_step(value: "format", title: "Choose Format",
    #                          description: "Select the download format that best suits your needs.") do %>
    #       <%= poetry_button(class: "w-full") { "ZIP Archive" } %>
    #     <% end %>
    #     <% toolbar.with_step(value: "options", title: "Download Options",
    #                          description: "Configure additional options for your download.") do %>
    #       <%= poetry_button(variant: :outline, class: "w-full") { "Configure Options" } %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_toolbar_expandable

      CONTROLLER = :"community--cult-ui-toolbar-expandable"

      AGENT_RULES = [
        "Each with_step takes value: (the step's key, what active: and the change event name), title: (the bar's " \
        "label and the card's heading), description: and a block, the content under the description.",
        "active: names the step (its value) the server renders open; the toolbar is closed otherwise. badge: puts " \
        "an outline badge above the toolbar.",
        "Page buttons drive it with command: and commandfor: its id: --toggle, --open (value: a step's value) and " \
        "--reset. An element with data-cult-ui-toolbar-expandable-for: its id and " \
        "data-cult-ui-toolbar-expandable-when: expanded or collapsed shows only in that state; one with " \
        "data-cult-ui-toolbar-expandable-active: a word shows the open step's value, or that word when none is open.",
        "The toolbar is as wide as its container up to 24rem, 32rem from the sm breakpoint; the bar scrolls sideways " \
        "when its steps are wider."
      ].freeze

      REQUIRED_SLOTS = { step: "at least one step" }.freeze

      renders_many :steps,
                   doc: "One step: value: (its key), title:, description:; the block is the content under the " \
                        "description in the step's card.",
                   renders: lambda { |value:, title:, description: nil, &block|
                     entries << { value: value.to_s, title: title, description: description, body: block }
                     nil
                   }

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            action :command, on: :command
          end
        end
        on :box do
          controller CONTROLLER do
            target :box
            action :keydown, on: :keydown
          end
        end
        on :panel do
          controller(CONTROLLER) { target :panel }
        end
        on :inner do
          controller(CONTROLLER) { target :inner }
        end
        on :content do
          controller(CONTROLLER) { target :content }
        end
        on :bar do
          controller(CONTROLLER) { target :bar }
        end
        on :trigger do
          controller CONTROLLER do
            target :trigger
            action :toggle, on: :click
          end
        end
      end

      option :active, :string, doc: "The value of the step rendered open; blank renders the toolbar closed."
      option :badge, :string, doc: "The words of the outline badge above the toolbar; none when blank."
      option :label, :string, doc: "The step bar's accessible name; \"Steps\" when blank."

      part "cult-ui-toolbar-expandable", "The toolbar with its badge above",
           states: { "data-open" => "a step's panel is showing", "data-closed" => "only the step bar shows" }
      part "cult-ui-toolbar-expandable-box", "The rounded, shadowed box: the panel above the step bar"
      part "cult-ui-toolbar-expandable-panel", "The clipping panel whose height springs open, between steps and shut"
      part "cult-ui-toolbar-expandable-inner", "The padded box the panel measures"
      part "cult-ui-toolbar-expandable-content", "One step's title and card; only the open step's shows"
      part "cult-ui-toolbar-expandable-heading", "The open step's title above its card"
      part "cult-ui-toolbar-expandable-card", "The muted card with the step's title, description and content"
      part "cult-ui-toolbar-expandable-body", "The card's stack: the title and description, then the content"
      part "cult-ui-toolbar-expandable-intro", "The step's title and description"
      part "cult-ui-toolbar-expandable-title", "The step's title in its card"
      part "cult-ui-toolbar-expandable-description", "The step's description"
      part "cult-ui-toolbar-expandable-step", "The step's own content"
      part "cult-ui-toolbar-expandable-bar", "The step bar: Poetry's scroll area under the edge fades",
           states: { "data-fade-left" => "more steps lie to the left", "data-fade-right" => "more steps lie to the right" }
      part "cult-ui-toolbar-expandable-fade", "The aria-hidden layer whose edges fade the bar"
      part "cult-ui-toolbar-expandable-row", "The row of step buttons inside the scroll area"
      part "cult-ui-toolbar-expandable-trigger", "One step's button: its number and title",
           states: { "data-active" => "the step the toolbar shows, or showed before a collapse" }
      part "cult-ui-toolbar-expandable-number", "The step's number chip"
      part "cult-ui-toolbar-expandable-digit", "The step's number, tinted while its step is active"
      part "cult-ui-toolbar-expandable-label", "The step's title in the bar"
      # The badge keeps Poetry Badge's own data-slot (badge), and the bar's scroll area its own.

      def before_render
        raise ArgumentError, "CultUiToolbarExpandable requires at least one with_step" unless steps?
      end

      def root_attributes = super({ "id" => instance_id, "data-#{open? ? 'open' : 'closed'}" => "" })

      private

      def entries = @entries ||= []
      def open? = entries.any? { |entry| active?(entry) }
      def active?(entry) = active.present? && entry[:value] == active.to_s
      def instance_id = @instance_id ||= poetry_instance_id("cult-ui-toolbar-expandable")
      def content_id(index) = "#{instance_id}-step-#{index}"
      def title_id(index) = "#{instance_id}-title-#{index}"
      def bar_label = label.presence || t("community.cult_ui_toolbar_expandable.label", default: "Steps")

      def badge_tag
        return "".html_safe if badge.blank?

        render(Poetry::Ui::Badge::Component.new(variant: :outline, class: css(:badge))) { badge }
      end

      def panel_attributes
        attributes = {}
        attributes["hidden"] = true unless open?
        element_attributes(:panel, attributes)
      end

      def content_attributes(entry, index)
        attributes = { "id" => content_id(index), "role" => "region", "aria-labelledby" => title_id(index) }
        attributes["hidden"] = true unless active?(entry)
        element_attributes(:content, attributes)
      end

      def trigger_attributes(entry, index)
        attributes = { "type" => "button", "data-value" => entry[:value], "aria-controls" => content_id(index),
                       "aria-expanded" => active?(entry).to_s }
        attributes["data-active"] = "" if active?(entry)
        element_attributes(:trigger, attributes)
      end

      def entry_body(entry) = entry[:body] ? capture(&entry[:body]) : ""

      # The bar: Poetry's scroll area holding the step buttons, and the
      # layer that fades its edges.
      def bar_tag
        row = element_tag(:div, **element_attributes(:row)) do
          safe_join(entries.each_with_index.map { |entry, index| trigger_tag(entry, index) })
        end
        element_tag(:div, **element_attributes(:bar)) do
          safe_join([
            render(Poetry::Ui::ScrollArea::Component.new(label: bar_label, class: css(:scroll))) { row },
            element_tag(:div, "", **element_attributes(:fade, { "aria-hidden" => "true" }))
          ])
        end
      end

      def trigger_tag(entry, index)
        element_tag(:button, **trigger_attributes(entry, index)) do
          safe_join([
            element_tag(:span, **element_attributes(:number)) do
              element_tag(:span, (index + 1).to_s, **element_attributes(:digit))
            end,
            element_tag(:span, entry[:title], **element_attributes(:label))
          ])
        end
      end
    end
  end
end
