# frozen_string_literal: true

module Community
  module AssistantUiElementsSurfaces
    # The two small labels the assistant-ui elements share.
    #
    # kind: :shimmer is ShimmerLabel: a span whose text a soft highlight
    # sweeps across while active: (default true), for a label that is still
    # working ("Thinking...", "Searching the web"): tw-shimmer's shimmer, its
    # rules carried into the item's stylesheet. The server flips active: when
    # the work ends; under reduced motion the text stays plain.
    #
    # kind: :swap is SwapLabel: two labels stacked in one cell, the active:
    # one (0 or 1) shown and the other blurred out, the box's width easing
    # to the shown one's ("Copy" / "Copied"). The server renders both layers
    # with the active one visible and no width, so it reads right without
    # JavaScript; a small controller measures the active layer, sets the
    # width and follows its resizes. Change active: by a Turbo morph or by
    # setting the root's data-community--assistant-ui-elements-surfaces-active-value.
    #
    # The class constants (PAPER, GHOST_BUTTON, MONO, ...) live in
    # Community::AssistantUiElementsSurfacesHelper.
    #
    # Adapted from @assistant-ui/elements-surfaces (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui; the
    # shimmer from tw-shimmer 0.4.14 (MIT, AgentbaseAI Inc.).
    #
    # @example A shimmering label
    #   <%= assistant_ui_elements_surfaces(kind: :shimmer) { "Thinking" } %>
    # @example A copy button's label
    #   <%= assistant_ui_elements_surfaces(kind: :swap, labels: ["Copy", "Copied"], active: copied ? 1 : 0) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_surfaces

      CONTROLLER = :"community--assistant-ui-elements-surfaces"
      KINDS = %i[shimmer swap].freeze
      SURFACES = Community::AssistantUiElementsSurfacesHelper

      AGENT_RULES = [
        "kind: :shimmer wraps the block (or text:) in a span the highlight sweeps while active: is true; the server flips it.",
        "kind: :swap takes two labels: (strings) or two with_layer blocks, and active: 0 or 1."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register if: :swap?
            value :active, from: :active_index, if: :swap?
            value :in_class, SURFACES::LABEL_SWAP_IN, if: :swap?
            value :out_class, SURFACES::LABEL_SWAP_OUT, if: :swap?
            action :remember, on: "turbo:before-morph-element", if: :swap?
            action :morphed, on: "turbo:morph-element", if: :swap?
          end
        end
        on :layer do
          controller(CONTROLLER) { target :layer }
        end
      end

      renders_many :layers,
                   doc: "kind: :swap, one of its two labels (an icon and text, say); in place of labels:.",
                   renders: lambda { |&block|
                     layer_blocks << block
                     nil
                   }

      option :active, ActiveModel::Type::Value.new,
             doc: "shimmer: true or false (default true). swap: the shown layer, 0 or 1 (default 0)."
      option :text, :string, doc: "kind: :shimmer, the label when no block is given."
      option :labels, ActiveModel::Type::Value.new, default: [], doc: "kind: :swap, the two labels as strings."
      style :kind, default: :shimmer, variants: KINDS, doc: "shimmer (ShimmerLabel) or swap (SwapLabel)."

      validates :kind, inclusion: { in: KINDS }

      part "assistant-ui-elements-surfaces", "The span: the shimmering label, or the swap box",
           states: { "data-kind" => { condition: "the kind", values: %w[shimmer swap] },
                     "data-shimmer" => "set while the shimmer runs" }
      part "assistant-ui-elements-surfaces-layer", "kind: :swap, one of the two stacked labels"

      def root_attributes
        attrs = { "data-kind" => kind }
        attrs["data-shimmer"] = "" if shimmering?
        own = super(attrs)
        # The shimmer is a class (the item stylesheet's), set after the
        # dictionary merge so the caller's classes stay beside it.
        own["class"] = class_names(own["class"], SURFACES::SHIMMER) if shimmering?
        own
      end

      private

      def swap? = kind.to_sym == :swap

      def shimmering? = !swap? && active != false && active.to_s != "false"

      def active_index = active.to_i.clamp(0, 1)

      def layer_blocks = (@layer_blocks ||= [])

      # The two layers' content: with_layer blocks, else labels:.
      def layers_content
        if layers? && layer_blocks.any?
          layer_blocks.first(2).map { capture(&_1) }
        else
          Array(labels).first(2).map(&:to_s)
        end
      end

      def layer_attributes(index)
        shown = index == active_index
        element_attributes(:layer, { "class" => class_names(css(:layer), shown ? SURFACES::LABEL_SWAP_IN : SURFACES::LABEL_SWAP_OUT),
                                     "aria-hidden" => (!shown).to_s })
      end
    end
  end
end
