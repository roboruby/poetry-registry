# frozen_string_literal: true

module Community
  module AstryxComponentItem
    # A row: optional start content (an icon, an avatar, a checkbox), a
    # label with an optional description under it (or beside it), and
    # optional end content (a badge, a timestamp, a button). The building
    # block for list, menu, contact, notification and file rows.
    #
    # It renders Poetry's item: start content in its media part, the label
    # in its title, the description in its description and end content in
    # its actions, with data attributes the item's stylesheet keys on. A
    # string label and description end in an ellipsis on one line unless
    # label_lines: or description_lines: clamps them to more.
    #
    # With href: the label is a link whose hit area covers the label and
    # description column, as the original's invisible anchor does; with
    # button: it is a button whose hit area covers the whole row, as the
    # original's onClick does. Controls in the start and end content stay
    # their own. A disabled interactive row keeps its tab stop with
    # aria-disabled and does nothing. A row a parent gives a role (option,
    # menuitem) renders no link or button of its own.
    #
    # Adapted from Astryx's Item (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx, packages/core/src/Item/Item.tsx
    # at v0.7.22, with Link/computeTargetAndRel.ts. Its swipe actions and
    # interactiveRef (a nested control owning the row's action) are not
    # ported.
    #
    # @example A contact row that opens a page
    #   <%= astryx_component_item(label: "Ada Lovelace", description: "Design systems engineer",
    #                             href: person_path(ada)) do |item| %>
    #     <% item.with_start_content { poetry_avatar(size: :sm) { "AL" } } %>
    #     <% item.with_end_content { poetry_badge(variant: :secondary) { "Owner" } } %>
    #   <% end %>
    # @example A selected file row whose click runs an action
    #   <%= astryx_component_item(label: "design-spec.pdf", description: "Modified 2 hours ago", selected: true,
    #                             button: { data: { action: "click->files#open" } }) do |item| %>
    #     <% item.with_start_content { poetry_icon(:file) } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_item

      DENSITIES = %i[compact balanced spacious].freeze
      ALIGNS = %i[center start first_line].freeze
      LAYOUTS = %i[stacked inline].freeze
      TAGS = %i[div li span].freeze
      MAX_LINES = 10
      # Roles on which aria-selected is valid; elsewhere selection is aria-current.
      SELECTABLE_ROLES = %w[option tab row gridcell columnheader rowheader treeitem].freeze
      # The rel tokens a link that opens a new browsing context always gets.
      BLANK_REL = %w[noopener noreferrer].freeze

      AGENT_RULES = [
        "label: names the row; a block's own output, when there is any, is a rich label in its place.",
        "href: makes the label a link and button: a button (button: { data: { action: \"click->files#open\" } }); " \
        "never wrap the row in an <a> or a <button>.",
        "Controls in with_start_content and with_end_content stay their own; keep the row's own action in href: or button:.",
        "selected: true sets aria-current=\"true\" (aria-selected under a selectable role:); " \
        "highlighted: is the hover look a parent sets for keyboard focus."
      ].freeze

      REQUIRES_ANY = [ { hint: "the row's label", content: true, options: [ :label ] } ].freeze

      renders_one :start_content, doc: "Before the label: an icon, an avatar, a checkbox (Poetry's item media part)."
      renders_one :end_content, doc: "After the label: a badge, a timestamp, a button (Poetry's item actions part)."
      renders_one :marker, doc: "A list bullet or counter before the start content."

      option :label, :string, doc: "The row's text, on one line with an ellipsis unless label_lines: says more."
      option :description, :string, doc: "Supporting text under the label (beside it with layout: :inline), one line with an ellipsis."
      option :as, :symbol, default: :div, doc: "The root element: div, li or span."
      option :density, :symbol, default: :balanced,
                                doc: "Block padding: compact 4px, balanced 8px, spacious 12px (and 12px inline)."
      option :align, :symbol, default: :center,
                              doc: "Where start and end content sit: center on the text, start at its top, " \
                                   "first_line centred on the label's first line."
      option :layout, :symbol, default: :stacked,
                               doc: "stacked puts the description under the label; inline keeps both on one line."
      option :label_lines, :integer, doc: "Clamps the label to 1 to 10 lines with an ellipsis."
      option :description_lines, :integer, doc: "Clamps the description to 1 to 10 lines with an ellipsis."
      option :href, :string, doc: "Makes the label a link over the label and description."
      option :target, :string, doc: "The link's target; _blank adds noopener and noreferrer to rel."
      option :rel, :string, doc: "The link's rel tokens."
      option :button, ActiveModel::Type::Value.new,
             doc: "true, or a Hash of attributes for the row's button (data: { action: ... }, commandfor:, command:): " \
                  "the whole row clicks it."
      option :highlighted, :boolean, default: false, doc: "The hover look, for a parent that moves focus with the keyboard."
      option :selected, :boolean, default: false, doc: "The selected fill, with aria-current=\"true\" (aria-selected under a selectable role)."
      option :disabled, :boolean, default: false,
                                  doc: "Half strength and no action; a link or button row keeps its tab stop with aria-disabled."

      validates :as, inclusion: { in: TAGS }
      validates :density, inclusion: { in: DENSITIES }
      validates :align, inclusion: { in: ALIGNS }
      validates :layout, inclusion: { in: LAYOUTS }
      validates :label_lines, :description_lines, inclusion: { in: 1..MAX_LINES }, allow_nil: true

      part "astryx-component-item", "The row: Poetry's item root (div, li or span) with the item's states. " \
                                    "Poetry's item-header (holding the marker), item-media (start content), item-content, " \
                                    "item-title, item-description and item-actions (end content) are its parts",
           states: {
             "data-density" => { condition: "always", values: DENSITIES.map(&:to_s) },
             "data-align" => { condition: "always", values: %w[center start first-line] },
             "data-layout" => { condition: "always", values: LAYOUTS.map(&:to_s) },
             "data-action" => { condition: "set when the row is a link or a button", values: %w[link button] },
             "data-highlighted" => "set when highlighted: is true",
             "data-selected" => "set when selected: is true",
             "data-disabled" => "set when disabled: is true, beside aria-disabled=\"true\""
           }
      part "astryx-component-item-action", "The row's own <a> or <button> inside the title, holding the label"
      part "astryx-component-item-label", "The label's text",
           states: { "data-lines" => "the clamp, 1 to 10; absent on a rich label that wraps" }
      part "astryx-component-item-description", "The description's text inside Poetry's item-description",
           states: { "data-lines" => "the clamp, 1 to 10" }
      part "astryx-component-item-marker", "The marker inside Poetry's item-header"

      # Reads the block first, which registers the slots it fills, and
      # raises without a label.
      # @api private
      def before_render
        return if rich_label.present? || label.present?

        raise ArgumentError, "astryx_component_item needs label: or a block that renders the label"
      end

      # Poetry's item as the root, holding the marker, the start content,
      # the label and description, and the end content.
      # @api private
      def call
        render(Poetry::Ui::Item::Component.new(tag: as, identity: self.class.component_title, **item_attributes)) do |item|
          item.with_header { element_tag(:span, marker, **element_attributes(:marker)) } if marker?
          item.with_media { start_content.to_s } if start_content?
          item.with_title { title_content }
          item.with_description { description_text } if description.present?
          item.with_actions { end_content.to_s } if end_content?
          nil
        end
      end

      # The root's own attributes: its layout and states as data attributes.
      def root_attributes
        attrs = { "data-density" => density.to_s, "data-align" => align.to_s.dasherize, "data-layout" => layout.to_s }
        attrs["data-action"] = action_kind.to_s if action_kind
        attrs["data-highlighted"] = "true" if highlighted
        attrs["data-selected"] = "true" if selected
        attrs["data-disabled"] = "true" if disabled
        super(attrs)
      end

      private

      # The host's attributes and the row's, for Poetry's item. The
      # selection marker sits on the element that takes focus: the row's
      # link or button, or the root when it has none.
      def item_attributes
        attrs = root_attributes.except("data-component", "aria-current")
        attrs["aria-disabled"] = "true" if disabled
        if selected && SELECTABLE_ROLES.include?(parent_role)
          attrs["aria-selected"] = "true"
        elsif current_marker && !action_kind
          attrs["aria-current"] = current_marker
        end
        attrs.transform_keys(&:to_sym)
      end

      # The role a parent gave the row; with one the row renders no action.
      def parent_role = html_attributes.get_attribute(:role).presence&.to_s

      # The host's aria-current, or "true" for a selected row.
      def current_marker
        given = html_attributes.get_attribute(:aria, :current).presence
        return given.to_s if given
        return "true" if selected && !SELECTABLE_ROLES.include?(parent_role)

        nil
      end

      # :link with href:, :button with button:, nothing under a parent's role.
      def action_kind
        return nil if parent_role
        return :link if href.present?

        :button if button.present?
      end

      # A block's own output, when there is any: the original's rich label.
      def rich_label = @rich_label ||= content.presence

      def title_content
        case action_kind
        when :link then element_tag(:a, label_text, **link_attributes.symbolize_keys)
        when :button then element_tag(:button, label_text, **button_attributes.symbolize_keys)
        else label_text
        end
      end

      def label_text
        lines = rich_label ? label_lines : label_lines || 1
        attrs = { "data-lines" => lines&.to_s }.compact
        element_tag(:span, rich_label || label, **element_attributes(:label, attrs))
      end

      def description_text
        attrs = { "data-lines" => (description_lines || 1).to_s }
        attrs["id"] = description_id if action_kind
        element_tag(:span, description, **element_attributes(:description, attrs))
      end

      def description_id = @description_id ||= "#{poetry_instance_id("astryx-component-item")}-description"

      # The original's invisible anchor; disabled, it drops the address and
      # keeps a tab stop.
      def link_attributes
        attrs = { "aria-current" => current_marker, "aria-describedby" => (description_id if description.present?) }
        if disabled
          attrs.merge!("role" => "link", "aria-disabled" => "true", "tabindex" => "0")
        else
          attrs.merge!("href" => href, **target_and_rel)
        end
        element_attributes(:action, attrs.compact)
      end

      # The original's invisible button. Disabled, it keeps its tab stop and
      # the host's wiring is left off, so it runs nothing.
      def button_attributes
        host = button.is_a?(Hash) && !disabled ? button : nil
        own = { "type" => "button", "aria-current" => current_marker, "aria-disabled" => ("true" if disabled),
                "aria-describedby" => (description_id if description.present?) }.compact
        Poetry::Core::HTML::Attributes.merged(host, element_attributes(:action, own))
      end

      # The original's target and rel: a _blank target always carries
      # noopener and noreferrer beside the host's own rel tokens.
      def target_and_rel
        return { "target" => target, "rel" => rel }.compact_blank unless target == "_blank"

        tokens = rel.to_s.split
        BLANK_REL.each { tokens << it unless tokens.include?(it) }
        { "target" => target, "rel" => tokens.join(" ") }
      end
    end
  end
end
