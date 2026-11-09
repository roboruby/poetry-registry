# frozen_string_literal: true

module Community
  module AssistantUiElementsRegenerateMenu
    # The "regenerate with a different model" menu: a small round refresh
    # button that opens a floating list of models, each with a one-word
    # detail ("balanced", "deepest") or "current" for the one in use.
    #
    # options: is a list of { id:, label:, detail: } hashes (symbol or string
    # keys). open: is the starting state; the trigger flips it in the browser
    # through Poetry's collapsible. toggle: false is the original without
    # onOpenChange: no trigger, the panel rendered only when open. pick_url:
    # is the original's onPick: one form posts option_id to it; without it the
    # rows are plain text.
    #
    # Adapted from assistant-ui's elements-regenerate-menu (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example
    #   <%= assistant_ui_elements_regenerate_menu(options: models, current_id: "sonnet", pick_url: regenerate_message_path(m)) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_regenerate_menu

      AGENT_RULES = [
        "options: is a list of {id:, label:, detail:}; current_id: shows \"current\" in place of that row's detail.",
        "open: is the starting state and the trigger flips it in the browser; toggle: false renders the panel only when open, with no trigger.",
        "pick_url: is where the pick form posts option_id; omit it for a display-only list."
      ].freeze

      SURFACES = Community::AssistantUiElementsSurfacesHelper

      option :options, ActiveModel::Type::Value.new, default: [], doc: "The models: hashes {id:, label:, detail:}."
      option :current_id, :string, doc: "The id of the model in use; its row reads \"current\"."
      option :open, :boolean, default: false, doc: "The starting state of the panel."
      option :toggle, :boolean, default: true, doc: "Render the trigger (the original's onOpenChange); false renders the panel only when open."
      option :pick_url, :string, doc: "Where the pick form posts option_id (the original's onPick); omit for display only."
      option :id, :string, doc: "The root DOM id."

      part "assistant-ui-elements-regenerate-menu", "The root column"
      part "assistant-ui-elements-regenerate-menu-trigger", "The refresh button"
      part "assistant-ui-elements-regenerate-menu-panel", "The floating list"
      part "assistant-ui-elements-regenerate-menu-option", "One model row",
           states: { "data-option-id" => "the model's id", "data-current" => "set on the model in use" }
      part "assistant-ui-elements-regenerate-menu-label", "The model's name"
      part "assistant-ui-elements-regenerate-menu-detail", "\"current\" or the model's detail"

      TRIGGER = "#{SURFACES::GHOST_BUTTON} size-7 self-start data-panel-open:bg-foreground/[0.06] data-panel-open:text-foreground/90"
      PANEL = "#{SURFACES::FLOATING} community-assistant-ui-elements-regenerate-menu-panel flex flex-col gap-0.5 rounded-2xl p-1.5"
      ROW = "flex items-baseline gap-2 rounded-xl px-2.5 py-1.5 text-start"
      ROW_PICKABLE = "hover:bg-foreground/[0.05] #{ROW} transition-colors"

      def root_attributes
        attrs = { class: "flex w-full max-w-sm flex-col gap-2", data: { slot: "assistant-ui-elements-regenerate-menu" } }
        attrs[:id] = id if id.present?
        super(attrs)
      end

      private

      def items = Array(options).map { |option| option.to_h.with_indifferent_access }

      def current?(item) = item[:id].to_s == current_id.to_s

      def trigger_button(wiring, &)
        attrs = Poetry::Core::HTML::Attributes.merged(
          { type: "button", class: TRIGGER, "aria-label": "Regenerate with a different model" },
          wiring, { data: { slot: "assistant-ui-elements-regenerate-menu-trigger" } },
          (open ? { "data-panel-open" => "" } : {})
        )
        content_tag(:button, attrs.symbolize_keys, &)
      end

def panel
  rows = items.map do |item|
    if pick_url.present?
      helpers.button_tag(row_content(item), type: "submit", name: "option_id", value: item[:id], class: ROW_PICKABLE, data: row_attributes(item))
    else
      element_tag(:div, row_content(item), class: ROW, data: row_attributes(item))
    end
  end
  body = safe_join(rows)
  body = helpers.form_with(url: pick_url, method: :post, class: "contents") { body } if pick_url.present?
  element_tag(:div, body, class: PANEL, data: { slot: "assistant-ui-elements-regenerate-menu-panel" })
end

      def row_attributes(item)
        data = { slot: "assistant-ui-elements-regenerate-menu-option", option_id: item[:id] }
        data[:current] = "true" if current?(item)
        data
      end

      def row_content(item)
        safe_join([
          element_tag(:span, item[:label], class: "min-w-0 flex-1 truncate text-[13px]", data: { slot: "assistant-ui-elements-regenerate-menu-label" }),
          element_tag(:span, current?(item) ? "current" : item[:detail], class: "#{SURFACES::MONO} text-muted-foreground shrink-0",
                                                                         data: { slot: "assistant-ui-elements-regenerate-menu-detail" })
        ])
      end
    end
  end
end
