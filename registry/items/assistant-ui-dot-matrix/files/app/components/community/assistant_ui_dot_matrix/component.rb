# frozen_string_literal: true

module Community
  module AssistantUiDotMatrix
    # A tiny 5x5 dot-matrix status indicator with 20 named states. Dots
    # inherit the text colour and blink in state-specific patterns (twinkle,
    # waves, ripples, sweeps, equalizer columns) or hold a glyph (check,
    # cross, bang, info, pause, stop, record). The server works out every
    # dot's opacity and animation timing, so the markup is the same on every
    # render and a state change cross-fades per dot.
    #
    # Adapted from assistant-ui/dot-matrix (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A thread's running indicator
    #   <%= assistant_ui_dot_matrix(state: message[:status] == "running" ? :loading : :success) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_dot_matrix

      GRID = 5
      CENTER = (GRID - 1) / 2.0
      MASK = 0xFFFFFFFF

      # The original's bit-mixing hash. Math.imul is 32-bit wrapping
      # multiplication and >>> is a shift on the unsigned value, so every
      # step is masked to 32 bits. Takes a range in milliseconds and returns
      # seconds.
      def self.mix(n, salt, range)
        h = ((n * 374_761_393) + (salt * 668_265_263)) & MASK
        h = ((h ^ (h >> 13)) * 1_274_126_177) & MASK
        # JS: the last XOR yields a signed int32 and % keeps the dividend's sign,
        # so the original returns negative values for about half the inputs.
        x = h ^ (h >> 16)
        x -= 0x1_0000_0000 if x >= 0x8000_0000
        x.remainder(range) / 1000.0
      end

      def self.glyph(dots) = dots.map { |row, col| (row * GRID) + col }.to_set.freeze

      CHECK = glyph([ [ 1, 4 ], [ 2, 3 ], [ 3, 0 ], [ 3, 2 ], [ 4, 1 ] ])
      CROSS = glyph([ [ 0, 0 ], [ 0, 4 ], [ 1, 1 ], [ 1, 3 ], [ 2, 2 ], [ 3, 1 ], [ 3, 3 ], [ 4, 0 ], [ 4, 4 ] ])
      BANG = glyph([ [ 0, 2 ], [ 1, 2 ], [ 2, 2 ], [ 4, 2 ] ])
      INFO = glyph([ [ 0, 2 ], [ 2, 2 ], [ 3, 2 ], [ 4, 2 ] ])
      PAUSE = glyph([ [ 1, 1 ], [ 2, 1 ], [ 3, 1 ], [ 1, 3 ], [ 2, 3 ], [ 3, 3 ] ])
      STOP = glyph([ [ 1, 1 ], [ 1, 2 ], [ 1, 3 ], [ 2, 1 ], [ 2, 2 ], [ 2, 3 ], [ 3, 1 ], [ 3, 2 ], [ 3, 3 ] ])
      RECORD = glyph([ [ 1, 2 ], [ 2, 1 ], [ 2, 2 ], [ 2, 3 ], [ 3, 2 ] ])
      ELLIPSIS = glyph([ [ 2, 0 ], [ 2, 2 ], [ 2, 4 ] ])

      # Each state: glyph (dots at full opacity; omit for the full grid),
      # base (resting opacity of on dots), dim (resting opacity of off
      # dots), blink (index, row, col -> [duration, delay, lo], seconds).
      # Colours live in the style dictionary, keyed on data-state.
      STATES = {
        "idle" => { base: 0.3 },
        "loading" => { blink: ->(i, _r, _c) { [ 0.9 + mix(i, 2, 700), -mix(i, 1, 1200), 0.15 ] } },
        "thinking" => { blink: ->(_i, r, c) { [ 1.2, -(r + c) * 0.09, 0.2 ] } },
        "streaming" => { blink: ->(_i, r, c) { [ 0.9, -((r * 0.12) + mix(c, 3, 900)), 0.15 ] } },
        "searching" => { blink: ->(_i, _r, c) { [ 1.1, -c * 0.12, 0.2 ] } },
        "syncing" => { blink: lambda { |_i, r, c|
          turn = (Math.atan2(r - CENTER, c - CENTER) + Math::PI) / (2 * Math::PI)
          [ 1.3, -turn * 1.3, 0.2 ]
        } },
        "connecting" => { blink: ->(_i, r, c) { [ 1.4, -[ (r - CENTER).abs, (c - CENTER).abs ].max * 0.18, 0.15 ] } },
        "waiting" => { glyph: ELLIPSIS, blink: ->(_i, _r, c) { [ 1.2, -c * 0.09, 0.2 ] } },
        "uploading" => { blink: ->(_i, r, _c) { [ 1, -(GRID - 1 - r) * 0.12, 0.2 ] } },
        "downloading" => { blink: ->(_i, r, _c) { [ 1, -r * 0.12, 0.2 ] } },
        "listening" => { blink: ->(_i, _r, c) { [ 0.7 + mix(c, 4, 500), -mix(c, 5, 900), 0.25 ] } },
        "speaking" => { blink: ->(_i, _r, c) { [ 0.4 + mix(c, 6, 350), -mix(c, 7, 700), 0.2 ] } },
        "recording" => { glyph: RECORD, dim: 0.12, blink: ->(_i, _r, _c) { [ 1.4, 0, 0.3 ] } },
        "success" => { glyph: CHECK },
        "error" => { glyph: CROSS, blink: ->(_i, _r, _c) { [ 1.1, 0, 0.4 ] } },
        "warning" => { glyph: BANG, blink: ->(_i, _r, _c) { [ 1.6, 0, 0.45 ] } },
        "info" => { glyph: INFO },
        "paused" => { glyph: PAUSE },
        "stopped" => { glyph: STOP },
        "offline" => { base: 0.15 }
      }.freeze

      AGENT_RULES = [
        "state: is one of the 20 names (idle loading thinking streaming searching syncing connecting waiting uploading downloading listening speaking recording success error warning info paused stopped offline); an unknown name raises.",
        "Size it with a class (size-8); the dots take the surrounding text colour unless the state sets one (recording and error are destructive, success, warning and info follow the theme)."
      ].freeze

      option :state, :string, default: "loading", doc: "One of the 20 states, as a symbol or string; dashes and underscores both work."
      option :label, :string, doc: "Screen-reader text; the state name when omitted."

      validate :known_state

      part "assistant-ui-dot-matrix", "The root span (role=status) holding the label and the 5x5 grid",
           states: { "data-state" => { condition: "always - the resolved state name", values: STATES.keys } }
      part "assistant-ui-dot-matrix-dot", "One of the 25 circles; its opacity and blink timing are set per dot"

      def self.state_names = STATES.keys

      private

      def state_name = state.to_s.tr("_", "-").downcase

      def known_state
        errors.add(:state, "#{state.inspect} is not one of #{STATES.keys.join(", ")}") unless STATES.key?(state_name)
      end

      def config = STATES.fetch(state_name)

      def label_text = label.presence || state_name

      # Cell attributes for dot i: position, opacity and animation timing
      # as custom properties on the circle's style.
      def dots
        Array.new(GRID * GRID) do |i|
          row, col = i.divmod(GRID)
          glyph = config[:glyph]
          on = glyph.nil? || glyph.include?(i)
          hi = on ? config.fetch(:base, 1) : config.fetch(:dim, 0.15)
          duration, delay, lo = (on && config[:blink]) ? config[:blink].call(i, row, col) : [ 1, 0, hi ]
          {
            cx: 2 + (col * 4), cy: 2 + (row * 4), r: 1.3,
            style: "opacity:#{num(hi)};animation-duration:#{num(duration)}s;animation-delay:#{num(delay)}s;" \
                   "--community-assistant-ui-dot-matrix-hi:#{num(hi)};--community-assistant-ui-dot-matrix-lo:#{num(lo)}"
          }
        end
      end

      # A short, JS-looking number: no float noise, no "-0.0", no ".0".
      def num(value) = ((value.to_f.round(4) + 0.0).to_s).delete_suffix(".0")
    end
  end
end
