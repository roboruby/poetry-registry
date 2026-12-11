# frozen_string_literal: true

module Community
  module SvglTechnicalCommunicationSuite
    # Layout only: the root sits inline beside text and never grows wider
    # than its container. The drawings' colours are the logo's own.
    class Style < Poetry::Core::Style
      base "inline-flex max-w-full shrink-0 items-center"
    end
  end
end
