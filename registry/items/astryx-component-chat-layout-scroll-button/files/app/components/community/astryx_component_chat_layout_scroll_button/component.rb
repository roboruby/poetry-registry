# frozen_string_literal: true

module Community
  module AstryxComponentChatLayoutScrollButton
    # The floating scroll-to-bottom button of a chat: a round pill on the
    # popover fill with the medium shadow, holding a ghost button with a
    # chevron. It fades in when visible: is true and fades out when it is
    # false, where it is also inert, so it is neither clicked nor reached
    # with Tab. With a label it expands to show the words beside the
    # chevron ("New messages"), up to 200px wide; without one it is the
    # 32px circle, named "Scroll to bottom".
    #
    # The state is on the root, where a controller can flip it:
    # data-active ("true" or "false", the vocabulary Poetry's message
    # scroller writes on its jump button), inert while hidden, and
    # data-expanded ("true" or "false"). The label and the collapsed name
    # are both rendered and the stylesheet shows one of them, so a pill
    # rendered with its label and expanded: false can expand later with
    # no new markup. Opacity, visibility and the width move at 230ms, at
    # once with motion reduced.
    #
    # Adapted from Astryx's ChatLayoutScrollButton (MIT, Copyright (c) 2026
    # Meta Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Chat/ChatLayoutScrollButton.tsx at v0.7.22. The
    # original's onClick is the button's own wiring, passed in
    # button_attributes:.
    #
    # @example Shown while the reader is away from the newest message
    #   <%= astryx_component_chat_layout_scroll_button(visible: true) %>
    # @example Expanded with a label, wired to a controller's action
    #   <%= astryx_component_chat_layout_scroll_button(visible: true, label: "New messages",
    #         button_attributes: { data: { action: "chat#scrollToEnd" } }) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_chat_layout_scroll_button

      AGENT_RULES = [
        "visible: shows the pill; hidden it is transparent and inert. A controller flips data-active " \
        "(\"true\"/\"false\") and inert on the root.",
        "label: expands the pill to show the words (\"New messages\"); without it the name is \"Scroll to bottom\". " \
        "expanded: false renders the label hidden, for a controller to show later through data-expanded.",
        "The click is the button's: pass its wiring in button_attributes: (data: { action: ... })."
      ].freeze

      option :visible, :boolean, default: false,
                                 doc: "Shows the pill. Hidden, it is transparent, inert and collapsed."
      option :label, :string, doc: "Words beside the chevron that expand the pill (\"New messages\"); also its name."
      option :expanded, :boolean, default: -> { label.present? },
                                  doc: "Whether the label shows; true when a label is given. Render false to " \
                                       "expand it later by flipping data-expanded."
      option :button_attributes, ActiveModel::Type::Value.new,
             doc: "HTML attributes for the button itself, such as its Stimulus action, merged under its own."

      part "astryx-component-chat-layout-scroll-button", "The row that centres the pill, 12px above what follows; " \
                                                         "inert while hidden",
           states: {
             "data-active" => { condition: "always - whether the pill shows", values: %w[true false] },
             "data-expanded" => { condition: "always - whether the label shows", values: %w[true false] }
           }
      part "astryx-component-chat-layout-scroll-button-pill", "The round surface: popover fill, medium shadow, clips the button"
      part "astryx-component-chat-layout-scroll-button-label", "The label's words, shown while expanded"
      part "astryx-component-chat-layout-scroll-button-name", "The collapsed name, Scroll to bottom, for assistive tech"

      # The row, the pill and the button.
      # @api private
      def call
        element_tag(:div, **root_attributes) do
          element_tag(:div, button, **element_attributes(:pill))
        end
      end

      # The root's attributes: the shown and expanded states, inert while hidden.
      def root_attributes
        attrs = { "data-active" => visible.to_s, "data-expanded" => shows_label?.to_s }
        attrs["inert"] = true unless visible
        super(attrs)
      end

      private

      def shows_label? = label.present? && expanded

      # Poetry's ghost button: the chevron, the label and the collapsed name.
      def button
        attrs = (button_attributes || {}).to_h.symbolize_keys.except(:variant, :size, :label)
        render(Poetry::Ui::Button::Component.new(**attrs, variant: :ghost)) do |parts|
          parts.with_leading { render(Poetry::Ui::Icon::Component.new(name: :"chevron-down", class: css(:icon))) }
          safe_join([ label_text, collapsed_name ].compact)
        end
      end

      def label_text
        element_tag(:span, label, **element_attributes(:label)) if label.present?
      end

      def collapsed_name
        element_tag(:span, scroll_to_bottom, **element_attributes(:name))
      end

      def scroll_to_bottom
        t("community.astryx_component_chat_layout_scroll_button.scroll_to_bottom", default: "Scroll to bottom")
      end
    end
  end
end
