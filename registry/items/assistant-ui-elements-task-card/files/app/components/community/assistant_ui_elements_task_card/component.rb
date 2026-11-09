# frozen_string_literal: true

module Community
  module AssistantUiElementsTaskCard
    # A delegated task in one card: a state icon, the task's label, an
    # optional meta tag and elapsed time, then an optional actions row, the
    # transcript (the content block) and a result line. The header is a
    # button that shows and hides the transcript at once in the browser;
    # with no transcript it is disabled and has no chevron.
    #
    # state: is "working", "waiting", "done", "failed" or "cancelled" (a
    # plain string, set by the server, on the root as data-state). open:
    # is the transcript's initial state (closed by default); toggleable:
    # false fixes it there and disables the header, the original's
    # controlled open with no onOpenChange. The transcript is always in the
    # HTML, hidden while closed, so the toggle needs no server; a Turbo
    # morph keeps the reader's choice.
    #
    # Adapted from @assistant-ui/elements-task-card (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A finished task with its result and transcript
    #   <%= assistant_ui_elements_task_card(label: "Audit billing", meta: "explorer", state: "done", elapsed: "12s") do |card| %>
    #     <% card.with_result { "Found 3 unused endpoints." } %>
    #     <p>Read app/models/invoice.rb</p>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_task_card

      CONTROLLER = :"community--assistant-ui-elements-task-card"
      STATES = %w[working waiting done failed cancelled].freeze

      # Each state's lucide icon and classes; waiting is a dot ring.
      STATE_ICONS = {
        "done" => [ :check, "size-3.5 shrink-0 text-success" ],
        "failed" => [ :x, "size-3.5 shrink-0 text-destructive" ],
        "cancelled" => [ :ban, "size-3.5 shrink-0 text-muted-foreground" ],
        "working" => [ :"loader-circle", "size-3.5 shrink-0 animate-spin text-muted-foreground motion-reduce:animate-none" ]
      }.freeze
      WAITING_DOT = "m-1 size-1.5 shrink-0 rounded-full border border-foreground/35"

      AGENT_RULES = [
        "state: is a plain string: working, waiting, done, failed or cancelled; the server sets it.",
        "The content block is the transcript; with none, the header is a disabled row with no chevron.",
        "with_actions holds small buttons (forms to the host's urls); with_result is a short result line.",
        "open: is the initial transcript state; toggleable: false fixes it and disables the header."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register if: :transcript?
            action :morphed, on: "turbo:morph-element", if: :transcript?
          end
        end
        on :trigger do
          controller CONTROLLER do
            target :trigger, if: :transcript?
            action :toggle, on: :click, if: :interactive?
          end
        end
        on :transcript do
          controller(CONTROLLER) { target :transcript }
        end
      end

      renders_one :actions, doc: "A row under the header for controls, such as two small poetry_buttons."
      renders_one :result, doc: "The task's result, a short line at the foot of the card."

      option :label, :string, doc: "The task's label."
      option :meta, :string, doc: "A short tag beside the label (an agent or model name)."
      option :state, :string, default: "working", doc: "working, waiting, done, failed or cancelled."
      option :elapsed, :string, doc: "The elapsed time text (\"12s\")."
      option :open, :boolean, default: false, doc: "The transcript's initial state."
      option :toggleable, :boolean, default: true, doc: "false fixes the transcript at open: and disables the header."

      validates :state, inclusion: { in: STATES }

      part "assistant-ui-elements-task-card", "The card",
           states: { "data-state" => { condition: "the task's state", values: STATES } }
      part "assistant-ui-elements-task-card-trigger", "The header button: icon, label, meta, elapsed, chevron; aria-expanded with a transcript"
      part "assistant-ui-elements-task-card-state-icon", "The state icon"
      part "assistant-ui-elements-task-card-actions", "The actions row"
      part "assistant-ui-elements-task-card-transcript", "The transcript, hidden while closed"
      part "assistant-ui-elements-task-card-result", "The result line"

      def root_attributes
        super({ "data-state" => state })
      end

      private

      def transcript? = transcript_html.present?

      def interactive? = transcript? && toggleable

      def transcript_html
        return @transcript_html if defined?(@transcript_html)

        @transcript_html = content? && content.to_s.strip.present? ? content : nil
      end

      def trigger_attributes
        attrs = { "type" => "button" }
        attrs["aria-expanded"] = open.to_s if transcript?
        attrs["disabled"] = true unless interactive?
        element_attributes(:trigger, attrs, stimulus: (transcript? ? :trigger : false))
      end

      def transcript_attributes
        attrs = {}
        attrs["hidden"] = true unless open
        element_attributes(:transcript, attrs)
      end

      def state_icon
        icon, classes = STATE_ICONS[state]
        slot = { data: { slot: "assistant-ui-elements-task-card-state-icon" }, "aria-hidden": "true" }
        return element_tag(:span, "", class: WAITING_DOT, **slot) unless icon

        render Poetry::Ui::Icon::Component.new(name: icon, class: classes, **slot)
      end

      def chevron
        render Poetry::Ui::Icon::Component.new(name: :"chevron-right", class: css(:chevron), "aria-hidden": "true")
      end
    end
  end
end
