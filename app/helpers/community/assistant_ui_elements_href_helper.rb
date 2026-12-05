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
  # can_preload? and safe_background_image are for what an element fetches
  # as soon as it renders (an image, a poster, a media file's metadata, a
  # CSS background). Fetching a URL a model or a tool supplied tells that
  # host the chat was viewed, so the elements fetch a URL on the page's own
  # host right away and one on another host only when its origin is in the
  # caller's list.
  #
  #   Community::AssistantUiElementsHrefHelper.can_preload?("/uploads/a.png")                                  # => true
  #   Community::AssistantUiElementsHrefHelper.can_preload?("https://cdn.example.com/a.png")                   # => false
  #   Community::AssistantUiElementsHrefHelper.can_preload?("https://cdn.example.com/a.png", ["https://cdn.example.com"]) # => true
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
    # What an element may always fetch: nothing leaves the page for these.
    LOCAL_SCHEME = %r{\A(?:data:image/|data:audio/|data:video/|blob:)}i
    DEFAULT_PORTS = { "http" => 80, "https" => 443 }.freeze
    CSS_URL = /url\([#{JS_SPACE}]*(?:"([^"]*)"|'([^']*)'|([^"'()#{JS_SPACE}]*))[#{JS_SPACE}]*\)/i
    # CSS that can load or substitute an image without a plain url(...).
    INDIRECT_CSS = /\\|image-set\(|(?<![A-Za-z0-9_])(?:var|env|attr|src)\(/i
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
    # Whether an element may fetch `url` before the reader asks for it: a
    # URL relative to the page, a data: image, audio or video, a blob: URL,
    # or an http(s) URL whose origin is in `origins` (a list of origins such
    # as "https://cdn.example.com"; ["*"] lists every http and https one).
    # The page's own origin written out in full counts as any other: list it.
    def self.can_preload?(url, origins = nil)
      return false unless url.is_a?(String)
      trimmed = url.scrub("").gsub(JS_TRIM, "")
      return false if trimmed.empty?
      return true if trimmed.match?(LOCAL_SCHEME)
      return listed?(origin_of(trimmed), origins) if trimmed.match?(SCHEME)
      # Resolved the way a browser does, so //host, /\host and a URL with
      # tabs or newlines inside count as the other host they reach.
      # https:host stays on an https page but reaches host from an http
      # one, so the URL must stay local or be listed under both.
      DEFAULT_PORTS.keys.all? do |base|
        origin = resolved_origin(trimmed, base)
        origin == :local || listed?(origin, origins)
      end
    end
    # `value` when every url(...) in this CSS background-image value passes
    # can_preload?, else nil. Escapes, image-set(), var(), env(), attr() and
    # src() are refused, since they can name a URL without a plain url(...).
    def self.safe_background_image(value, origins = nil)
      return nil unless value.is_a?(String)
      return nil if value.scrub("").gsub(JS_TRIM, "").empty? || value.match?(INDIRECT_CSS)
      allowed = true
      rest = value.gsub(CSS_URL) do
        found = Regexp.last_match
        allowed = false unless can_preload?(found[1] || found[2] || found[3] || "", origins)
        ""
      end
      # CSS closes an unterminated url( or string at the end of the value,
      # so any url( or quote left unmatched could still name a URL.
      return nil if !allowed || rest.match?(/url\(|["']/i)
      value
    end
    # The origin of an absolute http(s) URL, as "https://host" with the port
    # when it is not the scheme's own, or nil for any other URL. Hosts are
    # compared as written (lowercased): a host written in two forms, such as
    # an international name and its punycode, does not match itself.
    def self.origin_of(input)
      match = clean(input).match(SCHEME) or return nil
      origin(match[1].downcase, match.post_match)
    end
    private_class_method :origin_of
    def self.origin(scheme, rest)
      return nil unless DEFAULT_PORTS.key?(scheme)
      host, port = special_authority(rest)
      return nil if host.nil?
      port.nil? || port == DEFAULT_PORTS[scheme] ? "#{scheme}://#{host}" : "#{scheme}://#{host}:#{port}"
    end
    private_class_method :origin
    # Where a URL lands when a page served over `base` (http or https)
    # resolves it: :local when it stays on the page's host, the origin it
    # reaches otherwise, nil where the browser's parser fails or the URL is
    # not an http(s) one.
    def self.resolved_origin(input, base)
      cleaned = clean(input)
      if (match = cleaned.match(SCHEME))
        scheme = match[1].downcase
        rest = match.post_match
        return :local if scheme == base && !rest.match?(%r{\A[/\\]{2}})
        return origin(scheme, rest)
      end
      cleaned.match?(%r{\A[/\\]{2}}) ? origin(base, cleaned) : :local
    end
    private_class_method :resolved_origin
    def self.listed?(origin, origins)
      return false if origin.nil?
      Array(origins).any? { |entry| entry == "*" || (entry.is_a?(String) && origin_of(entry) == origin) }
    end
    private_class_method :listed?
    # The parser's first step: leading and trailing C0 controls and spaces
    # go, and tabs and newlines anywhere.
    def self.clean(input) = input.sub(/\A[\x00-\x20]+/, "").sub(/[\x00-\x20]+\z/, "").delete("\t\n\r")
    private_class_method :clean
    # What `new URL(input)` with no base yields, reduced to the scheme and
    # hostname, or nil where it throws. Without a base only an absolute URL
    # parses, so a string with no scheme is nil.
    def self.parse(input)
      match = clean(input).match(SCHEME) or return nil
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
    def self.special_hostname(rest) = special_authority(rest)&.first
    private_class_method :special_hostname
    # The same reading with the port beside the host (nil when none is
    # written), for an origin.
    def self.special_authority(rest)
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
      [ host, port.to_s.empty? ? nil : port.to_i ]
    end
    private_class_method :special_authority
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
