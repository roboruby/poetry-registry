# frozen_string_literal: true

module Community
  module AssistantUiElementsQuotaBanner
    # How much of a quota is left, when it resets, and the way to get more.
    # The meter warns from 90% used and turns destructive at the limit. With
    # upgrade_url: the button is a form that POSTs there.
    #
    # Adapted from @assistant-ui/elements-quota-banner (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_quota_banner(used: 46, limit: 50, unit: "messages", resets_in: "3h", upgrade_label: "Upgrade", upgrade_url: "/billing/upgrade") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_quota_banner

      SURFACES = Community::AssistantUiElementsSurfacesHelper
      RANGE = Community::AssistantUiElementsRangeHelper

      AGENT_RULES = [
        "upgrade_url: absent renders an inert button; present, the button is a POST form.",
        "The root's data-level is ok, tight (90% or more used) or exhausted (limit reached)."
      ].freeze

      option :used, :integer, default: 0, doc: "Amount used."
      option :limit, :integer, default: 0, doc: "Quota size."
      option :unit, :string, default: "", doc: "What is counted, e.g. messages."
      option :resets_in, :string, default: "", doc: "Time until reset, e.g. 3h 12m."
      option :upgrade_label, :string, default: "", doc: "Label of the upgrade button."
      option :upgrade_url, :string, default: nil, doc: "POST target of the upgrade button; absent renders an inert button."

      part "assistant-ui-elements-quota-banner", "The banner root"
      part "assistant-ui-elements-quota-banner-left", "The amount left"
      part "assistant-ui-elements-quota-banner-resets", "The reset time"
      part "assistant-ui-elements-quota-banner-meter", "The meter track"
      part "assistant-ui-elements-quota-banner-fill", "The meter fill"
      part "assistant-ui-elements-quota-banner-used", "The used of limit text"
      part "assistant-ui-elements-quota-banner-upgrade", "The upgrade button"

      def left = [ 0, limit - used ].max
      def ratio = limit.zero? ? 0 : used.fdiv(limit)
      def exhausted? = limit.positive? && left.zero?
      def tight? = !exhausted? && ratio >= 0.9
      def level = exhausted? ? "exhausted" : (tight? ? "tight" : "ok")
      def share = RANGE.pct(used, limit)
      def valuenow = RANGE.announced(share)

      private

      def paper = SURFACES::PAPER
      def mono = SURFACES::MONO
      def ink = SURFACES::INK_BUTTON

      def left_tone
        return "text-destructive" if exhausted?

        "text-warning" if tight?
      end

      def fill_tone
        return "bg-destructive" if exhausted?

        tight? ? "bg-warning" : "bg-foreground/40"
      end
    end
  end
end
