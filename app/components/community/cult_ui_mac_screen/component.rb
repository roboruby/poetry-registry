# frozen_string_literal: true

module Community
  module CultUiMacScreen
    # A classic Macintosh picture with an image or GIF laid over its screen
    # at fixed percentages of the picture, so the screen follows the
    # picture's size. Both pictures are the host's own assets: nothing is
    # bundled. A GIF keeps playing under reduced motion.
    #
    # Adapted from cult-ui's mac-screen (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example A GIF on the Mac's screen
    #   <%= cult_ui_mac_screen(frame_src: image_path("mac.png"), src: image_path("screen.gif")) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_mac_screen

      AGENT_RULES = [
        "frame_src: is the picture of the Mac, with its screen at 35.6% from the left and 22.27% from the top; supply your own asset.",
        "src: is the image or GIF shown on the screen; a GIF keeps playing under reduced motion."
      ].freeze

      option :src, :string, required: true, doc: "The image or GIF shown on the Mac's screen."
      option :alt, :string, default: "Screen content", doc: "The screen image's description."
      option :frame_src, :string, required: true, doc: "The picture of the Macintosh."
      option :frame_alt, :string, default: "Classic Macintosh Computer", doc: "The Mac picture's description."

      part "cult-ui-mac-screen", "The root around the Mac picture"
      part "cult-ui-mac-screen-frame", "The Mac picture"
      part "cult-ui-mac-screen-display", "The clipped box over the Mac's screen"
      part "cult-ui-mac-screen-image", "The image on the screen"
    end
  end
end
