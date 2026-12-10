# frozen_string_literal: true

module Community
  module AstryxComponentLink
    # A link in the design system's type and colours: no underline at rest,
    # an underline and a slightly deeper colour on hover, a 2px ring 3px out
    # on keyboard focus and a faint fill while it is pressed. It renders one
    # of three elements, as the original does:
    #
    # - with href:, Poetry's link (a real <a>); external: true opens it in a
    #   new tab with rel="noopener noreferrer", draws the 12px external-link
    #   icon after the text and adds a visually hidden "(opens in new tab)";
    # - with href: and disabled: true, an <a> with no href, target or rel,
    #   role="link", aria-disabled="true" and a tab stop, at half strength;
    # - with no href:, a <button type="button"> that looks the same, for an
    #   action wired to its click.
    #
    # The text is the Text item's span, in its type scale (body by default;
    # type: :inherit adopts the surrounding text's size). tooltip: puts it
    # inside Poetry's tooltip, above it. A disabled link or button cancels a
    # click and ignores Enter and Space, and still takes focus.
    #
    # Adapted from Astryx's Link (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx, packages/core/src/Link/Link.tsx
    # and computeTargetAndRel.ts at v0.7.22, with hooks/useInteractiveRole.ts
    # and utils/disabledInteraction.ts. The original's LinkProvider (a
    # router's link component in place of <a>) and useLinkify are not
    # ported; its onClick is the button's or the link's own click event here.
    #
    # @example A link, a link in running text, and one that opens a new tab
    #   <%= astryx_component_link(href: docs_path, standalone: true) { "Documentation" } %>
    #   <%= astryx_component_text(type: :large, as: :p) do %>
    #     Read our <%= astryx_component_link(href: terms_path, type: :inherit) { "terms" } %> first.
    #   <% end %>
    #   <%= astryx_component_link(href: "https://github.com", external: true) { "GitHub" } %>
    # @example An action that looks like a link
    #   <%= astryx_component_link(data: { action: "click->invite#copy" }) { "Copy invite link" } %>
    class Component < Poetry::Core::Component
      helper :astryx_component_link

      requires_content "the link's text"

      # The colour roles a link paints: the original's six text colours.
      COLORS = %i[accent primary secondary disabled placeholder inherit].freeze
      # The text options, the Text item's vocabulary.
      TYPES = Community::AstryxComponentText::Component::TYPES
      SIZES = Community::AstryxComponentText::Component::SIZES
      WEIGHTS = Community::AstryxComponentText::Component::WEIGHTS
      DISPLAYS = Community::AstryxComponentText::Component::DISPLAYS
      MAX_LINES = Community::AstryxComponentText::Component::MAX_LINES
      # The rel tokens a link that opens a new browsing context always gets.
      BLANK_REL = %w[noopener noreferrer].freeze

      AGENT_RULES = [
        "Pass href: for navigation; without one it renders a <button type=\"button\"> styled as a link, for an action wired to its click.",
        "external: true opens a new tab with the safe rel, the external-link icon and a hidden \"(opens in new tab)\"; never hand-write target=\"_blank\".",
        "Inside other text pass type: :inherit so the link takes that text's size; standalone: true sets the body size on a link outside text.",
        "tooltip: wraps the link in Poetry's tooltip, whose root is a div: a link with a tooltip cannot sit inside a <p>."
      ].freeze

      # Only a disabled link or button is wired: it cancels the click and
      # ignores Enter and Space while it keeps its tab stop.
      use_stimulus do
        on :disabled do
          controller :"community--astryx-component-link" do
            register
            action :cancel_click, on: :click
            action :cancel_key, on: :keydown
          end
        end
      end

      option :href, :string, doc: "The destination. Without one it renders a <button type=\"button\"> styled as a link."
      option :color, :symbol, default: :accent,
                              doc: "The colour role: accent (the theme's primary), primary, secondary, disabled, placeholder or inherit."
      option :underline, :boolean, default: false, doc: "Underlines it at rest; otherwise only hover underlines it."
      option :disabled, :boolean, default: false,
                                  doc: "Drops the href (and target and rel), cancels clicks, Enter and Space, keeps a tab stop, and shows it at half strength."
      option :external, :boolean, default: false,
                                  doc: "Opens a new tab (target=\"_blank\", rel noopener noreferrer) with the external-link icon and a hidden new-tab note."
      option :new_tab_label, :string, doc: "The hidden text after an external link; \"(opens in new tab)\", translated, when blank."
      option :target, :string, doc: "Where to open the link; external: true makes it _blank, and _blank adds noopener noreferrer to rel."
      option :rel, :string, doc: "The link's rel; a _blank target adds noopener and noreferrer to it."
      option :tooltip, :string, doc: "Plain text shown in Poetry's tooltip above the link on hover and on keyboard focus."
      option :label, :string, doc: "An accessible name for a link whose content does not name it (an icon)."
      option :standalone, :boolean, default: false, doc: "Sets the body size (14/20) on the link, for a link outside running text."
      option :type, :symbol, default: :body, doc: "The text's semantic type, from the Text item's scale; :inherit takes the surrounding text's."
      option :size, :symbol, doc: "A size of the Text item's scale over the type's."
      option :weight, :symbol, doc: "A weight over the type's: normal, medium, semibold, bold."
      option :display, :symbol, default: :inline, doc: "The text's display: inline or block."
      option :max_lines, :integer, default: 0,
                                   doc: "Clamps the text to this many lines (1 to 10) with an ellipsis, and the full text shows in a tooltip while it is cut."

      validates :color, inclusion: { in: COLORS }
      validates :type, inclusion: { in: TYPES }
      validates :size, inclusion: { in: SIZES }, allow_nil: true
      validates :weight, inclusion: { in: WEIGHTS }, allow_nil: true
      validates :display, inclusion: { in: DISPLAYS }
      validates :max_lines, inclusion: { in: 0..MAX_LINES }

      part "astryx-component-link", "The link: Poetry's <a>, a disabled <a> with no href, or a <button>; " \
                                    "disabled, it carries aria-disabled=\"true\". " \
                                    "With a tooltip it is the tooltip's trigger (slot tooltip-trigger) " \
                                    "inside the tooltip's display: contents wrapper",
           states: {
             "data-color" => { condition: "always - the colour role", values: COLORS.map(&:to_s) },
             "data-underline" => "set when underline: is true",
             "data-standalone" => "set when standalone: is true",
             "data-truncating" => "set when max_lines: clamps the text"
           }

      # Enforces the text.
      # @api private
      def before_render
        ensure_content!
      end

      # The link, inside Poetry's tooltip when it has one.
      # @api private
      def call
        return link_element if tooltip.blank?

        render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, delay_duration: 200, class: css(:tooltip),
                                                  content_class: css(:bubble))) do |tip|
          tip.with_trigger(compose: true) { |wiring| link_element(wiring) }
          tooltip
        end
      end

      # The link's attributes: its colour role and looks as data attributes
      # the stylesheet reads, and a disabled anchor's tab stop. A host's
      # attributes win over these.
      def root_attributes
        attrs = { "data-color" => color.to_s }
        attrs["data-underline"] = "" if underline
        attrs["data-standalone"] = "" if standalone
        attrs["data-truncating"] = "" if max_lines.positive?
        attrs["aria-label"] = label if label.present?
        attrs["type"] = "button" if button?
        attrs["tabindex"] = "0" if disabled && !button?
        super(attrs)
      end

      private

      # The original renders a button whenever there is no href.
      def button? = href.blank?

      # The element: a button, a disabled anchor, or Poetry's link. The
      # disabled wiring comes first, so it runs before a host's own actions;
      # a tooltip's wiring comes last, and its trigger slot replaces the
      # link's, since the tooltip finds its trigger by it.
      def link_element(wiring = nil)
        own = wiring ? root_attributes.except("data-slot") : root_attributes
        attrs = Poetry::Core::HTML::Attributes.merged(disabled ? stimulus_attributes_for(:disabled) : nil,
                                                      own, locked_attributes, wiring)
        return element_tag(:button, inner, **attrs.symbolize_keys) if button?
        return element_tag(:a, inner, **attrs.symbolize_keys) if disabled

        link = Poetry::Ui::Link::Component.new(href:, external:, underline: :none, identity: self.class.component_title,
                                               **attrs.except("data-component").merge(target_and_rel).symbolize_keys)
        render(link) { inner }
      end

      # What a host cannot replace, as in the original: the colour role the
      # stylesheet reads, and a disabled element's state and role.
      def locked_attributes
        attrs = { "data-color" => color.to_s }
        return attrs unless disabled

        attrs["aria-disabled"] = "true"
        attrs["role"] = "link" unless button?
        attrs
      end

      # The original's target and rel: a _blank target always carries
      # noopener and noreferrer beside the host's own rel tokens.
      def target_and_rel
        chosen = external ? "_blank" : target
        return { "target" => chosen, "rel" => rel }.compact unless chosen == "_blank"

        tokens = rel.to_s.split
        BLANK_REL.each { tokens << it unless tokens.include?(it) }
        { "target" => chosen, "rel" => tokens.join(" ") }
      end

      # The text, then the external-link icon and its hidden note.
      def inner
        parts = [ label_text ]
        if external && !button?
          parts << render(Poetry::Ui::Icon::Component.new(name: :"external-link", class: css(:icon)))
          parts << render(Community::AstryxComponentVisuallyHidden::Component.new) { new_tab_text }
        end
        safe_join(parts)
      end

      # The Text item's span in the link's colour. A clamped text shows its
      # full text in its own tooltip unless the link has one.
      def label_text
        words = content
        text = Community::AstryxComponentText::Component.new(type:, size:, weight:, color: :inherit, display:, max_lines:,
                                                             truncate_tooltip: tooltip.blank?, class: css(:label))
        render(text) { words }
      end

      def new_tab_text
        new_tab_label.presence || t("community.astryx_component_link.new_tab", default: "(opens in new tab)")
      end
    end
  end
end
