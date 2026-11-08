# frozen_string_literal: true

module Community
  module AssistantUiComposerTriggerPopover
    # The picker a composer opens when the person types a trigger character
    # ("/" for commands, "@" for mentions): a popover anchored above the
    # host's textarea listing categories, then a category's items, filtered
    # by the text typed after the trigger. The server renders every view;
    # the controller opens it on the trigger, filters, moves the highlight
    # (arrows, data-highlighted, aria-activedescendant on the textarea),
    # chooses on Enter or Tab, closes on Escape and goes back on Back or
    # Backspace. Focus never leaves the textarea.
    #
    # In directive mode a chosen item is written into the textarea at the
    # trigger as `:type[label]{name=id} ` (the `{name=id}` part only when
    # the id differs from the label). In action mode it posts a form to
    # action_url: with item_id and item_type, and either leaves the same
    # directive behind as an audit trail or, with remove_on_execute:,
    # strips the trigger text.
    #
    # Adapted from assistant-ui's composer-trigger-popover (MIT, Copyright
    # (c) 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example Slash commands over the composer
    #   <div class="relative">
    #     <%= poetry_textarea(id: "composer", name: "message") %>
    #     <%= assistant_ui_composer_trigger_popover(for: "composer", categories: @commands,
    #                                               icon_map: { "writing" => "pen-line" }) %>
    #   </div>
    class Component < Poetry::Core::Component
      helper :assistant_ui_composer_trigger_popover

      MODES = %i[directive action].freeze

      AGENT_RULES = [
        "Render it inside a relative wrapper beside the textarea whose id is for:; it opens above that textarea.",
        "categories: is an array of {id:, label:, items: [{id:, type:, label:, description:, icon:}]} hashes, string or symbol keys.",
        "mode: :action posts item_id and item_type to action_url:; mode: :directive writes :type[label]{name=id} into the textarea."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-composer-trigger-popover" do
            register
            value :trigger
            value :for, from: :target_id
            value :mode, from: :mode_name
            value :remove_on_execute
          end
        end
      end

      option :for, :string, required: true, doc: "The id of the composer textarea the popover binds to."
      option :trigger, :string, default: "/", doc: "The character that opens the popover."
      option :categories, ActiveModel::Type::Value.new, default: [],
             doc: "An array of {id:, label:, items: [{id:, type:, label:, description:, icon:}]} hashes."
      option :icon_map, ActiveModel::Type::Value.new, default: {},
             doc: "Category id or item icon key to a lucide icon name."
      option :fallback_icon, :symbol, default: :sparkles, doc: "The lucide icon when icon_map has no entry."
      option :back_label, :string, default: "Back", doc: "The back button's label."
      option :empty_categories_label, :string, default: "No items available", doc: "Shown when there are no categories."
      option :empty_items_label, :string, default: "No matching items", doc: "Shown when no item matches."
      option :loading_label, :string, default: "Loading…", doc: "Shown in an empty item list while loading: is true."
      option :loading, :boolean, default: false, doc: "The host is still fetching items."
      option :mode, :symbol, default: :directive, doc: "directive writes the item into the textarea; action posts it to action_url:."
      option :action_url, :string, doc: "Where a chosen item posts in action mode, as item_id and item_type."
      option :remove_on_execute, :boolean, default: false, doc: "In action mode, strip the trigger text instead of leaving the directive."
      option :open, :boolean, default: false, doc: "Server-renders the popover open (a saved page has no typing)."
      option :open_category, :string, doc: "With open:, the category whose items show instead of the categories."

      validates :mode, inclusion: { in: MODES }

      part "assistant-ui-composer-trigger-popover", "The panel anchored above the textarea",
           states: { "data-view" => { condition: "which list shows", values: %w[categories items search] } }
      part "assistant-ui-composer-trigger-popover-categories", "The categories listbox"
      part "assistant-ui-composer-trigger-popover-category", "One category option",
           states: { "data-highlighted" => { condition: "the highlighted option", values: %w[true] } }
      part "assistant-ui-composer-trigger-popover-items", "One category's items view, with its back button"
      part "assistant-ui-composer-trigger-popover-back", "The back button returning to the categories"
      part "assistant-ui-composer-trigger-popover-list", "One category's items listbox"
      part "assistant-ui-composer-trigger-popover-item", "One item option",
           states: { "data-highlighted" => { condition: "the highlighted option", values: %w[true] } }
      part "assistant-ui-composer-trigger-popover-empty", "The empty or loading line"

      def root_attributes
        super("id" => popover_id, "hidden" => !open, "data-view" => view)
      end

      private

      def target_id = self.for.to_s

      def mode_name = mode.to_s

      def popover_id = @html_attributes["id"].presence || "#{target_id}-trigger-popover"

      def view = open && open_category.present? ? "items" : "categories"

      # Each category as an indifferent hash with its items the same.
      def category_list
        @category_list ||= Array(categories).map do |category|
          category = category.to_h.with_indifferent_access
          category[:items] = Array(category[:items]).map { |item| item.to_h.with_indifferent_access }
          category
        end
      end

      def icon_for(key)
        name = icon_map.to_h.with_indifferent_access[key.to_s] if key.present?
        (name.presence || fallback_icon).to_sym
      end

      def dom_part(value) = value.to_s.parameterize.presence || "x"

      def category_dom_id(category) = "#{popover_id}-category-#{dom_part(category[:id])}"

      def list_dom_id(category) = "#{popover_id}-list-#{dom_part(category[:id])}"

      def item_dom_id(category, item) = "#{popover_id}-item-#{dom_part(category[:id])}-#{dom_part(item[:id])}"

      def items_open?(category) = open && open_category.present? && category[:id].to_s == open_category.to_s

      def category_highlighted?(index) = open && open_category.blank? && index.zero?

      def item_highlighted?(category, index) = items_open?(category) && index.zero?

      def target_name(name) = { "data-community--assistant-ui-composer-trigger-popover-target" => name }

      def highlighted_attribute(on) = on ? { "data-highlighted" => "true", "aria-selected" => "true" } : { "aria-selected" => "false" }

      def category_attributes(category, index)
        element_attributes(:category, {
          "id" => category_dom_id(category), "role" => "option", "data-category-id" => category[:id].to_s,
          "data-label" => category[:label].to_s, **target_name("category")
        }.merge(highlighted_attribute(category_highlighted?(index))))
      end

      def items_attributes(category)
        element_attributes(:items, { "data-category-id" => category[:id].to_s, "hidden" => !items_open?(category),
                                     **target_name("view") })
      end

      def item_attributes(category, item, index)
        element_attributes(:item, {
          "id" => item_dom_id(category, item), "role" => "option", "data-item-id" => item[:id].to_s,
          "data-item-type" => item[:type].to_s, "data-label" => item[:label].to_s, **target_name("item")
        }.merge(highlighted_attribute(item_highlighted?(category, index))))
      end

      def action? = mode == :action
    end
  end
end
