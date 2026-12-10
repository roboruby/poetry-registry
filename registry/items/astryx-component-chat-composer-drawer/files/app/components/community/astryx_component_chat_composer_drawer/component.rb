# frozen_string_literal: true

module Community
  module AstryxComponentChatComposerDrawer
    # A collapsible drawer that sits above the body of a chat composer
    # (attachments, context chips, anything supplementary). It tucks under
    # the composer's body by one corner radius, read from
    # --astryx-chat-composer-radius with the theme's large radius as the
    # fallback outside a composer.
    #
    # With count: it gains a toggle row (a button that a pointer, Enter or
    # Space presses). Expanded, the row shows a bar handle and the content
    # is in view; collapsed, the row shows the count in a badge beside the
    # label, or the with_collapsed_summary content, and the content is
    # inert. The two cross-fade, and the content's row height goes from 1fr
    # to 0fr. collapsed: sets the state the page starts in. Without count:
    # there is no toggle and the drawer is just its content.
    #
    # Adapted from Astryx's ChatComposerDrawer (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Chat/ChatComposerDrawer.tsx at v0.7.22.
    #
    # @example A collapsible drawer of chips
    #   <%= astryx_component_chat_composer_drawer(count: 2, label: "Attachments") do %>
    #     <span>plan.pdf</span>
    #     <span>notes.md</span>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_chat_composer_drawer

      AGENT_RULES = [
        "count: adds the collapse toggle; without it the drawer has none and always shows its content.",
        "label: names the toggle (Expand <label>, Collapse <label>) and sits beside the count; Items by default.",
        "collapsed: true starts collapsed; the browser keeps the state after that.",
        "with_collapsed_summary replaces the count badge and label with content of the host's own."
      ].freeze

      renders_one :collapsed_summary, doc: "Content shown in the toggle row while collapsed, in place of the count badge and label."

      use_stimulus do
        on :root do
          controller(:"community--astryx-component-chat-composer-drawer", if: :collapsible?) do
            register
            value :expand_label
            value :collapse_label
          end
        end
        on :toggle do
          controller(:"community--astryx-component-chat-composer-drawer") do
            target :toggle
            action :toggle, on: :click
            action :press, on: :keydown
          end
        end
        on :content_grid do
          controller(:"community--astryx-component-chat-composer-drawer") { target :content }
        end
      end

      option :count, :integer, doc: "The item count shown in the collapsed badge. Given, the drawer has a collapse toggle."
      option :label, :string, doc: "The noun beside the count and in the toggle's name; Items by default."
      option :collapsed, :boolean, default: false, doc: "Starts the drawer collapsed. Only with count:."

      part "astryx-component-chat-composer-drawer", "The surface tucked under the composer's body",
           states: { "data-collapsed" => "collapsed - the summary shows, the content is inert" }
      part "astryx-component-chat-composer-drawer-toggle", "The toggle row, role=button, aria-expanded false while collapsed; present with count:"
      part "astryx-component-chat-composer-drawer-summary", "The collapsed summary, cross-fading with the handle"
      part "astryx-component-chat-composer-drawer-count", "The count in the default summary's badge"
      part "astryx-component-chat-composer-drawer-summary-label", "The label in the default summary"
      part "astryx-component-chat-composer-drawer-handle", "The 20x2 bar shown while expanded"
      part "astryx-component-chat-composer-drawer-content-grid", "The row that goes from 1fr to 0fr"
      part "astryx-component-chat-composer-drawer-content", "The wrapping flow of the content"

      # Runs the block first, so the summary slot is collected before the
      # template reads it.
      # @api private
      def before_render
        content
      end

      # The root: collapsed only where there is a toggle to open it.
      def root_attributes
        attrs = {}
        attrs["data-collapsed"] = "" if shut?
        super(attrs)
      end

      private

      def collapsible? = !count.nil?
      def shut? = collapsible? && collapsed
      def drawer_label = label.presence || t("community.astryx_component_chat_composer_drawer.label", default: "Items")
      def expand_label = t("community.astryx_component_chat_composer_drawer.expand", label: drawer_label, default: "Expand %{label}")
      def collapse_label = t("community.astryx_component_chat_composer_drawer.collapse", label: drawer_label, default: "Collapse %{label}")
      def content_id = @content_id ||= "#{poetry_instance_id("astryx-component-chat-composer-drawer")}-content"

      def toggle_attributes
        element_attributes(:toggle, { "role" => "button", "tabindex" => "0",
                                           "aria-expanded" => (!shut?).to_s, "aria-controls" => content_id,
                                           "aria-label" => shut? ? expand_label : collapse_label })
      end

      def summary_attributes
        element_attributes(:summary, { "aria-hidden" => "true", "inert" => true })
      end

      def content_grid_attributes
        attrs = { "id" => content_id }
        attrs["inert"] = true if shut?
        element_attributes(:content_grid, attrs)
      end

      # The default summary: the count in a neutral badge, then the label.
      def default_summary
        safe_join([ render(Poetry::Ui::Badge::Component.new(variant: :secondary, class: "astryx-component-badge-label")) { count.to_s },
                    element_tag(:span, drawer_label, **element_attributes(:summary_label)) ])
      end
    end
  end
end
