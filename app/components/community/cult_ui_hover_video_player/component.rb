# frozen_string_literal: true

module Community
  module CultUiHoverVideoPlayer
    # A video that plays while the pointer rests on it. At rest it shows
    # its thumbnail (or the video's first frame) and the paused overlay;
    # hovering plays it after playback_start_delay:, and the thumbnail
    # crossfades out once it really plays; leaving pauses it, back to the
    # start with restart_on_paused:. A touch toggles the controls and
    # playback instead. With enable_controls: a bar rises over the bottom
    # on hover and on keyboard focus: play, mute, volume, picture in
    # picture and a progress slider. The video takes its source only once
    # the player comes near the window, and pauses when it leaves it. A
    # Vimeo address plays in Vimeo's player, driven by its postMessage
    # commands.
    #
    # Adapted from cult-ui's hover-video-player (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. Its
    # onHoverStart and onHoverEnd callbacks are dispatched events here.
    #
    # @example A preview that plays muted on hover, with its controls
    #   <%= cult_ui_hover_video_player(video_src: clip.url, thumbnail_src: clip.poster_url,
    #                                  muted: true, enable_controls: true) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_hover_video_player

      PRELOADS = %w[auto metadata none].freeze
      # The Vimeo player's own options, as the original sets them.
      VIMEO_OPTIONS = { autopause: 0, controls: 0, autoplay: 0 }.freeze

      AGENT_RULES = [
        "video_src: is the video file, or a Vimeo address (vimeo.com/<id> or player.vimeo.com/video/<id>), " \
        "which plays in Vimeo's player.",
        "Size it with class: (aspect-video w-full by default). Browsers refuse to play sound before the " \
        "visitor has clicked on the page: pass muted: true for a preview that always plays on hover.",
        "hover_overlay, paused_overlay and loading_overlay are slots shown over the video in those states."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-hover-video-player" do
            register
            value :src, from: :file_src, unless: :vimeo?
            value :delay, from: :playback_start_delay
            value :restart, from: :restart_on_paused
            value :range_start, from: :playback_range_start, if: -> { playback_range_start }
            value :muted
            value :play_label, from: :play_label
            value :pause_label, from: :pause_label
            value :mute_label, from: :mute_label
            value :unmute_label, from: :unmute_label
            value :enter_pip_label, from: :enter_pip_label
            value :exit_pip_label, from: :exit_pip_label
            action :enter, on: :pointerenter
            action :leave, on: :pointerleave
            action :touch, on: :pointerdown
            action :slid, on: "poetry:slider:change"
          end
        end
        on :video do
          controller :"community--cult-ui-hover-video-player" do
            target :video
            action :fetching, on: :loadstart
            action :fetched, on: %i[loadeddata suspend]
            action :can_play, on: :canplay
            action :playing, on: :playing
            action :paused, on: :pause
            action :failed, on: :error
            action :progressed, on: :timeupdate
            action :volume_changed, on: :volumechange
            action :pip_changed, on: %i[enterpictureinpicture leavepictureinpicture]
          end
        end
        on :frame do
          controller :"community--cult-ui-hover-video-player" do
            target :frame
            action :framed, on: :load
          end
        end
        on :toggle do
          controller :"community--cult-ui-hover-video-player" do
            target :toggle
            action :toggle_play, on: :click
          end
        end
        on :mute do
          controller :"community--cult-ui-hover-video-player" do
            target :mute
            action :toggle_mute, on: :click
          end
        end
        on :pip do
          controller :"community--cult-ui-hover-video-player" do
            target :pip
            action :toggle_pip, on: :click
          end
        end
        on :volume do
          controller(:"community--cult-ui-hover-video-player") { target :volume }
        end
        on :progress do
          controller(:"community--cult-ui-hover-video-player") { target :progress }
        end
      end

      option :video_src, :string, required: true, doc: "The video file, or a Vimeo address."
      option :thumbnail_src, :string, doc: "The image shown until the video plays."
      option :playback_start_delay, :integer, default: 0, doc: "How long the pointer rests before the video plays, in ms."
      option :restart_on_paused, :boolean, default: false, doc: "Leaving returns the video to its start."
      option :playback_range_start, :float, doc: "The second restart_on_paused: returns to; the start when blank."
      option :muted, :boolean, default: false, doc: "Starts muted."
      option :loop, :boolean, default: true, doc: "Plays again from the start at the end."
      option :preload, :string, default: "metadata", doc: "How much of the video loads ahead: auto, metadata or none."
      option :enable_controls, :boolean, default: false,
                               doc: "Shows the controls bar on hover and focus: play, mute, volume, picture in picture, progress."
      option :crop_top, :float, default: 0.0, doc: "Hides this percentage of the video's height at the top."
      option :crop_bottom, :float, default: 0.0, doc: "Hides this percentage of the video's height at the bottom."
      option :vimeo, :boolean, doc: "Plays video_src: in Vimeo's player; read from the address when blank."

      renders_one :hover_overlay, doc: "Shown over the video while the pointer rests on it."
      renders_one :paused_overlay, doc: "Shown over the video while it is paused and not hovered."
      renders_one :loading_overlay, doc: "Shown over the video while it loads."

      validates :preload, inclusion: { in: PRELOADS }

      part "cult-ui-hover-video-player", "The player; data-hovering, data-touched, data-playing, data-loading, data-muted " \
                                         "and data-pip while those hold"
      part "cult-ui-hover-video-player-video", "The video element"
      part "cult-ui-hover-video-player-frame", "Vimeo's player, for a Vimeo address"
      part "cult-ui-hover-video-player-thumbnail", "The thumbnail, faded out while the video plays"
      part "cult-ui-hover-video-player-hover-overlay", "The hover_overlay slot, shown on hover"
      part "cult-ui-hover-video-player-paused-overlay", "The paused_overlay slot, shown at rest"
      part "cult-ui-hover-video-player-loading-overlay", "The loading_overlay slot, shown while loading"
      part "cult-ui-hover-video-player-controls", "The controls bar, shown on hover, on focus and after a touch"
      part "cult-ui-hover-video-player-volume", "The mute button and the volume slider"
      part "cult-ui-hover-video-player-progress", "The progress slider"

      # The root, with the crop's selector when the video is cropped.
      def root_attributes
        cropped? ? super("data-cult-ui-hover-video-player-crop" => crop_id) : super
      end

      # Vimeo's player for the address: the video's id (and the private
      # link's hash), the original's options, muted: and loop:.
      #
      # @return [String]
      def vimeo_embed_url
        address = video_src.to_s
        id = address[%r{vimeo\.com/(?:video/)?(\d+)}, 1] || address.split("?").first.to_s.split("/").last.to_s
        query = VIMEO_OPTIONS.merge(muted: muted ? 1 : 0, loop: loop ? 1 : 0)
        hash = address[/[?&]h=(\w+)/, 1] || address[%r{vimeo\.com/\d+/(\w+)}, 1]
        query = { h: hash }.merge(query) if hash
        "https://player.vimeo.com/video/#{ERB::Util.url_encode(id)}?#{query.to_query}"
      end

      # Whether the address plays in Vimeo's player.
      def vimeo?
        vimeo.nil? ? video_src.to_s.include?("vimeo.com/") : vimeo
      end

      private

      def file_src = video_src

      def cropped? = crop_top.to_f.nonzero? || crop_bottom.to_f.nonzero?

      def crop_id = @crop_id ||= poetry_instance_id("cult-ui-hover-video-player")

      # The crop's padding and offsets for this player, in a <style> block
      # carrying the page's Content Security Policy nonce.
      def crop_style
        selector = %([data-cult-ui-hover-video-player-crop="#{crop_id}"])
        top = format("%g%%", crop_top.to_f)
        bottom = format("%g%%", crop_bottom.to_f)
        rule = "#{selector}{padding-top:#{top};padding-bottom:#{bottom};" \
               "--cult-ui-hover-video-player-crop-top:#{top};--cult-ui-hover-video-player-crop-bottom:#{bottom}}"
        element_tag(:style, rule.html_safe, nonce: style_nonce) # rubocop:disable Rails/OutputSafety -- built from the instance id and two numbers
      end

      def style_nonce
        return unless helpers.respond_to?(:content_security_policy_nonce) && helpers.try(:request)

        helpers.content_security_policy_nonce
      end

      def phrase(key, default) = t("community.cult_ui_hover_video_player.#{key}", default: default)
      def play_label = phrase(:play, "Play video")
      def pause_label = phrase(:pause, "Pause video")
      def mute_label = phrase(:mute, "Mute")
      def unmute_label = phrase(:unmute, "Unmute")
      def enter_pip_label = phrase(:enter_pip, "Enter picture in picture")
      def exit_pip_label = phrase(:exit_pip, "Exit picture in picture")

      def control_button(part, name, icons)
        render(Poetry::Ui::Button::Component.new(variant: :ghost, size: :icon, label: name, **stimulus_attributes_for(part))) do
          safe_join(icons.map { |icon, style| render(Poetry::Ui::Icon::Component.new(name: icon, class: css(style))) })
        end
      end

      def slider(name, value, step:, label:, style:)
        render Poetry::Ui::Slider::Component.new(name: "cult_ui_hover_video_player_#{name}", value: value, min: 0, max: 100, step: step,
                                                 label: label, thumb_alignment: :edge, class: css(style))
      end
    end
  end
end
