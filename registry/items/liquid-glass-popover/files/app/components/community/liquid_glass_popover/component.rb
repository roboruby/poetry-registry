# frozen_string_literal: true

module Community
  module LiquidGlassPopover
    # A small surface its button unfolds into, right where the button is:
    # Poetry's popover, its trigger a pill of clear glass and its panel a
    # card of frosted glass. Pressed, the button lets go of its label and
    # its glass grows over it into the panel, round all the way, a little
    # past its size and then settled, coming up into place from below
    # (from: :top brings it down from above), while the content fades up
    # inside and moves with the glass. Closing is a calmer motion: the
    # content fades first, the panel slides back into the button and the
    # button's label comes back letter by letter.
    #
    # The server renders Poetry's popover, finished: the trigger a
    # translucent pill and the panel a frosted card, the look that stays
    # without WebGL2. A Stimulus controller loads the core's popup
    # (glass_popup.js) and plays its opening and closing on Poetry's own
    # open state. Poetry owns the behaviour: the panel's placement, focus
    # moving into it and back to the trigger, Escape and the press outside.
    #
    # The block builds the panel: popover.with_trigger { ... } is the
    # button's content, with_title names the panel (an h2) and
    # with_description says what it is for; the rest of the block is the
    # panel's content, where popover.close { ... } is a button that closes
    # it (variant: :quiet or :solid).
    #
    # Adapted from Liquid Glass's GlassPopover (MIT, Copyright (c) 2026
    # Bilal Abdullah Gürşen), https://github.com/bilalgursen/liquid-glass.
    # The glass is liquid-glass-liquid-glass's popup.
    #
    # @example A reminder picked from the button
    #   <%= liquid_glass_popover do |popover| %>
    #     <% popover.with_trigger do %><%= poetry_icon(name: :"alarm-clock") %>Remind me<% end %>
    #     <% popover.with_title { "Remind me" } %>
    #     <% popover.with_description { "We will send one notification, then leave you alone." } %>
    #     <%= popover.close(value: "hour") { "In an hour" } %>
    #     <%= popover.close(value: "tomorrow") { "Tomorrow morning" } %>
    #   <% end %>
    # @example Grown from the button's edge, down from above, at the quick tempo
    #   <%= liquid_glass_popover(over: :edge, from: :top, tempo: :quick) do |popover| %>
    #     <% popover.with_trigger(class: "h-10 px-4 text-sm") { "Share" } %>
    #     <% popover.with_title { "Share this board" } %>
    #     <%= popover.close(variant: :solid) { "Copy link" } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :liquid_glass_popover

      IDENTIFIER = "community--liquid-glass-popover"
      OVERS = %i[center edge].freeze
      FROMS = %i[top bottom].freeze
      TEMPOS = %i[default quick].freeze
      SIDES = %i[top bottom].freeze
      ALIGNS = %i[start center end].freeze
      VARIANTS = %i[quiet solid].freeze

      AGENT_RULES = [
        "Build it in the block: popover.with_trigger { \"Remind me\" } is the button and popover.with_title names the " \
        "panel; the rest of the block is the panel's content.",
        "popover.close { \"In an hour\" } is a button that closes the panel; listen for " \
        "community--liquid-glass-popover:close (detail { value }) to act on it. variant: :solid marks the main one.",
        "A plain list of actions is a dropdown menu, and choosing a value for a form is a select, not this.",
        "The trigger is clear glass: put something behind it to bend (a pattern, an image), as the demo does."
      ].freeze

      REQUIRED_SLOTS = { trigger: "the button the panel unfolds from", title: "the panel's accessible name" }.freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER.to_sym do
            register
            value :from, from: :from_name
            value :tempo, from: :tempo_name, if: :tempo
          end
        end
        on :trigger do
          controller(IDENTIFIER.to_sym) { target :trigger }
        end
        on :label do
          controller(IDENTIFIER.to_sym) { target :label }
        end
      end

      renders_one :trigger,
                  doc: "The button the panel unfolds from: its content as the block (an icon and a label), " \
                       "class: to resize it (h-12 px-5 text-[15px] by default), label: to name a button that " \
                       "shows only an icon, disabled: and other keywords for Poetry's button.",
                  renders: lambda { |**options, &block|
                    @trigger_given = [ options, block ]
                    nil
                  }
      renders_one :title, doc: "Names the panel (an h2 at the top of its content)."
      renders_one :description, doc: "Says what the panel is for, under the title."

      option :from, :symbol, default: :bottom,
                             doc: "The way the panel comes into place: :bottom (up from below) or :top (down from above)."
      option :over, :symbol, default: :center,
                             doc: ":center lays the panel around its button, the button in its middle; :edge grows " \
                                  "it from the button's own edge, away from it (see side:)."
      option :side, :symbol, default: :bottom,
                             doc: "With over: :edge, which way the panel grows from its button: :bottom or :top " \
                                  "(it flips when there is no room)."
      option :align, :symbol, default: :center, doc: "The panel's alignment against the button: :start, :center or :end."
      option :side_offset, :integer, doc: "Places the panel that many px off its button instead of over it."
      option :tempo, :symbol, doc: ":quick opens it in 250 ms and closes it in 200; :default, or the page's tempo when unset."
      option :modal, :boolean, default: false,
                               doc: "While open, the rest of the page takes no presses and focus stays in the panel."
      option :content_class, :string, doc: "Classes merged onto the panel (w-80 widens it)."

      validates :from, inclusion: { in: FROMS }
      validates :over, inclusion: { in: OVERS }
      validates :side, inclusion: { in: SIDES }
      validates :align, inclusion: { in: ALIGNS }
      validates :tempo, inclusion: { in: TEMPOS }, allow_nil: true

      part "liquid-glass-popover", "Poetry's popover root, which lays out as its contents"
      part "liquid-glass-popover-label", "The trigger's content, which sways with the glass and is spelled letter by letter"
      part "liquid-glass-popover-list", "The panel's content in one column: what the glass fades in and carries"
      part "liquid-glass-popover-title", "The panel's name, an h2"
      part "liquid-glass-popover-description", "What the panel is for, under the title"
      part "liquid-glass-popover-close", "A button that closes the panel: Poetry's button, a capsule"

      # The trigger and the title are required; evaluates the block, which sets them.
      # @api private
      def before_render
        content
        raise ArgumentError, "liquid_glass_popover needs popover.with_trigger { ... } in its block" unless @trigger_given
        raise ArgumentError, "liquid_glass_popover needs popover.with_title { ... }, the panel's name" unless title?
      end

      # A button that closes the popover, for the block: Poetry's button as a
      # capsule, :quiet (the panel's own ink at 10%, the default) or :solid
      # (the main action). A press on it lights the glass where it lands,
      # closes the panel and dispatches community--liquid-glass-popover:close
      # with its value:. Other keywords go to Poetry's button.
      #
      # @param variant [Symbol] :quiet or :solid
      # @return [ActiveSupport::SafeBuffer] the button
      def close(variant: :quiet, **options, &block)
        unless VARIANTS.include?(variant.to_sym)
          raise ArgumentError, "popover.close variant: must be one of #{VARIANTS.join(", ")}"
        end

        data = (options[:data] || {}).merge(liquid_glass_pick: "", slot: "liquid-glass-popover-close")
        button = Poetry::Ui::Button::Component.new(
          **options.except(:data, :class), variant: :ghost, size: :default, data: data,
          class: [ css(:close), css(:"close_#{variant}"), options[:class] ].compact_blank.join(" ")
        )
        render(button, &block)
      end

      # Poetry's popover: the glass trigger, and the title, the description
      # and the block's content in the list the glass carries.
      # @api private
      def call
        options, block = @trigger_given
        render(Poetry::Ui::Popover::Component.new(**popover_options)) do |popover|
          popover.with_trigger(**trigger_options(options)) { trigger_label(block) }
          element_tag(:div, safe_join([ title_tag, description_tag, content ].compact),
                      **element_attributes(:list, { "data-liquid-glass-list" => "" }))
        end
      end

      private

      def from_name = from.to_s

      def tempo_name = tempo.to_s

      def over_name = over.to_sym

      # Poetry's popover, with this item's root attributes (its controller and values, its slot and
      # the caller's own) through the identity: seam. The panel lies over its button unless
      # side_offset: places it, and is named by its title.
      def popover_options
        Poetry::Core::HTML::Attributes.merged(root_attributes.except("data-component")).symbolize_keys.merge(
          identity: self.class.component_title, side: (over_name == :center ? :bottom : side), align: align,
          side_offset: side_offset || 0, modal: modal, label: strip_tags(title.to_s).squish,
          content_class: css(:content, class: [ (css(:"over_#{over_name}") if side_offset.nil?), content_class ].compact.join(" "))
        )
      end

      # The trigger: Poetry's ghost button as the glass's host, in the original's classes.
      def trigger_options(given)
        options = given.dup
        label = options.delete(:label)
        attributes = { "data-liquid-glass-host" => "" }.merge(stimulus_attributes_for(:trigger))
        Poetry::Core::HTML::Attributes.merged(attributes, options.except(:class)).symbolize_keys.merge(
          variant: :ghost, size: :default, label: label.presence, class: css(:trigger, class: options[:class])
        )
      end

      # The button's content in one element: it goes as the glass leaves, and its text comes back
      # letter by letter.
      def trigger_label(block)
        element_tag(:span, capture(&block), **element_attributes(:label))
      end

      def title_tag = element_tag(:h2, title, **element_attributes(:title))

      # The description, with the id the controller gives the panel's aria-describedby.
      def description_tag
        return unless description?

        element_tag(:p, description, **element_attributes(:description, { "id" => description_id }))
      end

      def description_id = @description_id ||= "#{poetry_instance_id("liquid-glass-popover")}-description"
    end
  end
end
