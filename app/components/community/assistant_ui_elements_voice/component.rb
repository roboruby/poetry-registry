# frozen_string_literal: true

module Community
  module AssistantUiElementsVoice
    # A voice assistant's orb: a glossy sphere of drifting noise that a
    # WebGL2 shader draws on a canvas, faster, brighter and more turbulent
    # as the session moves from idle through connecting (a pulse),
    # listening and speaking, and dim and grey when muted. The state is set
    # by the server (data-state, and the controller's state value, which a
    # Turbo morph or a host's script can change: the orb eases to the new
    # state without restarting); volume: (0 to 1, a host's audio meter can
    # write the value) adds speed, turbulence and glow. Four colour
    # palettes. Before the first frame, and where WebGL2 is missing, a
    # static CSS orb in the same colours stands in. Under reduced motion
    # the orb is one still frame. Decorative: role="img" with a label that
    # names the state.
    #
    # Adapted from assistant-ui's elements-voice (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example The orb beside a voice session's controls
    #   <%= assistant_ui_elements_voice(state: session.state, variant: :violet, class: "size-24") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_voice

      STATES = %w[idle connecting listening speaking muted].freeze
      VARIANTS = %w[default blue violet emerald].freeze

      AGENT_RULES = [
        "state: is idle, connecting, listening, speaking or muted; variant: is default, blue, violet or emerald.",
        "volume: is 0 to 1 (clamped). Change the state with a Turbo Stream replace or morph, or by writing the root's " \
        "data-community--assistant-ui-elements-voice-state-value; the orb eases to it.",
        "It is size-16 by default; class: sets another size (size-32)."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-elements-voice" do
            register
            value :state, from: :state_name
            value :volume, from: :volume_level
            value :variant, from: :variant_name
          end
        end
        on :canvas do
          controller :"community--assistant-ui-elements-voice" do
            target :canvas
          end
        end
      end

      option :state, :string, default: "idle", doc: "The session state: idle, connecting, listening, speaking or muted."
      option :volume, :float, default: 0.0, doc: "The audio level, 0 to 1; adds speed, turbulence and glow."
      option :variant, :string, default: "default", doc: "The palette: default (grey), blue, violet or emerald."

      validate :known_names

      part "assistant-ui-elements-voice", "The root (role=img), sized by class:",
           states: {
             "data-state" => { condition: "always - the session state", values: STATES },
             "data-variant" => { condition: "always - the palette", values: VARIANTS },
             "data-live" => { condition: "once the shader has drawn a frame", values: %w[true] }
           }
      part "assistant-ui-elements-voice-fallback", "The static CSS orb shown until the shader draws"
      part "assistant-ui-elements-voice-canvas", "The canvas the shader draws on"

      def root_attributes
        super("role" => "img", "aria-label" => label, "data-state" => state_name, "data-variant" => variant_name)
      end

      private

      def state_name = state.to_s.downcase

      def variant_name = variant.to_s.downcase

      def volume_level = volume.to_f.clamp(0.0, 1.0)

      def label
        t("community.assistant_ui_elements_voice.label", state: state_name, default: "Voice assistant, %{state}")
      end

      def known_names
        errors.add(:state, "#{state.inspect} is not one of #{STATES.join(", ")}") unless STATES.include?(state_name)
        errors.add(:variant, "#{variant.inspect} is not one of #{VARIANTS.join(", ")}") unless VARIANTS.include?(variant_name)
      end
    end
  end
end
