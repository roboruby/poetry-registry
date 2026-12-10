# frozen_string_literal: true

module Community
  module AstryxComponentToken
    # A small inline chip for one piece of data: a tag, a category, an
    # active filter, a chosen recipient. It is a 24px rounded rectangle
    # (20px small, 28px large) of 12/20 medium text, cut with an ellipsis,
    # in one of eleven colours, with an optional icon before the label,
    # content after it, and an X button that removes it.
    #
    # It renders one of four shapes, as the original does:
    #
    # - a <span>, for a token that only shows;
    # - with href:, an <a> that is the whole token;
    # - with href: and removable: true, a <span> holding the link and the
    #   remove button side by side (a button never sits inside a link), the
    #   link's hit area stretched over the whole token;
    # - with an action of the host's (data: { action: ... }) or a command
    #   (commandfor:), a <span> holding an unstyled <button> around the
    #   label, its hit area stretched over the whole token.
    #
    # The remove button dispatches a cancelable
    # community--astryx-component-token:remove; unless a listener cancels
    # it, the token leaves the page and focus moves to the next token's
    # remove button. disabled: dims the token to half and blocks every
    # action while its link, button and remove button stay tab stops.
    #
    # Adapted from Astryx's Token (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx, packages/core/src/Token/
    # Token.tsx, TokenLink.tsx and index.ts at v0.7.22, with
    # utils/safeUrl.ts, utils/textDirection.ts and
    # utils/disabledInteraction.ts. The original's onRemove and onClick
    # callbacks are the remove event and the host's own action here.
    #
    # @example A tag, a removable filter and a link
    #   <%= astryx_component_token(label: "Design", color: :purple) do |token| %>
    #     <% token.with_icon { poetry_icon(name: :tag) } %>
    #   <% end %>
    #   <%= astryx_component_token(label: "Status: Open", color: :green, removable: true) %>
    #   <%= astryx_component_token(label: "Release notes", color: :blue, href: release_notes_path) %>
    # @example A token that runs an action, and one with a count after its label
    #   <%= astryx_component_token(label: "Bug", color: :red, data: { action: "click->issues#filter" }) %>
    #   <%= astryx_component_token(label: "Inbox", color: :blue) do |token| %>
    #     <% token.with_end_content { poetry_badge(variant: :info) { "12" } } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_token

      # The original's eleven colours.
      COLORS = %i[default red orange yellow green teal cyan blue purple pink gray].freeze
      # Its three heights: 20, 24 and 28px.
      SIZES = %i[sm md lg].freeze
      # Destinations the original never links to: a script, or an HTML
      # document written into the address. Control characters are dropped
      # and spaces after the scheme's colon are ignored before the test.
      BLOCKED_DESTINATION = %r{\A(?:javascript:|vbscript:|data:text/html)}i
      # The host attributes that belong to the token's own control (its link
      # or its button) rather than to its frame, as in the original.
      CONTROL_ATTRIBUTES = %w[commandfor command aria-labelledby aria-describedby aria-haspopup aria-expanded
                              aria-pressed aria-controls].freeze
      # The prefix of the events the token dispatches on its root: a host's
      # action for one of them stays on the root.
      OWN_EVENTS = "community--astryx-component-token:"
      # A letter of a right-to-left script.
      RTL_LETTER = /[\p{Adlam}\p{Arabic}\p{Hebrew}\p{Mandaic}\p{Nko}\p{Samaritan}\p{Syriac}\p{Thaana}]/

      AGENT_RULES = [
        "Tokens show metadata (tags, filters, recipients); use poetry_button or poetry_link for actions and navigation.",
        "removable: true adds the X button; listen for community--astryx-component-token:remove " \
        "(cancelable, detail { label }) to drop the value on the server.",
        "An action in data: { action: ... } or a commandfor: makes the token a button; href: makes it a link.",
        "color: is the token's own palette (default, red, orange, yellow, green, teal, cyan, blue, purple, pink, gray); " \
        "keep two or three colours in a group."
      ].freeze

      renders_one :icon, doc: "An icon before the label (a poetry_icon, drawn at 16px in the token's colour)."
      renders_one :end_content, doc: "Content after the label and before the remove button: a count badge, a status dot."

      use_stimulus do
        on :root do
          controller :"community--astryx-component-token", if: :wired? do
            register
            value :label
          end
        end
        on :remove do
          controller(:"community--astryx-component-token") { action :remove, on: :click }
        end
        on :inert do
          controller :"community--astryx-component-token" do
            action :cancel_click, on: :click
            action :cancel_key, on: :keydown
          end
        end
      end

      option :label, :string, required: true,
                              doc: "The text in the token, and its accessible name (with label_hidden: too)."
      option :size, :symbol, default: :md, doc: "The height: sm (20px), md (24px) or lg (28px)."
      option :color, :symbol, default: :default,
                              doc: "default, red, orange, yellow, green, teal, cyan, blue, purple, pink or gray."
      option :href, :string, doc: "Makes the token a link; a javascript:, vbscript: or data:text/html address links nowhere."
      option :removable, :boolean, default: false,
                                   doc: "Adds the X button that dispatches the remove event and takes the token away."
      option :disabled, :boolean, default: false,
                                  doc: "Half strength; blocks clicks, Enter and Space while its controls stay tab stops."
      option :description, :string, doc: "An accessible description, as aria-description on the token."
      option :label_hidden, :boolean, default: false,
                                      doc: "Hides the label from sight and keeps it for screen readers (an icon-only token)."

      validates :color, inclusion: { in: COLORS }
      validates :size, inclusion: { in: SIZES }

      part "astryx-component-token", "The token: a <span>, or the <a> of a link with no remove button",
           states: {
             "data-color" => { condition: "always", values: COLORS.map(&:to_s) },
             "data-size" => { condition: "always", values: SIZES.map(&:to_s) },
             "data-disabled" => "set when disabled: is true",
             "data-interactive" => "set when the token is a link or holds a control: it shows hover and press"
           }
      part "astryx-component-token-control", "The link or button around the label, its hit area the whole token"
      part "astryx-component-token-label", "The label, cut with an ellipsis"
      part "astryx-component-token-end", "The end content, cut with the label"
      part "astryx-component-token-remove", "The X button; aria-disabled when the token is disabled"

      # The token's own colour and size, its state, and its description. A
      # host's attributes win over these, except those that belong to the
      # control.
      def root_attributes
        attrs = { "data-color" => color.to_s, "data-size" => size.to_s }
        attrs["data-disabled"] = "" if disabled
        attrs["data-interactive"] = "" if interactive?
        attrs["aria-description"] = description if description.present?
        attrs["aria-label"] = label if label_hidden && link_root?
        super(attrs)
      end

      # The token: an anchor when it is a link with no remove button, else a
      # span around its parts.
      # @api private
      def call
        return link_root if link_root?

        element_tag(:span, safe_join([ icon, control_or_label, end_part, remove_button ].compact), **frame_attributes)
      end

      private

      # The host's attributes, flat.
      def host = @host ||= html_attributes.to_attributes

      # The host's actions, split: those for the token's own events stay on
      # the root, the rest are the control's.
      def own_actions = host_actions.select { it.start_with?(OWN_EVENTS) }
      def control_actions = host_actions.reject { it.start_with?(OWN_EVENTS) }
      def host_actions = host["data-action"].to_s.split

      def link? = href.present?
      def link_root? = link? && !removable
      def clickable? = !link? && (control_actions.any? || host.key?("commandfor"))
      def control? = (link? && removable) || clickable?
      def interactive? = link_root? || control?
      def wired? = removable || (disabled && interactive?)

      # Whether the original's navigation rule lets the address through.
      def safe_href?
        address = href.to_s.gsub(/[\x00-\x1f\x7f]/, "").strip.sub(/\A([a-z][a-z\d+.-]*:) +/i, '\1')
        !address.match?(BLOCKED_DESTINATION)
      end

      # The frame of a span-rooted token. When it holds a control, the
      # host's control attributes and control actions are the control's.
      def frame_attributes
        attrs = root_attributes
        return attrs.symbolize_keys unless control?

        attrs.except(*CONTROL_ATTRIBUTES).merge("data-action" => own_actions.join(" ").presence).compact.symbolize_keys
      end

      # A link with no remove button is the token itself: Poetry's link, an
      # anchor with no href when the address is refused, or, disabled, an
      # anchor with no href that keeps the link role and a tab stop. The
      # disabled wiring comes first, so it runs before a host's own actions.
      def link_root
        own = root_attributes
        attrs = Poetry::Core::HTML::Attributes.merged(disabled ? stimulus_attributes_for(:inert) : nil, own,
                                                      disabled_link_attributes)
        parts = safe_join([ icon, label_span, end_part ].compact)
        return element_tag(:a, parts, **attrs.symbolize_keys) if disabled || !safe_href?

        link = Poetry::Ui::Link::Component.new(href:, underline: :none, identity: self.class.component_title,
                                               **attrs.except("data-component").symbolize_keys)
        render(link) { parts }
      end

      # A disabled link: the link role, aria-disabled and a tab stop, unless
      # the address is refused, when it keeps no tab stop.
      def disabled_link_attributes
        return {} unless disabled

        { "role" => "link", "aria-disabled" => "true", "tabindex" => (safe_href? ? "0" : "-1") }
      end

      # The label inside the token's control, or alone.
      def control_or_label
        return label_span unless control?

        attrs = Poetry::Core::HTML::Attributes.merged(disabled ? stimulus_attributes_for(:inert) : nil,
                                                      element_attributes(:control, control_markup),
                                                      host.slice(*CONTROL_ATTRIBUTES),
                                                      { "data-action" => control_actions.join(" ").presence })
        return element_tag(:button, label_span, **attrs.symbolize_keys) unless link?
        return element_tag(:a, label_span, **attrs.symbolize_keys) if disabled || !safe_href?

        link = Poetry::Ui::Link::Component.new(href:, underline: :none, **attrs.except("data-component").symbolize_keys)
        render(link) { label_span }
      end

      # The control's own markup: a button's type, and a disabled control's
      # state, as the original writes it.
      def control_markup
        markup = {}
        markup["type"] = "button" unless link?
        return markup unless disabled

        markup["aria-disabled"] = "true"
        markup.merge!(disabled_link_attributes) if link?
        markup
      end

      # The label, in the direction its script takes, cut with an ellipsis.
      def label_span
        direction = label_direction
        element_tag(:span, label, **element_attributes(:label, { "dir" => direction,
                                                                 "data-directed" => (direction ? "" : nil),
                                                                 "data-hidden" => (label_hidden ? "" : nil) }).compact.symbolize_keys)
      end

      # A label with no right-to-left letter reads left to right; one whose
      # letters are all right-to-left reads right to left; a mixed one
      # follows the page.
      def label_direction
        return "ltr" unless label.match?(RTL_LETTER)

        label.each_char.any? { it.match?(/\p{L}/) && !it.match?(RTL_LETTER) } ? nil : "rtl"
      end

      def end_part
        return unless end_content?

        element_tag(:span, end_content, **element_attributes(:end).symbolize_keys)
      end

      # The X button, named from the label. Disabled, it keeps its tab stop
      # and its click does nothing.
      def remove_button
        return unless removable

        attrs = element_attributes(:remove, { "type" => "button", "aria-label" => remove_name,
                                              "aria-disabled" => (disabled ? "true" : nil) })
        element_tag(:button, render(Poetry::Ui::Icon::Component.new(name: :x, class: css(:remove_icon))),
                    **attrs.compact.symbolize_keys)
      end

      def remove_name = t("community.astryx_component_token.remove", label:, default: "Remove %{label}")
    end
  end
end
