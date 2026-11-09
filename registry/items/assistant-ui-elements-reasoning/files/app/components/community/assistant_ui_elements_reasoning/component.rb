# frozen_string_literal: true

module Community
  module AssistantUiElementsReasoning
    # One reasoning group of an assistant message: a disclosure with a brain
    # icon, "Reasoning (6s)" and a chevron, opening onto the model's
    # thinking in a short scrolling panel with soft fades at its edges.
    # While it streams the label shimmers, the panel is held open and the
    # text follows the newest tokens; when streaming ends the panel returns
    # to its resting open: state unless the reader toggled it.
    #
    # Each part is a hash, symbol or string keys:
    #   { id:, type: "reasoning", text:, status: "running" | "complete" | "error", duration: }
    # duration: is whole seconds. The root is "part_<id>" of the first part
    # (or group_id: when given) with data-status, so a Turbo Stream can replace or
    # morph it as tokens arrive; data-streaming is set while it runs.
    #
    # Adapted from assistant-ui's elements-reasoning (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A finished reasoning part
    #   <%= assistant_ui_elements_reasoning(parts: [part]) %>
    # @example Streaming, muted, with host-rendered HTML
    #   <%= assistant_ui_elements_reasoning(parts: parts, streaming: true, variant: :muted) do %>
    #     <%= markdown(parts.map { _1[:text] }.join("\n\n")) %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_reasoning

      CONTROLLER = :"community--assistant-ui-elements-reasoning"
      VARIANTS = %i[outline ghost muted].freeze

      AGENT_RULES = [
        "parts: is a list of reasoning part hashes {id:, type: \"reasoning\", text:, status:, duration:}, symbol or string keys; " \
        "text: is a shortcut for one part with no id.",
        "streaming: true (or any part with status \"running\") shimmers the label and holds the panel open; the server flips it.",
        "A content block replaces the plain-text rendering of the parts (pass host-rendered Markdown there)."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :open, from: :open
            action :toggled, on: :click
            action :morphed, on: "turbo:morph-element"
          end
        end
        on :collapsible do
          controller(CONTROLLER) { target :collapsible }
        end
        on :trigger do
          controller(CONTROLLER) { target :trigger }
        end
        on :text do
          controller(CONTROLLER) { target :scroller }
        end
        on :body do
          controller(CONTROLLER) { target :body }
        end
      end

      option :parts, ActiveModel::Type::Value.new, default: [], doc: "The reasoning parts of this group, hashes with symbol or string keys."
      option :text, :string, doc: "One reasoning text, when there are no parts."
      option :streaming, :boolean, default: false, doc: "The reasoning is still arriving (also true when a part's status is \"running\")."
      option :duration, :integer, doc: "Whole seconds spent reasoning; defaults to the sum of the parts' duration:."
      option :open, :boolean, default: false, doc: "The resting state: open when not streaming (the original's defaultOpen)."
      option :group_id, :string, doc: "The root DOM id; defaults to \"part_<id>\" of the first part."
      style :variant, default: :outline, variants: VARIANTS, doc: "outline (a border), ghost (none) or muted (a muted fill)."

      part "assistant-ui-elements-reasoning", "The root; \"part_<id>\" of the first part",
           states: { "data-status" => { condition: "the group's status", values: %w[running complete error] },
                     "data-streaming" => "set while the reasoning streams",
                     "data-variant" => "outline, ghost or muted" }
      part "assistant-ui-elements-reasoning-trigger", "The disclosure button: brain, label, chevron"
      part "assistant-ui-elements-reasoning-label", "\"Reasoning (Ns)\", shimmering while it streams"
      part "assistant-ui-elements-reasoning-fade", "The top fade, and the bottom one while streaming"
      part "assistant-ui-elements-reasoning-text", "The scrolling text panel, pinned to the bottom while streaming"
      part "assistant-ui-elements-reasoning-part", "One reasoning part's text"

      PANEL = "h-(--collapsible-panel-height) overflow-hidden transition-[height] duration-200 ease-[cubic-bezier(0.32,0.72,0,1)] " \
              "data-starting-style:h-0 data-ending-style:h-0 motion-reduce:transition-none"

      def root_attributes
        attrs = { "data-variant" => variant }
        if root_id.present?
          attrs["id"] = root_id
          attrs["data-status"] = status
        end
        attrs["data-streaming"] = "" if streaming?
        super(attrs)
      end

      private

      def items
        @items ||= begin
          list = Array(parts).map { |part| part.to_h.with_indifferent_access }
          list = [ { type: "reasoning", text: text }.with_indifferent_access ] if list.empty? && text.present?
          list
        end
      end

      def streaming? = streaming || items.any? { _1[:status].to_s == "running" }

      def open_now? = streaming? || open

      def seconds = duration || items.sum { _1[:duration].to_i }

      def label
        word = t("community.assistant_ui_elements_reasoning.label", default: "Reasoning")
        seconds.positive? ? "#{word} (#{seconds}s)" : word
      end

      def status
        return "running" if streaming?

        items.any? { _1[:status].to_s == "error" } ? "error" : "complete"
      end

      def root_id
        @root_id ||= group_id.presence || (items.first && items.first[:id].present? ? "part_#{items.first[:id]}" : nil)
      end

      # A part's own DOM id, unless the root already took it.
      def part_attributes(part)
        attrs = { class: css(:part), data: { slot: "assistant-ui-elements-reasoning-part" } }
        part_id = part[:id].present? ? "part_#{part[:id]}" : nil
        if part_id && part_id != root_id
          attrs[:id] = part_id
          attrs[:data][:status] = part[:status].presence&.to_s || "complete"
        end
        attrs
      end

      def paragraphs(part) = helpers.simple_format(ERB::Util.html_escape(part[:text].to_s), { class: css(:paragraph) }, wrapper_tag: "p")

      def trigger_button(wiring, &)
        attrs = Poetry::Core::HTML::Attributes.merged(
          { type: "button", class: css(:trigger) },
          wiring, stimulus_attributes_for(:trigger), { data: { slot: "assistant-ui-elements-reasoning-trigger" } }
        )
        content_tag(:button, attrs.symbolize_keys, &)
      end

      def label_class = class_names(css(:label), ("community-assistant-ui-elements-reasoning-shimmer" if streaming?))

      def collapsible_options
        { open: open_now?, class: css(:collapsible), content_class: "#{PANEL} #{css(:content)}",
          **stimulus_attributes_for(:collapsible).symbolize_keys }
      end
    end
  end
end
