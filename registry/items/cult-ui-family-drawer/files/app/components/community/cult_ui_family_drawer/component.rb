# frozen_string_literal: true

module Community
  module CultUiFamilyDrawer
    # A bottom sheet that floats 16px off the window's edges, at most 361px
    # wide with 36px corners, and moves between views. The server renders
    # every view, only default_view: shown; a button that names another
    # view (to:, or data-cult-ui-family-drawer-to on any control) swaps
    # them in place: the old view fades and shrinks to 96% while the new
    # one grows in over it, both over 0.15 to 0.27 s by how far the height
    # moves, and the sheet's height follows the new view over 0.27 s. Focus
    # moves to the new view's title. Closing the sheet, however it closes,
    # puts it back on its default view.
    #
    # The sheet is Poetry's drawer (direction :down): its slide, swipe,
    # backdrop, focus trap and Escape. Each view names itself: title (or
    # header, which draws an icon, the title and a description) is the
    # dialog's accessible name while that view shows, and description its
    # description. The block yields the drawer and its parts: with_trigger,
    # with_view, title, description, header, button (a full-width row) and
    # secondary_button (a round action, coloured by its class:).
    #
    # Adapted from cult-ui's family-drawer (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The
    # original takes its views as a registry of components and a hook that
    # switches them; here the views are slots the server renders, the
    # switch is a named control, and its onViewChange callback is the
    # community--cult-ui-family-drawer:change event.
    #
    # @example A menu with a settings view
    #   <%= cult_ui_family_drawer do |drawer| %>
    #     <% drawer.with_trigger { "Open menu" } %>
    #     <% drawer.with_view(:default) do %>
    #       <%= drawer.title { "Menu" } %>
    #       <%= drawer.button(to: :settings) { "Settings" } %>
    #     <% end %>
    #     <% drawer.with_view(:settings) do %>
    #       <%= drawer.header(title: "Settings", description: "Your preferences.") %>
    #       <%= drawer.secondary_button(to: :default) { "Back" } %>
    #     <% end %>
    #   <% end %>
    # @example A view that moves on by itself
    #   <% drawer.with_view(:processing, advance_to: :done, after: 3) do %>
    #     <%= drawer.header(title: "Processing...", description: "This takes a moment.") %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_family_drawer

      CONTROLLER = :"community--cult-ui-family-drawer"
      # The view a control switches to, on any control inside the drawer.
      TO = "data-cult-ui-family-drawer-to"
      VIEW = "data-cult-ui-family-drawer-view"

      AGENT_RULES = [
        "Every view is a with_view(name) block, and every view renders a title (drawer.title or drawer.header): " \
        "it is the dialog's accessible name while the view shows.",
        "default_view: names the view the drawer opens on (\"default\" unless given); closing it returns there.",
        "A control switches views by naming one: drawer.button(to: :settings), drawer.secondary_button(to: :default), " \
        "or data: { cult_ui_family_drawer_to: \"settings\" } on any button inside a view.",
        "secondary_button takes its colours through class: (bg-primary text-primary-foreground); it is " \
        "bg-secondary when none are given.",
        "with_view(name, advance_to: :next, after: 3) moves on to the next view by itself 3 seconds after it shows."
      ].freeze

      SLOT_RENDERS = { trigger: Poetry::Ui::Button::Component }.freeze

      renders_one :trigger,
                  doc: "The words of the pill that opens the drawer (keywords are Button props).",
                  renders: lambda { |**options, &block|
                    @trigger_options = options
                    block ? block.call : ""
                  }

      renders_many :views,
                   doc: "The drawer's views, by name: with_view(:settings) { ... }. Only default_view: shows " \
                        "when the drawer opens. advance_to: and after: (seconds) move on to another view by itself.",
                   renders: lambda { |name, advance_to: nil, after: nil, **attributes, &block|
                     key = name.to_s
                     raise ArgumentError, "CultUiFamilyDrawer has two views named #{key}" if view_names.include?(key)

                     view_names << key
                     @rendering_view = key
                     inner = block ? block.call : ""
                     @rendering_view = nil
                     element_tag(:div, inner, **view_attributes(key, advance_to, after, attributes))
                   }

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :default_view
            action :navigate, on: :click
          end
        end
        on :content do
          controller(CONTROLLER) { target :content }
        end
        on :view do
          controller(CONTROLLER) { target :view }
        end
      end

      option :default_view, :string, default: "default", doc: "The view the drawer opens on, and returns to on close."
      option :open, :boolean, default: false,
                              doc: "Opens the drawer when the page arrives, for a drawer the server decides is open " \
                                   "(Poetry's drawer open:)."
      option :close_button, :boolean, default: true, doc: "Renders the round close button in the top corner."

      part "cult-ui-family-drawer", "The root: the trigger and Poetry's drawer; the sheet's look keys on this slot"
      part "cult-ui-family-drawer-close", "The round close button, 32px in the top corner"
      part "cult-ui-family-drawer-content", "The box whose height follows the shown view"
      part "cult-ui-family-drawer-wrapper", "The padding round the views"
      part "cult-ui-family-drawer-stack", "Where the views sit; a leaving view lies over the new one"
      part "cult-ui-family-drawer-view", "One view, named by data-cult-ui-family-drawer-view; hidden unless shown",
           states: { "data-exiting" => "the view is leaving: out of the flow, over the new view, as it fades" }
      part "cult-ui-family-drawer-header", "header: an icon, the view's title and its description"
      part "cult-ui-family-drawer-title", "title: the view's heading, the dialog's name while it shows"
      part "cult-ui-family-drawer-description", "description: the view's muted copy, the dialog's description"
      part "cult-ui-family-drawer-button", "button: a full-width row on the muted surface"
      part "cult-ui-family-drawer-secondary-button", "secondary_button: a round action, coloured by its class:"

      # Raises unless every view has a title and default_view: is one of them.
      def before_render
        raise ArgumentError, "CultUiFamilyDrawer requires a with_view block" if views.empty?
        unless view_names.include?(default_view.to_s)
          raise ArgumentError, "CultUiFamilyDrawer default_view: #{default_view} names no view (#{view_names.join(", ")})"
        end

        untitled = view_names - titles.keys
        return if untitled.empty?

        raise ArgumentError, "CultUiFamilyDrawer views need a title or header: #{untitled.join(", ")}"
      end

      # The view's heading: the dialog's accessible name while the view
      # shows, and where focus lands when a switch brings the view in.
      #
      # @param text [String, nil] the words, or a block
      # @param attributes [Hash] the heading's own attributes (class merges)
      # @return [ActiveSupport::SafeBuffer] the h2
      def title(text = nil, **attributes, &block)
        words = block ? helpers.capture(&block) : text.to_s
        view = current_view!("title")
        raise ArgumentError, "CultUiFamilyDrawer view #{view} has two titles" if titles.key?(view)

        titles[view] = helpers.strip_tags(words.to_s).squish
        own = { "id" => part_id(view, "title"), "tabindex" => "-1" }
        element_tag(:h2, words, **part_attributes(:title, attributes, own))
      end

      # The view's muted copy, the dialog's description while the view shows.
      #
      # @param text [String, nil] the words, or a block
      # @param attributes [Hash] the paragraph's own attributes (class merges)
      # @return [ActiveSupport::SafeBuffer] the p
      def description(text = nil, **attributes, &block)
        words = block ? helpers.capture(&block) : text.to_s
        view = current_view!("description")
        raise ArgumentError, "CultUiFamilyDrawer view #{view} has two descriptions" if described.include?(view)

        described << view
        element_tag(:p, words, **part_attributes(:description, attributes, { "id" => part_id(view, "description") }))
      end

      # An icon over the view's title and description, 21px below the top.
      #
      # @param title [String] the view's title
      # @param description [String, nil] its description
      # @param icon [String, nil] markup drawn above the title (poetry_icon, an emoji in a span)
      # @param attributes [Hash] the header's own attributes (class merges)
      # @return [ActiveSupport::SafeBuffer] the header
      def header(title:, description: nil, icon: nil, **attributes)
        parts = [ icon, title(title, class: css(:header_title)) ]
        parts << description(description, class: css(:header_description)) if description.present?
        element_tag(:header, safe_join(parts.compact), **part_attributes(:header, attributes))
      end

      # A full-width row on the muted surface, 48px tall: an icon and its
      # words. to: switches to that view.
      #
      # @param to [Symbol, String, nil] the view it shows
      # @param close [Boolean] closes the drawer instead
      # @param attributes [Hash] the button's own attributes (class merges)
      # @return [ActiveSupport::SafeBuffer] the button
      def button(text = nil, to: nil, close: false, **attributes, &block)
        action_button(:button, text, to, close, attributes, &block)
      end

      # A round action, 48px tall, centred. Its colours come from class:
      # (bg-primary text-primary-foreground); bg-secondary when none are
      # given. to: switches to that view.
      #
      # @param to [Symbol, String, nil] the view it shows
      # @param close [Boolean] closes the drawer instead
      # @param attributes [Hash] the button's own attributes (class merges)
      # @return [ActiveSupport::SafeBuffer] the button
      def secondary_button(text = nil, to: nil, close: false, **attributes, &block)
        action_button(:secondary_button, text, to, close, attributes, &block)
      end

      private

      # Poetry's drawer, which this one renders inside its root.
      def drawer
        Poetry::Ui::Drawer::Component.new(direction: :down, open: open, id: "#{instance_id}-drawer")
      end

      def trigger_options
        options = (@trigger_options || {}).dup
        options[:variant] ||= :outline
        options[:class] = classnames(css(:trigger), options[:class])
        options
      end

      # The title Poetry's drawer requires: the default view's, until the
      # controller points the dialog's name at the shown view's own title.
      def default_title = titles.fetch(default_view.to_s)

      def close_attributes
        element_attributes(:close, { "type" => "button", "aria-label" => "Close",
                                     "data-action" => "click->poetry--core--drawer#close" })
      end

      def instance_id = @instance_id ||= poetry_instance_id("cult-ui-family-drawer")

      def view_names = @view_names ||= []

      def titles = @titles ||= {}

      def described = @described ||= []

      def part_id(view, part) = "#{instance_id}-#{view.parameterize}-#{part}"

      def current_view!(part)
        @rendering_view || raise(ArgumentError, "CultUiFamilyDrawer #{part} belongs inside a with_view block")
      end

      def view_attributes(key, advance_to, after, attributes)
        own = { VIEW => key }
        own["hidden"] = true unless key == default_view.to_s
        if advance_to
          seconds = Float(after || 0)
          raise ArgumentError, "CultUiFamilyDrawer after: must be 0 or more seconds" if seconds.negative?

          own["data-cult-ui-family-drawer-advance-to"] = advance_to.to_s
          own["data-cult-ui-family-drawer-advance-after"] = (seconds * 1000).round.to_s
        end
        part_attributes(:view, attributes, own)
      end

      def action_button(part, text, to, close, attributes, &block)
        words = block ? helpers.capture(&block) : text.to_s
        own = { "type" => "button" }
        own[TO] = to.to_s if to
        own["data-action"] = "click->poetry--core--drawer#close" if close
        element_tag(:button, words, **part_attributes(part, attributes, own))
      end

      # A part's attributes: its slot, wiring and classes, the caller's
      # classes merged after the dictionary's.
      def part_attributes(part, attributes, own = {})
        attributes = attributes.dup
        given = attributes.delete(:class) || attributes.delete("class")
        element_attributes(part, own.merge("class" => classnames(css(part), given)).merge(attributes))
      end
    end
  end
end
