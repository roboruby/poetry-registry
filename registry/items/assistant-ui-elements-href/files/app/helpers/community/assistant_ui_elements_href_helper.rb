# frozen_string_literal: true

module Community
  # Link safety for the assistant-ui elements: reduces a URL a model or a
  # tool supplies to a target a browser can follow without running script.
  # Every href a community element builds from such a URL passes through
  # safe_href first; host_of names the site a link points at.
  #
  #   Community::AssistantUiElementsHrefHelper.safe_href("javascript:alert(1)") # => nil
  #   Community::AssistantUiElementsHrefHelper.host_of("https://www.ruby-lang.org/en/") # => "ruby-lang.org"
  #
  # Singleton methods only, so Rails's `helper :all` adds nothing bare to
  # views. The original parses with the WHATWG URL parser; this module
  # follows that parser's scheme and http(s) host rules (leading and
  # trailing C0 controls stripped, tabs and newlines removed anywhere,
  # schemes case-insensitive, an http(s) URL needs a valid host) rather
  # than Ruby's URI, which rejects URLs a browser accepts.
  #
  # Adapted from @assistant-ui/elements-href (MIT, Copyright (c) 2026
  # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
  module AssistantUiElementsHrefHelper
    RELATIVE = %r{\A(?:[/?#]|\.{1,2}/)}
    ALLOWED_SCHEMES = %w[http https mailto].freeze
    SPECIAL_SCHEMES = %w[http https ws wss ftp file].freeze
    # String.prototype.trim's set: ASCII whitespace, the Unicode spaces,
    # line and paragraph separators and the byte order mark.
    JS_SPACE = "\\s\u00A0\u1680\u2000-\u200A\u2028\u2029\u202F\u205F\u3000\uFEFF"
    JS_TRIM = /\A[#{JS_SPACE}]+|[#{JS_SPACE}]+\z/
    SCHEME = /\A([a-zA-Z][a-zA-Z0-9+\-.]*):/
    FORBIDDEN_HOST = %r{[\x00-\x20#%/:<>?@\[\\\]^|\x7F]}
    # `url` (trimmed) when a browser following it runs no script: an http,
    # https or mailto URL, or one relative to the page. Anything else,
    # including a string that is not a URL at all, is nil.
    def self.safe_href(url)
      return nil unless url.is_a?(String)
      trimmed = url.scrub("").gsub(JS_TRIM, "")
      return nil if trimmed.empty?
      parsed = parse(trimmed)
      return (ALLOWED_SCHEMES.include?(parsed[:scheme]) ? trimmed : nil) if parsed
      trimmed.match?(RELATIVE) ? trimmed : nil
    end
    # The host `url` points at, without a leading "www.", or nil.
    def self.host_of(url)
      href = safe_href(url)
      hostname = href.nil? ? "" : parse(href)&.fetch(:hostname).to_s
      hostname = hostname.sub(/\Awww\./, "")
      hostname.empty? ? nil : hostname
    end
    # What `new URL(input)` with no base yields, reduced to the scheme and
    # hostname, or nil where it throws. Without a base only an absolute URL
    # parses, so a string with no scheme is nil.
    def self.parse(input)
      cleaned = input.sub(/\A[\x00-\x20]+/, "").sub(/[\x00-\x20]+\z/, "").delete("\t\n\r")
      match = cleaned.match(SCHEME) or return nil
      scheme = match[1].downcase
      rest = match.post_match
      return { scheme: scheme, hostname: "" } unless SPECIAL_SCHEMES.include?(scheme)
      return nil if scheme == "file" # never allowed; its host rules do not matter here
      hostname = special_hostname(rest) or return nil
      { scheme: scheme, hostname: hostname }
    end
    private_class_method :parse
    # The hostname of an http(s)-like URL after its "scheme:", or nil when
    # the WHATWG parser would fail: slashes and backslashes before the
    # authority are skipped, userinfo dropped, the port must be digits up to
    # 65535 and the host must be non-empty with no forbidden code point.
    def self.special_hostname(rest)
      authority = rest.sub(%r{\A[/\\]+}, "")[%r{\A[^/\\?#]*}]
      if (at = authority.rindex("@"))
        authority = authority[(at + 1)..]
        return nil if authority.empty?
      end
      if authority.start_with?("[")
        close = authority.index("]") or return nil
        host = authority[0..close]
        port = authority[(close + 1)..]
        return nil unless port.empty? || port.start_with?(":")
        port = port.delete_prefix(":")
        return nil unless host[1...-1].match?(/\A[0-9a-fA-F:.]+\z/) && host.include?(":")
        host = host.downcase
      else
        host, port = authority.split(":", 2)
        host = host.to_s.gsub(/%([0-9a-fA-F]{2})/) { Regexp.last_match(1).hex.chr }
        return nil if host.empty? || host.match?(FORBIDDEN_HOST)
        host = host.downcase
        host = ipv4(host) or return nil if ends_in_number?(host)
      end
      return nil unless port.nil? || port.empty? || (port.match?(/\A\d+\z/) && port.to_i <= 65_535)
      host
    end
    private_class_method :special_hostname
    # The WHATWG ends-in-a-number check: a host whose last label is numeric
    # is an IPv4 address, and must parse as one.
    def self.ends_in_number?(host)
      last = host.split(".", -1).then { |labels| labels.last.to_s.empty? && labels.size > 1 ? labels[-2] : labels.last }.to_s
      last.match?(/\A(\d+|0x[0-9a-f]*)\z/)
    end
    private_class_method :ends_in_number?
    # A numeric host in dotted form ("0x7f.1" is "127.0.0.1"), or nil.
    def self.ipv4(host)
      parts = host.split(".", -1)
      parts.pop if parts.size > 1 && parts.last.empty?
      return nil if parts.empty? || parts.size > 4
      numbers = parts.map do |part|
        case part
        when /\A0x([0-9a-f]*)\z/ then Regexp.last_match(1).to_i(16)
        when /\A0([0-7]*)\z/ then Regexp.last_match(1).to_i(8)
        when /\A[1-9]\d*\z/ then part.to_i(10)
        else return nil
        end
      end
      return nil if numbers[0...-1].any? { _1 > 255 } || numbers.last >= 256**(5 - numbers.size)
      value = numbers[0...-1].each_with_index.sum { |n, i| n * 256**(3 - i) } + numbers.last
      [ 24, 16, 8, 0 ].map { (value >> _1) & 255 }.join(".")
    end
    private_class_method :ipv4
  end
end
