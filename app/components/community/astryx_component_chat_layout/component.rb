# frozen_string_literal: true

module Community
  module AstryxComponentChatLayout
    # The shell of a full chat: the transcript fills the layout and
    # scrolls, and a dock at its bottom holds the composer over a frosted
    # layer, with the scroll-to-bottom pill just above it. The transcript
    # is Poetry's message scroller, which follows the newest message while
    # the reader sits at the bottom, lets go when they scroll up and keeps
    # their place as rows arrive; the block is its rows. Short, the rows
    # rest at the bottom, over the composer.
    #
    # The layout's controller measures the dock, so the transcript ends
    # 24px above it, and brings a transcript that follows the bottom to
    # its end whenever the dock's height changes. It drives the pill: it
    # shows once the reader is more than 100px from the bottom, expands to
    # New messages when a row arrives while they are away, and takes them
    # to the bottom when pressed; it hides again at the bottom.
    #
    # Two densities, as in the original. density: is the layout's (its
    # ChatLayout): the dock's padding and the frosted layer's height, and
    # spacious holds the transcript and the composer to 800px with 16px
    # at the transcript's sides. list_density: is the rows' (its
    # ChatMessageList, balanced unless set): their gap and their padding.
    # list_gap: spaces the rows apart from it.
    #
    # Adapted from Astryx's ChatLayout (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Chat/ChatLayout.tsx, useChatStreamScroll.ts and
    # useChatNewMessages.ts at v0.7.22, with the rows' spacing of its
    # ChatMessageList.tsx. The original's own follow-and-spring engine is
    # Poetry's message scroller here.
    #
    # @example A chat filling its panel
    #   <div class="h-[36rem]">
    #     <%= astryx_component_chat_layout(id: "chat") do |layout| %>
    #       <% layout.with_composer { poetry_composer(id: "chat-composer", url: messages_path) } %>
    #       <% @messages.each do |message| %>
    #         <%= poetry_message_scroller_item(id: message.id, dom_id: dom_id(message)) do %>
    #           <%= poetry_bubble(variant: :secondary) { message.body } %>
    #         <% end %>
    #       <% end %>
    #     <% end %>
    #   </div>
    #
    # @example A spacious chat whose rows are a balanced list, the original's ChatMessageList default
    #   <%= astryx_component_chat_layout(id: "chat", density: :spacious, list_density: :balanced) do |layout| %>
    #     <% layout.with_composer { poetry_composer(id: "chat-composer", url: messages_path) } %>
    #     <% @messages.each do |message| %>
    #       <%= poetry_message_scroller_item(id: message.id, dom_id: dom_id(message)) do %>
    #         <%= poetry_bubble(variant: :secondary) { message.body } %>
    #       <% end %>
    #     <% end %>
    #   <% end %>
    #
    # @example A new conversation, compact throughout, with no pill
    #   <%= astryx_component_chat_layout(id: "side-chat", density: :compact, list_density: :compact, scroll_button: false) do |layout| %>
    #     <% layout.with_composer { poetry_composer(id: "side-composer", url: messages_path) } %>
    #     <% layout.with_empty_state { tag.p("No messages yet", class: "text-sm text-muted-foreground") } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_chat_layout

      DENSITIES = %i[compact balanced spacious].freeze
      # The spacing steps the rows' gap may take, as the original's
      # ChatMessageList lists them.
      LIST_GAPS = [ 0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10 ].freeze

      AGENT_RULES = [
        "Give the layout a height to fill (a panel with a height, or a flex column): it fills its parent, and " \
        "the transcript scrolls inside it.",
        "Rows are poetry_message_scroller_item(id: message.id) holding the Astryx chat message port; append new " \
        "ones with a Turbo Stream to \"<id>-messages\", as on poetry_message_scroller.",
        "density: is the layout's (dock, frosted layer, spacious's 800px column); list_density: is the rows' " \
        "(balanced unless set, as the original's ChatMessageList): pass the same density to each chat message.",
        "The composer goes in with_composer (the Astryx chat composer port); with_empty_state shows while the " \
        "transcript has no rows.",
        "Never wrap the layout in another scroll container: the transcript is the one that scrolls."
      ].freeze

      renders_one :composer, doc: "The composer docked at the bottom over the frosted layer: the Astryx chat composer port."
      renders_one :empty_state, doc: "Shown, centred over the transcript, while it has no rows."

      use_stimulus do
        on :root do
          controller(:"community--astryx-component-chat-layout") do
            register
            action :pinned, on: event(:message_scroller, :pinned)
            action :refresh, on: [ event(:message_scroller, :mode), event(:message_scroller, :scrollable),
                                   :"turbo:morph-element" ]
          end
        end
        on :scroller do
          controller(:"community--astryx-component-chat-layout") { target :scroller }
        end
        on :dock do
          controller(:"community--astryx-component-chat-layout") { target :dock }
        end
        on :pill do
          controller(:"community--astryx-component-chat-layout") { target :button }
        end
        on :pill_button do
          controller(:"community--astryx-component-chat-layout") { action :scroll_to_end }
        end
      end

      style :density, default: :balanced, variants: DENSITIES,
                      doc: "The layout's: the dock's sides are padded 8, 12 or 16px and the frosted layer is 80, " \
                           "100 or 120px tall; spacious also holds the transcript and the composer to 800px, the " \
                           "transcript with 16px at its sides. The rows follow list_density:."
      style :list_density, default: :balanced, variants: DENSITIES,
                           doc: "The rows' (the original's ChatMessageList density): compact spaces them 8px and " \
                                "pads them 8px by 12px, balanced 16px all round, spacious 24px. Pass the same " \
                                "density: to each chat message."

      option :id, :string, required: true,
                           doc: "The transcript's id: Poetry's message scroller, whose rows element is " \
                                "\"<id>-messages\", the Turbo Stream append target."
      option :scroll_button, :boolean, default: true,
                                       doc: "Renders the scroll-to-bottom pill in the dock; false leaves it out."
      option :list_gap, ActiveModel::Type::Value.new,
             doc: "The gap between rows in spacing steps (0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8 or 10) over " \
                  "list_density:'s; the rows' padding stays list_density:'s."

      validates :list_gap, inclusion: { in: LIST_GAPS }, allow_nil: true

      part "astryx-component-chat-layout", "The shell: the transcript filling it and the dock over its bottom; " \
                                           "a size container, with --astryx-component-chat-layout-dock set to " \
                                           "the dock's height",
           states: {
             "data-density" => { condition: "always", values: DENSITIES.map(&:to_s) },
             "data-list-density" => { condition: "always", values: DENSITIES.map(&:to_s) },
             "data-list-gap" => "set with list_gap:, the step the rows are spaced by"
           }
      part "astryx-component-chat-layout-empty", "The empty state, centred over the transcript while it has no rows"
      part "astryx-component-chat-layout-dock", "The dock over the transcript's bottom: the pill, the frosted " \
                                                "layer and the composer; it takes no pointer itself"
      part "astryx-component-chat-layout-blur", "The frosted layer: a 12px backdrop blur, faded in at its top"
      part "astryx-component-chat-layout-composer", "The composer's region, padded by density"
      part "astryx-component-chat-layout-composer-inner", "The composer's column, 800px at most when spacious"

      # Runs the block first, so the composer and the empty state it sets
      # are there when the template reads them.
      # @api private
      def before_render
        content
      end

      # The root's two densities and the rows' gap, for the stylesheet.
      def root_attributes
        attrs = { "data-density" => density.to_s, "data-list-density" => list_density.to_s }
        attrs["data-list-gap"] = list_gap_step if list_gap_step
        super(attrs)
      end

      private

      # Poetry's message scroller with its own jump button left out: the
      # pill in the dock stands for it.
      def scroller
        Poetry::Ui::MessageScroller::Component.new(id:, jump_button: false, **stimulus_attributes_for(:scroller))
      end

      # The pill, held collapsed with its New messages label for the
      # controller to show and expand.
      def scroll_button_pill
        Community::AstryxComponentChatLayoutScrollButton::Component.new(
          label: t("community.astryx_component_chat_layout.new_messages", default: "New messages"),
          expanded: false, button_attributes: stimulus_attributes_for(:pill_button),
          **stimulus_attributes_for(:pill)
        )
      end

      def empty? = content.blank?

      # The gap's step as the stylesheet names it: 4 for 4.0, 0.5 as given.
      def list_gap_step
        return if list_gap.nil?

        step = list_gap.to_f
        step == step.floor ? step.to_i.to_s : step.to_s
      end
    end
  end
end
