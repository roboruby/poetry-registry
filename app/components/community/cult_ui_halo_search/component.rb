# frozen_string_literal: true

module Community
  module CultUiHaloSearch
    # A one-line search field in a pill: a round avatar whose shader swirls
    # beside the field, on a frame whose bottom rim glows with three
    # drifting gradient blobs. The placeholder fades in letter by letter.
    # While the field holds text a round Clear sits at its end; clearing it,
    # with that button or by emptying the field, blurs the old text away
    # letter by letter from its last letter while the rim turns warm and
    # quick, and the placeholder spells itself in again. Enter searches:
    # the field turns read-only with its text hidden, "Searching…" fades in
    # letter by letter over it, a spinner takes Clear's place and the
    # avatar swirls and breathes faster; it also quickens for a moment
    # after each keystroke. Focus in the field brightens the rim and
    # deepens its border.
    #
    # Enter dispatches community--cult-ui-halo-search:search first (cancel
    # it to keep the search back); with url: the field is a GET form and
    # Enter submits it. The loading state shows at once and lasts until the
    # form's answer, the server rendering the field again, Clear, or
    # loading_timeout:. loading: renders that state from the server.
    #
    # Adapted from cult-ui's halo-search (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The
    # original's inlined avatar is the cult-ui-ai-blob-warp item.
    #
    # @example A search that loads its results into a frame
    #   <%= cult_ui_halo_search(url: search_path, value: params[:q], frame: "results") %>
    # @example Frosted, with its own words
    #   <%= cult_ui_halo_search(translucent: true, label: "Search docs",
    #                           placeholder: "Search docs, APIs, or ask a question…") %>
    class Component < Poetry::Core::Component
      helper :cult_ui_halo_search

      # The avatar's palette, as the search's original passes it.
      AVATAR_COLORS = %w[#fda4af #0070f3 #fb923c #f472b6 #00d4ff].freeze
      # The avatar's shader speed at rest and while loading.
      REST_SPEED = 1.15
      LOADING_SPEED = 3.45
      # The placeholder's letters: one every 18 ms, each fading in over 160 ms.
      PLACEHOLDER_STAGGER = 0.018
      # The loading line's defaults, in seconds.
      LOADING_STAGGER = 0.038
      LOADING_CHAR_DURATION = 0.36

      AGENT_RULES = [
        "url: makes the field a GET form that Enter submits, the query named name: (\"q\"); frame: names the " \
        "Turbo Frame the results render in. Without url: the community--cult-ui-halo-search:search event " \
        "(detail.value) is the whole of a search.",
        "A search shows Searching… at once. It ends with the form's answer (turbo:submit-end), when the server " \
        "renders the field again, on Clear, after loading_timeout: seconds, or when a script writes " \
        "data-community--cult-ui-halo-search-loading-value=\"false\" on the root.",
        "Clear empties the field, ends loading and dispatches community--cult-ui-halo-search:clear; it shows only " \
        "while the field holds text and loading is off.",
        "A page button flips the frosted fill with command: \"--toggle-translucent\" and commandfor: the field's " \
        "id; one that carries aria-pressed is kept in step."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-halo-search" do
            register
            value :loading
            value :loading_timeout
            action :command, on: :command
            action :morphed, on: :"turbo:morph-element"
          end
        end
        on :surface do
          controller :"community--cult-ui-halo-search" do
            target :surface
            action :submit, on: :submit
            action :settled, on: :"turbo:submit-end"
          end
        end
        on :field do
          controller :"community--cult-ui-halo-search" do
            target :field
            action :changed, on: :input
            action :keydown, on: :keydown
          end
        end
        on :clear do
          controller :"community--cult-ui-halo-search" do
            target :clear
            action :clear, on: :click
          end
        end
        on :ghost do
          controller(:"community--cult-ui-halo-search") { target :ghost }
        end
        on :ghost_text do
          controller(:"community--cult-ui-halo-search") { target :ghost_text }
        end
      end

      option :url, :string, doc: "Where the GET form sends the query; without it there is no form and the search event is the search."
      option :frame, :string, doc: "The Turbo Frame the form's answer renders in (data-turbo-frame on the form)."
      option :name, :string, default: "q", doc: "The query's param key."
      option :value, :string, doc: "The query to open with."
      option :placeholder, :string, default: "Ask anything or search", doc: "The hint spelled in, letter by letter, while the field is empty."
      option :label, :string, doc: "The field's accessible name; \"Search\" when blank."
      option :loading, :boolean, default: false,
                                 doc: "A search is running: the field is read-only with its text hidden, the loading " \
                                      "line fades in over it, a spinner takes Clear's place and the avatar quickens."
      option :loading_text, :string, default: "Searching…", doc: "The line spelled in while loading."
      option :loading_stagger, :float, default: LOADING_STAGGER, doc: "Seconds between the loading line's letters."
      option :loading_char_duration, :float, default: LOADING_CHAR_DURATION, doc: "Seconds each letter of the loading line takes to fade in."
      option :loading_timeout, :float, default: 0.0,
                                       doc: "Seconds after which a search started here gives the field back; 0 waits for the answer."
      option :translucent, :boolean, default: false,
                                     doc: "A frosted fill the rim's blobs show through (always so while loading)."
      option :disabled, :boolean, default: false, doc: "Disables the field and Clear."

      validate :known_values

      part "cult-ui-halo-search", "The root, holding the state its layers read",
           states: {
             "data-loading" => { condition: "always - loading:, or a search on its way", values: %w[true false] },
             "data-empty" => { condition: "always - the field holds nothing", values: %w[true false] },
             "data-translucent" => { condition: "always - translucent:, then each --toggle-translucent", values: %w[true false] },
             "data-typing" => "for 420 ms after each keystroke (controller-set): the avatar quickens",
             "data-deleting" => "while cleared text blurs away (controller-set): the rim turns warm and quick"
           }
      part "cult-ui-halo-search-frame", "The 1px frame the rim shows through"
      part "cult-ui-halo-search-rim", "The rim layer, clipped to the pill"
      part "cult-ui-halo-search-glow", "The rim's bottom half: its opacity rises with focus, frost and a clear"
      part "cult-ui-halo-search-blob-primary", "The widest blob, travelling over 6 seconds (2.35 while clearing)"
      part "cult-ui-halo-search-blob-secondary", "The warm blob, travelling over 5 seconds (2 while clearing)"
      part "cult-ui-halo-search-blob-tertiary", "The cool blob, travelling over 4 seconds (1.65 while clearing)"
      part "cult-ui-halo-search-surface", "The pill: the form with url:, else a div; aria-busy while loading"
      part "cult-ui-halo-search-field-box", "The field and the lines spelled over it"
      part "cult-ui-halo-search-field", "The text input"
      part "cult-ui-halo-search-placeholder", "The placeholder's letters, shown while the field is empty"
      part "cult-ui-halo-search-loading-line", "The loading line's letters, shown while loading"
      part "cult-ui-halo-search-loading-label", "The loading line for screen readers, visually hidden"
      part "cult-ui-halo-search-letter", "One letter, fading in after the ones before it"
      part "cult-ui-halo-search-ghost", "The cleared text's overlay, filled by the controller while it blurs away"
      part "cult-ui-halo-search-ghost-clip", "The overlay's row, clipped to a pill"
      part "cult-ui-halo-search-ghost-text", "The cleared text: the controller writes one cult-ui-halo-search-ghost-letter span per letter"
      part "cult-ui-halo-search-trailing", "The round slot Clear and the spinner share, shown while there is text or loading"
      part "cult-ui-halo-search-clear-slot", "Clear's place, hidden while loading"
      part "cult-ui-halo-search-spinner", "The round slot's spinner, shown in Clear's place while loading"
      part "cult-ui-halo-search-spinner-icon", "The turning ring"

      # The root: the state the stylesheet reads, and the wiring.
      def root_attributes
        super("data-loading" => loading.to_s, "data-empty" => value.to_s.empty?.to_s, "data-translucent" => translucent.to_s)
      end

      private

      def field_id = @field_id ||= "#{poetry_instance_id("cult-ui-halo-search")}-field"

      def accessible_label = label.presence || t("community.cult_ui_halo_search.label", default: "Search")

      def clear_label = t("community.cult_ui_halo_search.clear", default: "Clear search")

      def surface_attributes
        attrs = {}
        attrs["aria-busy"] = "true" if loading
        attrs["data-turbo-frame"] = frame if url.present? && frame.present?
        element_attributes(:surface, attrs)
      end

      def field_attributes
        attrs = { "id" => field_id, "placeholder" => placeholder, "aria-label" => accessible_label, "autocomplete" => "off" }
        attrs["readonly"] = true if loading
        attrs["disabled"] = true if disabled
        element_attributes(:field, attrs)
      end

      # The avatar: the search's palette and its ring-and-shadow frame, at
      # the speed for the state the server renders.
      def avatar
        Community::CultUiAiBlobWarp::Component.new(
          colors: AVATAR_COLORS, speed: loading ? LOADING_SPEED : REST_SPEED, class: css(:avatar)
        )
      end

      # A line spelled in letter by letter: each letter waits for the ones
      # before it. Whitespace between the spans would print as spaces.
      def letters(part, text, stagger, duration: nil)
        attrs = { "aria-hidden" => "true" }
        attrs["style"] = "--cult-ui-halo-search-letter-duration: #{seconds(duration)}" if duration
        spans = text.to_s.each_char.with_index.map do |char, index|
          delay = index.zero? ? {} : { "style" => "animation-delay: #{seconds(index * stagger)}" }
          element_tag(:span, char, **element_attributes(:letter, delay))
        end
        element_tag(:span, safe_join(spans), **element_attributes(part, attrs))
      end

      def placeholder_letters = letters(:placeholder, placeholder, PLACEHOLDER_STAGGER)

      def loading_letters
        duration = loading_char_duration unless loading_char_duration == LOADING_CHAR_DURATION
        letters(:loading_line, loading_text, loading_stagger, duration: duration)
      end

      def seconds(value) = "#{value.to_f.round(4)}s"

      # The overlay the controller fills with the cleared text's letters.
      def ghost
        text = element_tag(:span, "", **element_attributes(:ghost_text))
        clip = element_tag(:span, text, **element_attributes(:ghost_clip))
        element_tag(:span, clip, **element_attributes(:ghost, { "aria-hidden" => "true" }))
      end

      # The original's spinner: a faint full ring under a short arc.
      def spinner_svg
        ring = { "cx" => "12", "cy" => "12", "r" => "9", "fill" => "none", "stroke" => "currentColor", "stroke-width" => "2.25" }
        element_tag(:svg, safe_join([
                      element_tag(:circle, "", **ring, "class" => css(:spinner_track)),
                      element_tag(:circle, "", **ring, "stroke-dasharray" => "14 42", "stroke-linecap" => "round")
                    ]), "class" => css(:spinner_svg), "viewBox" => "0 0 24 24", "aria-hidden" => "true", "focusable" => "false")
      end

      def clear_button
        render(Poetry::Ui::Button::Component.new(
                 variant: :ghost, size: :"icon-xs", label: clear_label, disabled: disabled,
                 class: css(:clear), **stimulus_attributes_for(:clear)
               )) { render Poetry::Ui::Icon::Component.new(name: :x, class: css(:icon)) }
      end

      def known_values
        errors.add(:loading_stagger, "cannot be below 0") if loading_stagger.to_f.negative?
        errors.add(:loading_char_duration, "cannot be below 0") if loading_char_duration.to_f.negative?
        errors.add(:loading_timeout, "cannot be below 0") if loading_timeout.to_f.negative?
      end
    end
  end
end
