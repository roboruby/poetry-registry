# frozen_string_literal: true

# Writes svgl logo ports: one ViewComponent per logo, every drawing of the
# original carried as inline SVG, the light and dark drawings following
# the page's dark class (the shape is in the skill's libraries.md, "Logos
# (@svgl)"). It reads each item's registry JSON from SOURCES (<item>.json
# as https://svgl.app/r/<item>.json serves it), the roles of its files from
# svgl's API listing (https://api.svgl.app) and the license from svgl's
# LICENSE, fetching each once into tmp/port_tools/svgl/ when it is not
# there; SVGL_SOURCES, SVGL_API and SVGL_LICENSE name other copies. An item
# it cannot carry exactly is refused with the reason, and written by hand
# instead. --colour LIST pairs each drawing LIST names ("item tag" lines,
# tag being logo, logo-dark, wordmark-light, ...) element by element with
# the static SVG svgl.app serves (by place in the tree, checked by
# geometry; fetch_static.rb keeps them in tmp/port_tools/svgl/static/, or
# SVGL_STATIC) and writes its stylesheet's declarations as attributes,
# under the browser's precedence, because svgl's registry components lost
# each static SVG's <style> block and a shape coloured by a class drew
# black. With no ITEM, --report covers every item in SOURCES.
#   ruby script/port_tools/svgl/generate.rb CHECKOUT ITEM...           write registry/items/svgl-<item>/ for each
#   ruby script/port_tools/svgl/generate.rb CHECKOUT --force ITEM...   replace a folder that is there
#   ruby script/port_tools/svgl/generate.rb --report [ITEM...]         list what it cannot write, writing nothing
#   ruby script/port_tools/svgl/generate.rb CHECKOUT --force --colour LIST ITEM...

require "json"
require "digest"
require "fileutils"
require "cgi"
require "net/http"
require "uri"

module SvglGenerate
  ROOT = File.expand_path("../../..", __dir__)
  # What it reads, fetched once into the repository's tmp/ when not there.
  CACHE = File.join(ROOT, "tmp/port_tools/svgl")
  SOURCES = ENV.fetch("SVGL_SOURCES", File.join(CACHE, "sources"))
  API = ENV.fetch("SVGL_API", File.join(CACHE, "svgl-api.json"))
  LICENSE = ENV.fetch("SVGL_LICENSE", File.join(CACHE, "LICENSE"))
  # svgl.app's static SVG files, one folder per item (fetch_static.rb).
  STATIC = ENV.fetch("SVGL_STATIC", File.join(CACHE, "static"))
  NAMING = ENV.fetch("SVGL_NAMING", File.join(ROOT, "script/naming.rb"))
  SOURCE_URL = "https://svgl.app/r/%s.json"
  API_URL = "https://api.svgl.app"
  LICENSE_URL = "https://raw.githubusercontent.com/pheralb/svgl/main/LICENSE"
  REGISTRY = "@svgl"
  REPOSITORY = "pheralb/svgl"
  SIZE = 40
  SMALL = 24

  class Unsupported < StandardError; end

  # The file at path, fetched from url first when it is not there.
  def self.fetched(path, url, hops = 4)
    return path if File.file?(path)

    uri = URI(url)
    response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https", open_timeout: 15, read_timeout: 40) do |http|
      http.get(uri.request_uri, "User-Agent" => "poetry-ports (Ruby)")
    end
    return fetched(path, URI.join(url, response["location"]).to_s, hops - 1) if response.is_a?(Net::HTTPRedirection) && hops.positive?
    raise Unsupported, "#{url} answered #{response.code}" unless response.is_a?(Net::HTTPSuccess)

    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, response.body)
    path
  end

  # A drawing whose static SVG cannot give it its colour: the two trees
  # differ (another version of the drawing, a shape added or gone).
  class Mismatch < Unsupported; end

  # A static SVG whose stylesheet changes with the reader's colour scheme.
  class MediaQuery < Unsupported; end

  # ---------------------------------------------------------------- roles

  # Which form (logo, wordmark) and scheme (light, dark, any) each file
  # draws, from svgl's API: its route and wordmark name the files.
  module Roles
    module_function

    def key(text) = text.downcase.gsub(/[^a-z0-9]/, "")

    def file_key(path) = key(File.basename(path, ".tsx").sub(/\AIcon(?=\d)/, ""))

    def index
      @index ||= JSON.parse(File.read(SvglGenerate.fetched(API, API_URL))).each_with_object({}) do |entry, roles|
        { "logo" => entry["route"], "wordmark" => entry["wordmark"] }.each do |form, value|
          next unless value

          pairs = value.is_a?(Hash) ? value.to_a : [ [ "any", value ] ]
          pairs.each do |scheme, url|
            (roles[key(File.basename(url, ".svg"))] ||= []) << { "entry" => entry, "form" => form, "scheme" => scheme,
                                                                 "url" => url }
          end
        end
      end
    end

    def slug(text) = text.downcase.gsub(/[^a-z0-9]+/, "-").gsub(/\A-|-\z/, "")

    # The item's API entry, per form its drawings by scheme
    # ({ "logo" => { "light" => file, "dark" => file } | { "any" => file } }),
    # and each file's static SVG on svgl.app (a hash by the file itself).
    def for(item, files)
      found = files.to_h { |file| [ file, index[file_key(file["path"])] ] }
      missing = found.select { |_, roles| roles.nil? }.keys
      raise Unsupported, "no API role for #{missing.map { File.basename(_1["path"]) }.join(", ")}" if missing.any?

      entries = found.values.flatten.map { _1["entry"] }.uniq
      entry = entries.find { slug(_1["title"]) == item } || entries.first
      forms = {}
      urls = {}.compare_by_identity
      found.each do |file, roles|
        roles.select { _1["entry"] == entry }.each do |role|
          (forms[role["form"]] ||= {})[role["scheme"]] = file
          urls[file] ||= role["url"]
        end
      end
      forms.each do |form, drawings|
        if drawings.key?("light") && drawings.key?("dark") && drawings["light"].equal?(drawings["dark"])
          forms[form] = { "any" => drawings["light"] }
        elsif drawings.size == 1 && !drawings.key?("any")
          forms[form] = { "any" => drawings.values.first }
        elsif drawings.key?("any") && drawings.size > 1
          raise Unsupported, "#{form} has a drawing for any scheme and one for #{(drawings.keys - [ "any" ]).join(", ")}"
        end
      end
      unused = files.reject { |file| forms.values.any? { _1.values.any? { |f| f.equal?(file) } } }
      raise Unsupported, "files with no role: #{unused.map { File.basename(_1["path"]) }.join(", ")}" if unused.any?

      [ entry, forms.sort_by { |form, _| form == "logo" ? 0 : 1 }.to_h, urls ]
    end
  end

  # ------------------------------------------------------------------ JSX

  Element = Struct.new(:name, :attrs, :children)
  Text = Struct.new(:value)

  # Parses the JSX of one svgl component: the <svg> it returns.
  class Jsx
    def self.parse(source)
      start = source.index("<svg")
      finish = source.rindex("</svg>")
      raise Unsupported, "no <svg> element" unless start && finish

      new(source[start...(finish + 6)]).root
    end

    def initialize(text)
      @s = text
      @i = 0
    end

    def root
      element = parse_element
      skip_space
      raise Unsupported, "text after the svg" unless @i == @s.size

      element
    end

    private

    def peek(text) = @s[@i, text.size] == text

    def skip_space
      @i += 1 while @i < @s.size && @s[@i].match?(/\s/)
    end

    def expect(text)
      raise Unsupported, "expected #{text.inspect} at #{@s[@i, 30].inspect}" unless peek(text)

      @i += text.size
    end

    def name
      match = @s[@i..].match(/\A[A-Za-z_][\w:.-]*/) or raise Unsupported, "a name expected at #{@s[@i, 30].inspect}"
      @i += match[0].size
      match[0]
    end

    def parse_element
      expect("<")
      tag = name
      attrs = []
      loop do
        skip_space
        if peek("/>")
          @i += 2
          return Element.new(tag, attrs, [])
        elsif peek(">")
          @i += 1
          break
        elsif peek("{")
          body = braced
          raise Unsupported, "a spread other than {...props}" unless body.strip == "...props"
        else
          attr = name
          skip_space
          if peek("=")
            @i += 1
            skip_space
            attrs << [ attr, attr_value ]
          else
            attrs << [ attr, true ]
          end
        end
      end
      children = []
      until peek("</")
        raise Unsupported, "unclosed <#{tag}>" if @i >= @s.size

        if peek("<")
          children << parse_element
        elsif peek("{")
          raise Unsupported, "an expression in <#{tag}>'s children: #{braced[0, 30]}"
        else
          stop = @s.index(/[<{]/, @i) || @s.size
          children << Text.new(@s[@i...stop])
          @i = stop
        end
      end
      expect("</")
      closing = name
      raise Unsupported, "<#{tag}> closed by </#{closing}>" unless closing == tag

      skip_space
      expect(">")
      Element.new(tag, attrs, children)
    end

    def attr_value
      if peek('"') || peek("'")
        quote = @s[@i]
        stop = @s.index(quote, @i + 1) or raise Unsupported, "an unclosed string"
        value = @s[(@i + 1)...stop]
        @i = stop + 1
        CGI.unescapeHTML(value)
      elsif peek("{")
        expression(braced)
      else
        raise Unsupported, "an attribute value expected at #{@s[@i, 30].inspect}"
      end
    end

    # The text between balanced braces, the braces consumed.
    def braced
      depth = 0
      start = @i
      while @i < @s.size
        char = @s[@i]
        if char == '"' || char == "'"
          @i = @s.index(char, @i + 1) or raise Unsupported, "an unclosed string"
        elsif char == "{"
          depth += 1
        elsif char == "}"
          depth -= 1
          if depth.zero?
            @i += 1
            return @s[(start + 1)...(@i - 1)]
          end
        end
        @i += 1
      end
      raise Unsupported, "unbalanced braces"
    end

    # {number}, {"string"} or {{ style object }}.
    def expression(body)
      body = body.strip
      return body if body.match?(/\A-?\d*\.?\d+\z/)
      return body[1...-1] if body.match?(/\A"[^"]*"\z|\A'[^']*'\z/)
      return { style: style_object(body[1...-1]) } if body.start_with?("{") && body.end_with?("}")

      raise Unsupported, "an attribute expression #{body[0, 40].inspect}"
    end

    def style_object(body)
      entries = []
      rest = body.strip
      until rest.empty?
        string = /"(?:[^"\\]|\\.)*"|'(?:[^'\\]|\\.)*'/
        match = rest.match(/\A(?:([A-Za-z]\w*)|"([^"]+)"|'([^']+)')\s*:\s*(#{string}|-?\d*\.?\d+)\s*(?:,\s*|\z)/m) or
          raise Unsupported, "a style entry #{rest[0, 40].inspect}"
        key = match[1] || match[2] || match[3]
        value = match[4].match?(/\A["']/) ? match[4][1...-1].gsub(/\\(.)/) { Regexp.last_match(1) } : match[4]
        entries << [ key, value ]
        rest = match.post_match.strip
      end
      # A key given twice: the last one wins, as in the object.
      entries.reverse.uniq(&:first).reverse
    end
  end

  # -------------------------------------------------------- static colour

  # svgl's registry components lost each static SVG's <style> block, so a
  # shape coloured by a class draws black. StaticStyle reads the static SVG
  # svgl.app serves, pairs its elements with the component's by their place
  # in the tree (each pair's geometry checked), and answers, for each element
  # of the component, the declarations the stylesheet gives the element it
  # pairs with, in the cascade's order. Drawing#convert_attrs writes them as
  # attributes: a stylesheet rule beats the element's own presentation
  # attribute and loses to its style object, as in the browser.
  module StaticStyle
    SVG_NS = "http://www.w3.org/2000/svg"
    # What a static holds that the component has no counterpart for.
    SKIPPED = %w[style metadata title desc script].freeze
    # The attributes that place a shape: a pair must agree on every one.
    GEOMETRY = %w[d x y width height cx cy r rx ry points x1 y1 x2 y2 fx fy dx dy transform offset viewBox
                  gradientTransform patternTransform].freeze
    # Geometry whose absence means zero.
    ZERO = %w[x y cx cy x1 y1 dx dy].freeze
    NUMBER = /[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?/
    TOKEN = /#{NUMBER}|[A-Za-z%]+/
    # A compound selector: a type or *, then classes, ids and :root.
    COMPOUND = /\A(\*|[A-Za-z][\w-]*)?((?:[.#][\w-]+|:root)*)\z/
    # The reader's colour scheme in a media query.
    SCHEME_QUERY = /\A\(\s*prefers-color-scheme\s*:\s*(light|dark)\s*\)\z/

    Rule = Struct.new(:selector, :steps, :declarations, :media, :order, :specificity)

    module_function

    # What the registry's component may have lost with the stylesheet: an
    # element only the stylesheet named (a gradient a class fills with, a
    # clip path a class clips by), which an unused-definitions pass then
    # removed. Carried from the static at its place in the tree.
    CARRIED = %w[defs linearGradient radialGradient clipPath].freeze

    # For each element of the component (by identity), the declarations the
    # static's stylesheet gives the element paired with it, last one winning
    # ([[property, value, important, selector], ...], empty when the static
    # has no stylesheet); and what was carried from the static into the
    # component's tree (one description each).
    def for_drawing(root, static_path, scheme:)
      require "nokogiri"
      raise Mismatch, "no static SVG at #{static_path}" unless File.file?(static_path)

      doc = Nokogiri::XML(File.read(static_path), &:nonet)
      svg = doc.root
      raise Mismatch, "the static's root is <#{svg&.name}>" unless svg&.name == "svg"

      pairs = {}.compare_by_identity
      carried = []
      pair(root, svg, pairs, "svg", carried)
      css = doc.xpath("//*[local-name()='style']").map(&:text).join("\n")
      return [ {}.compare_by_identity, carried ] if css.strip.empty?

      sheet = rules(css)
      custom = {}.compare_by_identity
      out = pairs.each_with_object({}.compare_by_identity) do |(element, node), found|
        declarations = cascade(sheet, node, scheme, custom)
        found[element] = declarations if declarations.any?
      end
      [ out, carried ]
    end

    # ---- the stylesheet

    def rules(css)
      css = css.gsub(%r{/\*.*?\*/}m, "").gsub("<![CDATA[", "").gsub("]]>", "")
      out = []
      parse_block(css, nil, out)
      out
    end

    def parse_block(css, media, out)
      rest = css
      until (rest = rest.strip).empty?
        if rest.start_with?("@media")
          open = rest.index("{") or raise Unsupported, "an unclosed @media"
          condition = rest[6...open].strip
          body, rest = balanced(rest, open)
          parse_block(body, condition, out)
        elsif rest.start_with?("@")
          raise Unsupported, "a stylesheet at-rule #{rest[0, 30].inspect}"
        else
          open = rest.index("{") or raise Unsupported, "a stylesheet rule with no body #{rest[0, 30].inspect}"
          close = rest.index("}", open) or raise Unsupported, "an unclosed stylesheet rule"
          declarations = declarations(rest[(open + 1)...close])
          rest[0...open].split(",").map(&:strip).reject(&:empty?).each do |selector|
            out << Rule.new(selector, steps(selector), declarations, media, out.size, specificity(selector))
          end
          rest = rest[(close + 1)..]
        end
      end
    end

    def balanced(text, open)
      depth = 0
      (open...text.size).each do |i|
        depth += 1 if text[i] == "{"
        depth -= 1 if text[i] == "}"
        return [ text[(open + 1)...i], text[(i + 1)..] ] if depth.zero?
      end
      raise Unsupported, "unbalanced braces in a stylesheet"
    end

    def declarations(body)
      body.split(";").filter_map do |entry|
        prop, value = entry.split(":", 2).map { _1&.strip }
        next if prop.nil? || prop.empty? || value.nil? || value.empty?

        important = value.match?(/\s*!important\z/i)
        [ prop.start_with?("--") ? prop : prop.downcase, value.sub(/\s*!important\z/i, ""), important ]
      end
    end

    def specificity(selector)
      ids = selector.scan(/#[\w-]+/).size
      classes = selector.scan(/\.[\w-]+|:root/).size
      types = selector.gsub(/#[\w-]+|\.[\w-]+|:root/, " ").scan(/[A-Za-z][\w-]*/).size
      [ ids, classes, types ]
    end

    # The selector's compound parts, right to left, each with how it meets
    # the one before it (:child or :descendant).
    def steps(selector)
      parts = selector.gsub(/\s*>\s*/, " > ").split(/\s+/)
      steps = []
      combinator = nil
      parts.each do |part|
        if part == ">"
          combinator = :child
          next
        end
        match = part.match(COMPOUND)
        raise Unsupported, "stylesheet selector #{selector.inspect}" if match.nil? || part.empty?

        steps << { type: match[1], classes: match[2].scan(/\.([\w-]+)/).flatten,
                   ids: match[2].scan(/#([\w-]+)/).flatten, root: match[2].include?(":root"),
                   combinator: combinator }
        combinator = :descendant
      end
      steps
    end

    def matches?(steps, node)
      step = steps.last
      return false unless compound?(step, node)
      return true if steps.size == 1

      rest = steps[0...-1]
      ancestor = element_parent(node)
      return !ancestor.nil? && matches?(rest, ancestor) if step[:combinator] == :child

      while ancestor
        return true if matches?(rest, ancestor)

        ancestor = element_parent(ancestor)
      end
      false
    end

    def compound?(step, node)
      return false if step[:type] && step[:type] != "*" && step[:type] != node.name

      classes = node["class"].to_s.split
      return false unless step[:classes].all? { classes.include?(_1) }
      return false unless step[:ids].all? { node["id"] == _1 }
      return false if step[:root] && !element_parent(node).nil?

      true
    end

    def element_parent(node)
      parent = node.parent
      parent.is_a?(Nokogiri::XML::Element) ? parent : nil
    end

    # Whether a rule under a media query applies to a drawing for this
    # scheme. The port's scheme is the page's dark class, so a query on the
    # reader's scheme is refused: the caller lists it and decides.
    def media_applies?(condition, scheme)
      return true if condition.nil?

      if (query = condition.match(SCHEME_QUERY))
        raise MediaQuery, "@media #{condition} in a #{scheme} drawing (#{query[1]})"
      end
      raise Unsupported, "@media #{condition}"
    end

    # The node's declarations, the cascade's winner last for each property,
    # custom properties resolved and left out.
    def cascade(sheet, node, scheme, custom)
      matched = sheet.select { media_applies?(_1.media, scheme) && matches?(_1.steps, node) }
      ordered = matched.flat_map { |rule| rule.declarations.map { [ *_1, rule ] } }
                       .sort_by { |_, _, important, rule| [ important ? 1 : 0, rule.specificity, rule.order ] }
      own = ordered.select { _1[0].start_with?("--") }.to_h { [ _1[0], _1[1] ] }
      custom[node] = inherited_custom(node, custom).merge(own)
      winners = {}
      ordered.each do |prop, value, important, rule|
        next if prop.start_with?("--")

        winners.delete(prop)
        winners[prop] = [ prop, resolve(value, custom[node]), important, rule.selector ]
      end
      winners.values
    end

    def inherited_custom(node, custom)
      parent = element_parent(node)
      parent && custom.key?(parent) ? custom[parent] : {}
    end

    def resolve(value, custom)
      value.gsub(/var\(\s*(--[\w-]+)\s*(?:,\s*([^)]*))?\)/) do
        custom[Regexp.last_match(1)] || Regexp.last_match(2) or raise Unsupported, "#{value} names no custom property"
      end
    end

    # ---- pairing the trees

    def svg?(node) = node.namespace.nil? || node.namespace.href == SVG_NS

    def skipped?(node)
      !svg?(node) || SKIPPED.include?(node.name) || (node.name == "defs" && node.element_children.all? { skipped?(_1) })
    end

    def component_children(element)
      element.children.select do |child|
        child.is_a?(Element) && !child.name.match?(Drawing::DROPPED_ELEMENTS) &&
          !(child.name == "script" && child.children.empty?)
      end
    end

    def pair(element, node, pairs, where, carried)
      raise Mismatch, "#{where}: <#{element.name}> where the static has <#{node.name}>" unless element.name == node.name

      geometry!(element, node, where)
      pairs[element] = node
      statics = node.element_children
      i = 0
      component_children(element).each_with_index do |child, n|
        while statics[i] && !(svg?(statics[i]) && statics[i].name == child.name)
          lacking = statics[i]
          unless skipped?(lacking)
            raise Mismatch, "#{where}: the static has a <#{lacking.name}> the component lacks" unless CARRIED.include?(lacking.name)

            element.children.insert(element.children.index { _1.equal?(child) }, carry(lacking, pairs, carried, where))
          end
          i += 1
        end
        raise Mismatch, "#{where}: the component has a <#{child.name}> the static lacks" unless statics[i]

        pair(child, statics[i], pairs, "#{where}/#{child.name}[#{n}]", carried)
        i += 1
      end
      statics[i..].to_a.reject { skipped?(_1) }.each do |lacking|
        raise Mismatch, "#{where}: the static has a <#{lacking.name}> the component lacks" unless CARRIED.include?(lacking.name)

        element.children << carry(lacking, pairs, carried, where)
      end
    end

    # A static element as the component's tree has it (the JSX's attribute
    # names: camelCase presentation attributes, xlinkHref, a style object),
    # so the generator's element and attribute rules apply to it as to the
    # rest; its class is left to the stylesheet's rules, which reach it
    # through the pairs.
    def carry(node, pairs, carried = nil, where = nil)
      attrs = node.attribute_nodes.filter_map do |attr|
        prefix = attr.namespace&.prefix
        name = prefix ? "#{prefix}:#{attr.name}" : attr.name
        case name
        when "class" then nil
        when "xlink:href" then [ "xlinkHref", attr.value ]
        when "xml:space" then [ "xmlSpace", attr.value ]
        when "style" then [ "style", { style: style_entries(attr.value) } ]
        else
          next nil if prefix

          camel = name.gsub(/-([a-z])/) { Regexp.last_match(1).upcase }
          [ Drawing::KEBAB.include?(camel) ? camel : name, attr.value ]
        end
      end
      children = node.children.filter_map do |child|
        if child.element?
          carry(child, pairs) if svg?(child) && !SKIPPED.include?(child.name)
        elsif child.text? && !child.text.strip.empty?
          Text.new(child.text)
        end
      end
      element = Element.new(node.name, attrs, children)
      pairs[element] = node
      if carried
        inside = node.xpath(".//*").map(&:name).tally.map { |name, n| "#{n} #{name}" }
        carried << "<#{node.name}#{"##{node["id"]}" if node["id"]}>#{" (#{inside.join(", ")})" if inside.any?} into #{where}"
      end
      element
    end

    # A style attribute's declarations as a style object's entries.
    def style_entries(text)
      text.split(";").filter_map do |entry|
        prop, value = entry.split(":", 2).map { _1&.strip }
        next if prop.nil? || prop.empty? || value.nil? || value.empty?

        [ prop.gsub(/-([a-z])/) { Regexp.last_match(1).upcase }, value ]
      end
    end

    def geometry!(element, node, where)
      GEOMETRY.each do |name|
        next if where == "svg" && %w[width height x y].include?(name)

        mine = element.attrs.find { _1[0] == name }&.last
        mine = nil unless mine.is_a?(String)
        next if same?(mine, node[name], name)

        raise Mismatch, "#{where}: #{name} differs (#{mine.to_s[0, 24].inspect}, static #{node[name].to_s[0, 24].inspect})"
      end
    end

    def same?(mine, theirs, name)
      blank = ZERO.include?(name) ? "0" : ""
      a = (mine || blank).scan(TOKEN)
      b = (theirs || blank).scan(TOKEN)
      return false unless a.size == b.size

      a.zip(b).all? do |x, y|
        if x.match?(/\A#{NUMBER}\z/) && y.match?(/\A#{NUMBER}\z/)
          (x.to_f - y.to_f).abs <= 1e-4 * [ 1.0, x.to_f.abs, y.to_f.abs ].max
        else
          x == y
        end
      end
    end
  end

  # ------------------------------------------------------------ converting

  # Turns one drawing's JSX tree into the SVG lines of the template.
  class Drawing
    ELEMENTS = %w[svg g path circle ellipse rect line polyline polygon defs clipPath mask linearGradient radialGradient
                  stop filter feGaussianBlur feBlend feFlood feColorMatrix feOffset feComposite feMerge feMergeNode
                  feMorphology feTurbulence feDisplacementMap feDropShadow feComponentTransfer feFuncA feFuncR feFuncG
                  feFuncB feSpecularLighting feDiffuseLighting fePointLight feDistantLight feSpotLight feTile use symbol
                  title desc text tspan pattern marker switch image].freeze
    # Editor data with no drawing in it: dropped with everything inside.
    DROPPED_ELEMENTS = /\A(metadata|[a-z]+:[\w.-]+)\z/
    KEPT = %w[d fill cx cy r rx ry x y x1 x2 y1 y2 fx fy fr offset id viewBox width height transform result in in2 values
              mode operator points dx dy opacity stroke mask filter version overflow color href gradientUnits
              gradientTransform preserveAspectRatio stdDeviation filterUnits maskUnits maskContentUnits clipPathUnits
              patternContentUnits patternUnits patternTransform primitiveUnits baseProfile xmlns k1 k2 k3 k4 type
              tableValues slope intercept amplitude exponent scale xChannelSelector yChannelSelector baseFrequency
              numOctaves seed stitchTiles radius order kernelMatrix edgeMode spreadMethod textLength lengthAdjust
              startOffset refX refY markerWidth markerHeight markerUnits orient display visibility cursor rotate
              surfaceScale specularConstant specularExponent diffuseConstant azimuth elevation pointsAtX pointsAtY
              pointsAtZ limitingConeAngle].freeze
    # SVG presentation attributes the original's markup spells in camelCase.
    KEBAB = %w[fillRule fillOpacity clipRule clipPath stopColor stopOpacity strokeWidth strokeLinecap strokeLinejoin
               strokeMiterlimit strokeOpacity strokeDasharray strokeDashoffset floodColor floodOpacity
               colorInterpolationFilters colorInterpolation colorRendering lightingColor maskType paintOrder fontFamily
               fontSize fontWeight fontStyle fontStretch fontVariant letterSpacing wordSpacing textAnchor
               textDecoration dominantBaseline alignmentBaseline baselineShift shapeRendering imageRendering
               textRendering vectorEffect markerStart markerMid markerEnd pointerEvents writingMode
               unicodeBidi direction].freeze
    NAMESPACED = { "xlinkHref" => "xlink:href", "xmlSpace" => "xml:space", "xmlnsXlink" => "xmlns:xlink",
                   "xmlLang" => "xml:lang" }.freeze
    # Editor namespaces and their attributes, and what the root names for itself.
    DROPPED_ATTRIBUTES = /\A(aria-[a-z]+|role|xmlns(?!Xlink)[A-Z]\w*|(inkscape|sodipodi|sketch|rdf)[A-Z]\w*)\z/
    # Style properties that are presentation attributes in SVG.
    STYLE_ATTRIBUTES = %w[fill fillRule fillOpacity clipRule clipPath stroke strokeWidth strokeLinecap strokeLinejoin
                          strokeMiterlimit strokeOpacity strokeDasharray strokeDashoffset stopColor stopOpacity opacity
                          maskType mask filter display visibility paintOrder color fontFamily fontSize fontWeight
                          fontStyle letterSpacing wordSpacing textAnchor colorInterpolationFilters floodColor
                          floodOpacity shapeRendering overflow transform pointerEvents vectorEffect cursor].freeze
    BLENDS = %w[normal multiply screen overlay darken lighten color-dodge color-burn hard-light soft-light difference
                exclusion hue saturation color luminosity plus-darker plus-lighter].freeze
    # Style properties with no effect on an SVG drawing, dropped at these values (any value for nil).
    INERT_STYLES = { "lineHeight" => nil, "flex" => nil, "textIndent" => %w[0], "textAlign" => %w[start],
                     "textTransform" => %w[none], "textDecorationLine" => %w[none], "textDecorationStyle" => nil,
                     "textDecorationColor" => nil, "whiteSpace" => %w[normal], "solidColor" => nil,
                     "solidOpacity" => nil, "blockProgression" => nil, "fontFeatureSettings" => %w[normal],
                     "fontVariantAlternates" => %w[normal], "fontVariantNumeric" => %w[normal],
                     "fontVariantCaps" => %w[normal], "fontVariantLigatures" => %w[normal],
                     "fontVariantEastAsian" => %w[normal], "fontVariantPosition" => %w[normal],
                     "enableBackground" => nil, "marker" => %w[none], "transform" => %w[none],
                     "isolation" => %w[auto], "mixBlendMode" => %w[normal], "fontVariant" => %w[normal],
                     "InkscapeFontSpecification" => nil, "fontStretch" => %w[normal], "textOrientation" => %w[mixed],
                     "textDecoration" => %w[none], "shapePadding" => %w[0], "transition" => nil,
                     "direction" => %w[ltr], "writingMode" => %w[lr-tb horizontal-tb], "baselineShift" => %w[baseline] }.freeze
    # What the root's own style may say about its box, which the port sets.
    ROOT_BOX_STYLES = /\A(width|height|display|flex|lineHeight|verticalAlign|transformOrigin|
                         (margin|padding)(Top|Right|Bottom|Left)?|(max|min)(Width|Height))\z/x

    # The CSS properties a stylesheet rule may give as an attribute.
    PRESENTATION = (KEBAB + STYLE_ATTRIBUTES).map { _1.gsub(/([A-Z])/) { "-#{Regexp.last_match(1).downcase}" } }.uniq.freeze

    attr_reader :slot, :tag, :view_box, :ids, :dropped, :carried

    # static: the static SVG to take the colour from, for a drawing whose
    # stylesheet the registry's component lost; nil writes it as it stands.
    def initialize(source, tag:, slot:, static: nil, scheme: nil)
      @tag = tag
      @slot = slot
      @dropped = []
      @inlined = []
      @root = Jsx.parse(source)
      raise Unsupported, "the root is <#{@root.name}>" unless @root.name == "svg"

      @rules, @carried = static ? StaticStyle.for_drawing(@root, static, scheme: scheme) : [ {}, [] ]

      @ids = []
      collect_ids(@root)
      @view_box = attribute(@root, "viewBox") or raise Unsupported, "no viewBox"
      numbers = @view_box.split(/[\s,]+/).map { Float(_1, exception: false) }
      raise Unsupported, "viewBox #{@view_box.inspect}" unless numbers.size == 4 && numbers.all? && numbers[2].positive? && numbers[3].positive?

      @width = number(numbers[2])
      @height = number(numbers[3])
    end

    def number(float) = float == float.round ? float.round.to_s : float.to_s

    def attribute(element, attr) = element.attrs.find { _1[0] == attr }&.last

    def collect_ids(element)
      return unless element.is_a?(Element) && !element.name.match?(DROPPED_ELEMENTS)

      id = attribute(element, "id")
      @ids << id if id.is_a?(String)
      element.children.each { collect_ids(_1) }
    end

    # The drawing's lines at an indent: its own <svg> start tag first.
    def lines(indent, svg_class:)
      @inlined = []
      own = [ [ "data-slot", slot ], [ "class", svg_class ], [ "width", "<%= width_for(#{@width}, #{@height}) %>" ],
             [ "height", "<%= size %>" ] ]
      attrs = convert_attrs(@root, root: true)
      raise Unsupported, "the root's style gives it a class" if attrs.any? { _1[0] == "class" }

      attrs = own + attrs + [ [ "aria-hidden", "true" ], [ "focusable", "false" ] ]
      out = [ indent + start_tag("svg", attrs, empty: false) ] + children_lines(@root, indent + "  ") + [ "#{indent}</svg>" ]
      @converted = true
      out
    end

    # What the static's stylesheet gave the drawing's elements, one entry
    # per declaration written ({ element:, prop:, value:, selector: }).
    def inlined
      lines("", svg_class: "") unless @converted
      @inlined
    end

    private

    def children_lines(element, indent)
      element.children.flat_map { node_lines(_1, indent) }
    end

    def node_lines(node, indent)
      if node.is_a?(Text)
        text = jsx_text(node.value)
        return [] if text.empty?

        return [ indent + escape_text(text) ]
      end
      if node.name.match?(DROPPED_ELEMENTS) || (node.name == "script" && node.children.empty?)
        @dropped << "<#{node.name}>"
        return []
      end
      raise Unsupported, "element <#{node.name}>" unless ELEMENTS.include?(node.name)

      attrs = convert_attrs(node, root: false)
      texts = node.children.all? { _1.is_a?(Text) }
      if node.children.empty? || (texts && node.children.map { jsx_text(_1.value) }.join.empty?)
        [ indent + start_tag(node.name, attrs, empty: true) ]
      elsif texts
        [ "#{indent}#{start_tag(node.name, attrs, empty: false)}#{escape_text(node.children.map { jsx_text(_1.value) }.join)}</#{node.name}>" ]
      else
        [ indent + start_tag(node.name, attrs, empty: false) ] + children_lines(node, indent + "  ") + [ "#{indent}</#{node.name}>" ]
      end
    end

    # JSX's whitespace rule for a text child: each line trimmed where it
    # meets another, blank lines gone, the rest joined by one space.
    def jsx_text(value)
      lines = value.split(/\r\n|\n|\r/, -1)
      return value if lines.size == 1

      kept = lines.each_with_index.map do |line, index|
        line = line.lstrip unless index.zero?
        line = line.rstrip unless index == lines.size - 1
        line
      end
      kept.reject(&:empty?).join(" ")
    end

    def convert_attrs(element, root:)
      out = []
      classes = []
      styled = []
      element.attrs.each do |attr, value|
        if value.is_a?(Hash)
          raise Unsupported, "a style on #{attr}" unless attr == "style"

          styled.concat(value[:style].map { kebab(_1[0]) })
          convert_style(value[:style], root: root, element: element).each do |kind, name, val|
            if kind == :class
              classes << name
            else
              out.reject! { _1[0] == name }
              out << [ name, val ]
            end
          end
          next
        end
        raise Unsupported, "a boolean attribute #{attr}" if value == true

        name = svg_name(attr)
        next unless name

        out.reject! { _1[0] == name }
        out << [ name, value ]
      end
      inline_rules(element, out, classes, styled) if @rules.key?(element)
      out << [ "class", classes.join(" ") ] if classes.any?
      out.filter_map { |name, value| (rewritten = rewrite_ids(name, value, element.name)) && [ name, rewritten ] }
    end

    def svg_name(attr)
      if attr.match?(DROPPED_ATTRIBUTES)
        @dropped << attr
        nil
      elsif attr == "style"
        raise Unsupported, "a style string"
      elsif NAMESPACED.key?(attr) then NAMESPACED[attr]
      elsif KEPT.include?(attr) || attr.start_with?("data-") then attr
      elsif KEBAB.include?(attr) then kebab(attr)
      else raise Unsupported, "attribute #{attr}"
      end
    end

    def kebab(attr) = attr.gsub(/([A-Z])/) { "-#{Regexp.last_match(1).downcase}" }

    # The static's stylesheet declarations for this element, written as its
    # attributes: each replaces an attribute of the same name the original
    # had as an attribute, and gives way to one its style object set (unless
    # the rule was !important). A blend mode or isolation is a class, as the
    # style object's is.
    def inline_rules(element, out, classes, styled)
      @rules[element].each do |prop, value, important, selector|
        next if styled.include?(prop) && !important

        case prop
        when "mix-blend-mode"
          raise Unsupported, "mix-blend-mode #{value}" unless BLENDS.include?(value)

          classes.reject! { _1.start_with?("mix-blend-") }
          classes << "mix-blend-#{value}" unless value == "normal"
        when "isolation"
          classes.delete("isolate")
          classes << "isolate" if value == "isolate"
        else
          camel = prop.gsub(/-([a-z])/) { Regexp.last_match(1).upcase }
          next if INERT_STYLES.key?(camel) && (INERT_STYLES[camel].nil? || INERT_STYLES[camel].include?(value))
          raise Unsupported, "a stylesheet's #{prop}: #{value}" unless PRESENTATION.include?(prop)

          index = out.index { _1[0] == prop }
          index ? out[index] = [ prop, value ] : out << [ prop, value ]
        end
        @inlined << { element: element.name, prop: prop, value: value, selector: selector }
      end
    end

    def convert_style(entries, root:, element:)
      entries.filter_map do |prop, value|
        if root && prop.match?(ROOT_BOX_STYLES)
          @dropped << "style #{prop} on the root"
          nil
        elsif INERT_STYLES.key?(prop) && (INERT_STYLES[prop].nil? || INERT_STYLES[prop].include?(value))
          @dropped << "style #{prop}: #{value}"
          nil
        elsif prop == "mixBlendMode"
          raise Unsupported, "mix-blend-mode #{value}" unless BLENDS.include?(value)

          [ :class, "mix-blend-#{value}" ]
        elsif prop == "isolation" && value == "isolate"
          [ :class, "isolate" ]
        elsif STYLE_ATTRIBUTES.include?(prop)
          [ :attr, kebab(prop), value ]
        else
          raise Unsupported, "style #{prop}: #{value} on <#{element.name}>"
        end
      end
    end

    def id_ref(id) = "<%= uid %>-#{tag}-#{id}"

    # A reference to an id the drawing lacks (a page names every id it
    # asks for, so it cannot stay): written as what the browser draws for
    # it. A paint server that is not there paints nothing, so fill or
    # stroke is none; a clip path that is not there is as if not given, so
    # the attribute goes (nil). Anything else is refused.
    def dangling(name, value)
      reference = value[/url\([^)]*\)/] || value
      if %w[fill stroke].include?(name) && value.match?(/\A\s*url\([^)]*\)\s*\z/)
        @dropped << "#{name} naming a missing id, drawn as none: #{reference}"
        "none"
      elsif name == "clip-path"
        @dropped << "clip-path naming a missing id, dropped: #{reference}"
        nil
      else
        raise Unsupported, "#{name} names a missing id: #{reference}"
      end
    end

    # An <image>'s embedded PNG is carried as the original has it; every
    # other data: or external reference refuses the item.
    def rewrite_ids(name, value, element_name = nil)
      return value if element_name == "image" && name.end_with?("href") && value.match?(%r{\A\s*data:image/png;base64,[A-Za-z0-9+/=]+\z})

      if (name.end_with?("href") || name == "src") && value.match?(%r{\A\s*(https?:|//|data:|javascript:)}i)
        raise Unsupported, "an external reference #{value[0, 40]}"
      end
      raise Unsupported, "an external url() #{value[0, 40]}" if value.match?(/url\(\s*['"]?(?!#)/)
      return value if @ids.empty? && !value.include?("url(#") && !(name.end_with?("href") && value.start_with?("#"))

      if name == "id"
        id_ref(value)
      elsif name.end_with?("href") && value.start_with?("#")
        target = value[1..]
        return dangling(name, value) unless @ids.include?(target)

        "##{id_ref(target)}"
      else
        targets = value.scan(/url\(\s*['"]?#([^)'"\s]+)['"]?\s*\)/).flatten
        return dangling(name, value) if targets.any? { !@ids.include?(_1) }

        value.gsub(/url\(\s*['"]?#([^)'"\s]+)['"]?\s*\)/) { "url(##{id_ref(Regexp.last_match(1))})" }
      end
    end

    def start_tag(name, attrs, empty:)
      parts = attrs.map { |attr, value| %(#{attr}="#{value.start_with?("<%=") || value.include?("<%= uid %>") ? erb_value(value) : escape_attr(value)}") }
      "<#{([ name ] + parts).join(" ")}#{empty ? "/>" : ">"}"
    end

    # A value holding ERB: the ERB kept, the text around it escaped.
    def erb_value(value)
      value.split(/(<%=.*?%>)/).map { _1.start_with?("<%=") ? _1 : escape_attr(_1) }.join
    end

    def escape_attr(value)
      raise Unsupported, "an ERB tag in a value" if value.include?("<%")

      value.gsub("&", "&amp;").gsub('"', "&quot;").gsub("<", "&lt;").gsub(">", "&gt;")
    end

    def escape_text(text)
      raise Unsupported, "an ERB tag in text" if text.include?("<%")

      text.gsub("&", "&amp;").gsub("<", "&lt;").gsub(">", "&gt;")
    end
  end

  # ----------------------------------------------------------------- item

  # One logo's port: its names, its drawings and every file of it.
  class Item
    attr_reader :item, :name, :title, :forms, :drawings, :colour

    # colour: the drawings (by tag: logo, logo-dark, wordmark-light, ...)
    # whose colour comes from svgl.app's static SVG; the rest are written as
    # the registry has them.
    def initialize(item, colour: [])
      @item = item
      @colour = colour
      @path = SvglGenerate.fetched(File.join(SOURCES, "#{item}.json"), format(SOURCE_URL, item))

      @json = JSON.parse(File.read(@path))
      files = Array(@json["files"]).reject { _1["content"].to_s.strip.empty? }
      raise Unsupported, "no files" if files.empty?

      entry, @forms, urls = Roles.for(item, files)
      @title = entry["title"]
      @name = Naming.name(REGISTRY, item)
      problem = Naming.helper_problem(helper) if Naming.respond_to?(:helper_problem) && ENV["SVGL_CHECK_HELPERS"]
      raise Unsupported, problem if problem

      @drawings = {}
      @forms.each do |form, by_scheme|
        by_scheme.each do |scheme, file|
          tag = scheme == "any" ? form : "#{form}-#{scheme}"
          url = urls[file]
          static = (static_path(url) if colour.include?(tag))
          @drawings[tag] = { form: form, scheme: scheme, url: url,
                             drawing: Drawing.new(file["content"], tag: tag, slot: "#{slot}-#{tag}",
                                                                   static: static, scheme: scheme) }
        end
      end
      files
    end

    # Where the static SVG svgl.app serves at url is kept for this item.
    def static_path(url) = File.join(STATIC, item, File.basename(url))

    # The drawings that take their colour from the static SVG.
    def coloured = drawings.select { |_, d| d[:drawing].inlined.any? || d[:drawing].carried.any? }

    def helper = Naming.helper(name, port: true)
    def constant = Naming.constant(name)
    def folder = Naming.folder(name)
    def slot = Naming.slot(name)
    def both_forms? = forms.size == 2
    def themed? = forms.values.any? { _1.key?("light") }
    def ids? = drawings.values.any? { _1[:drawing].ids.any? }
    def only_form = forms.keys.first

    def pin
      canonical = lambda do |value|
        case value
        when Hash then value.map { |k, v| [ k.to_s, canonical.(v) ] }.sort_by(&:first).to_h
        when Array then value.map { canonical.(_1) }
        else value
        end
      end
      Digest::SHA256.hexdigest(JSON.generate(canonical.(@json)))
    end

    def license = File.read(SvglGenerate.fetched(LICENSE, LICENSE_URL))
    def copyright = license.lines.map(&:strip).find { _1.match?(/\ACopyright\b/) }

    # ---- words

    def noun
      return "logo and wordmark" if both_forms?

      only_form == "wordmark" ? "wordmark" : "logo"
    end

    def paired_forms = forms.select { |_, by| by.key?("light") }.keys
    def single_forms = forms.keys - paired_forms
    def form_noun(form) = form == "logo" ? "logo" : "wordmark"

    def description
      if paired_forms.empty?
        "The #{title} #{noun} as inline SVG, one drawing for light and dark backgrounds."
      elsif single_forms.empty?
        "The #{title} #{noun}, #{"each " if both_forms?}drawn for light and dark backgrounds, following the page's colour scheme."
      else
        "The #{title} logo and wordmark as inline SVG; the #{form_noun(paired_forms.first)} is drawn for light and " \
          "dark backgrounds, following the page's colour scheme."
      end
    end

    def theme_words
      return nil unless themed?

      words = "It draws the light-background drawing, and the dark-background one under the dark class; " \
              "theme: :light or :dark always draws that one"
      words += " (the #{form_noun(single_forms.first)} has one drawing for both)" if single_forms.any?
      "#{words}."
    end

    def docs
      [
        "Render it with #{helper}.",
        "size: sets the height in px (#{SIZE} by default); the width follows the logo's proportions.",
        ("wordmark: true draws the wordmark instead of the logo." if both_forms?),
        theme_words,
        "It is an image named #{title}; label: names it otherwise, and decorative: true hides it from assistive " \
        "technology beside its own name. class: goes on the root.",
        "The logo is its owner's trademark."
      ].compact.join(" ")
    end

    # ---- files

    def yaml_scalar(text)
      text = text.to_s.gsub(/\s+/, " ").strip
      text.empty? || text.match?(/[:#'"@\[\]{}&*!|>%`,]|\A[-?]/) ? text.to_json : text
    end

    def folded(text, indent: "  ", width: 78)
      lines = [ +"" ]
      text.split.each do |word|
        if lines.last.empty? then lines.last << word
        elsif indent.size + lines.last.size + 1 + word.size > width then lines << word.dup
        else lines.last << " " << word
        end
      end
      lines.map { indent + _1 }.join("\n")
    end

    def item_yml
      <<~YAML
        name: #{name}
        type: registry:component
        title: #{yaml_scalar("#{title} logo")}
        description: #{yaml_scalar(description)}
        traits:
          - own-colors
        docs: >-
        #{folded(docs)}
        source:
          registry: "#{REGISTRY}"
          item: #{yaml_scalar(item)}
          url: https://svgl.app/r/#{item}.json
          sha256: #{pin}
          repository: #{REPOSITORY}
          license: MIT
          copyright: #{yaml_scalar(copyright)}
      YAML
    end

    def comment(text, indent)
      folded(text, indent: "#{indent}# ", width: 80)
    end

    def drawing_doc(form, scheme)
      what = form == "logo" ? "The logo" : "The wordmark"
      case scheme
      when "light" then "#{what} drawn for a light background"
      when "dark" then "#{what} drawn for a dark background"
      else "#{what}, one drawing for light and dark backgrounds"
      end
    end

    def component_rb
      summary = "#{description} It is an image named by label:, or hidden from assistive technology with " \
                "decorative: true."
      adapted = "Adapted from svgl's #{item} (MIT, #{copyright}), https://github.com/#{REPOSITORY}."
      lines = []
      lines << "# frozen_string_literal: true"
      lines << ""
      lines << "module Community"
      lines << "  module #{constant}"
      lines << comment(summary, "    ")
      lines << "    #"
      lines << comment(adapted, "    ")
      lines << "    #"
      if coloured.any?
        urls = coloured.values.map { _1[:url] }.uniq
        files = urls.size == 1 ? "file, whose stylesheet" : "files, whose stylesheets"
        lines << comment("Its colours are those of svgl.app's static #{files} the registry's component lost: " \
                         "#{urls.join(", ")}.", "    ")
        lines << "    #"
      end
      lines << "    # @example Beside its name, at 24 px"
      lines << "    #   <%= #{helper}(size: #{SMALL}, decorative: true) %> #{title}"
      if both_forms?
        lines << "    # @example The wordmark"
        lines << "    #   <%= #{helper}(wordmark: true) %>"
      end
      lines << "    class Component < Poetry::Core::Component"
      lines << "      helper :#{helper}"
      lines << ""
      lines << "      AGENT_RULES = ["
      lines << %(        "size: is the height in px; the width follows the logo's proportions.",)
      lines << %(        "It is an image named by label:; pass decorative: true when the logo sits beside its own name.")
      lines << "      ].freeze"
      if themed?
        lines << ""
        lines << %(      SCHEME_CLASSES = { "light" => "dark:hidden", "dark" => "hidden dark:block" }.freeze)
      end
      lines << ""
      lines << %(      option :size, :integer, default: #{SIZE}, doc: "Height in px; the width follows the logo's proportions.")
      lines << %(      option :wordmark, :boolean, default: false, doc: "Draw the wordmark instead of the logo.") if both_forms?
      if themed?
        lines << %(      option :theme, :symbol, default: :auto,)
        lines << %(                              doc: ":auto draws the light-background drawing, and the dark-background one under " \\)
        lines << %(                                   "the dark class; :light or :dark always draws that one.")
      end
      lines << %(      option :label, :string, default: #{title.to_json}, doc: "The accessible name.")
      lines << %(      option :decorative, :boolean, default: false,)
      lines << %(                                    doc: "Hidden from assistive technology, for a logo beside its own name.")
      lines << ""
      lines << %(      part #{slot.to_json}, "The inline root: an image named by label:")
      drawings.each_value do |d|
        lines << %(      part #{d[:drawing].slot.to_json}, #{drawing_doc(d[:form], d[:scheme]).to_json})
      end
      lines << ""
      lines << "      private"
      lines << ""
      lines << "      def root_attributes"
      lines << "        # An image named by label:, or hidden when decorative."
      lines << %(        super(decorative ? { "aria-hidden" => "true" } : { "role" => "img", "aria-label" => label }))
      lines << "      end"
      if themed?
        lines << ""
        lines << "      # The scheme asked for, or nil while the drawing follows the page."
        lines << "      def forced_theme = %w[light dark].find { _1 == theme.to_s }"
        lines << ""
        lines << "      # Whether the drawing for this background is drawn."
        lines << "      def drawn?(scheme) = forced_theme.nil? || forced_theme == scheme"
        lines << ""
        lines << "      # A drawing's classes: it shrinks with its container and, while it"
        lines << "      # follows the page, hides in the other scheme."
        lines << %(      def svg_class(scheme) = [ "h-auto max-w-full", (SCHEME_CLASSES[scheme] unless forced_theme) ].compact.join(" "))
      end
      lines << ""
      lines << "      # The width for the height asked for, in the viewBox's proportions."
      lines << "      def width_for(width, height) = (size * width.to_f / height).round(2)"
      if ids?
        lines << ""
        lines << "      # The prefix of every id in the drawings, one per instance. Asked for"
        lines << "      # once: poetry_instance_id answers a new id on every call, and each id"
        lines << "      # and what names it must agree. The light and dark drawings' ids differ"
        lines << "      # too: a reference into the hidden drawing does not apply."
        lines << %(      def uid = @uid ||= poetry_instance_id(#{slot.to_json}))
      end
      lines << "    end"
      lines << "  end"
      lines << "end"
      "#{lines.join("\n")}\n"
    end

    def guard(form, scheme)
      conditions = []
      conditions << (form == "wordmark" ? "wordmark" : "!wordmark") if both_forms?
      conditions << %(drawn?("#{scheme}")) unless scheme == "any"
      conditions.empty? ? nil : conditions.join(" && ")
    end

    def template
      lines = [ "<%= element_tag(:span, **root_attributes) do %>" ]
      drawings.each_value do |d|
        condition = guard(d[:form], d[:scheme])
        svg_class = d[:scheme] == "any" ? "h-auto max-w-full" : %(<%= svg_class("#{d[:scheme]}") %>)
        if condition
          lines << "  <% if #{condition} %>"
          lines.concat(d[:drawing].lines("    ", svg_class: svg_class))
          lines << "  <% end %>"
        else
          lines.concat(d[:drawing].lines("  ", svg_class: svg_class))
        end
      end
      lines << "<% end %>"
      "#{lines.join("\n")}\n"
    end

    def style_rb
      <<~RUBY
        # frozen_string_literal: true

        module Community
          module #{constant}
            # Layout only: the root sits inline beside text and never grows wider
            # than its container. The drawings' colours are the logo's own.
            class Style < Poetry::Core::Style
              base "inline-flex max-w-full shrink-0 items-center"
            end
          end
        end
      RUBY
    end

    def preview_rb
      <<~RUBY
        # frozen_string_literal: true

        module Community
          module #{constant}
            class Preview < Poetry::Core::Preview::Base
              def default = render_component
              def small = render_component(size: #{SMALL})#{"\n      def wordmark = render_component(wordmark: true)" if both_forms?}
            end
          end
        end
      RUBY
    end

    def demo_calls
      calls = [ helper, "#{helper}(size: #{SMALL})" ]
      calls << "#{helper}(wordmark: true)" if both_forms?
      calls
    end

    def demo
      panel = lambda do |extra|
        [ "  <div class=\"#{extra}flex min-w-0 flex-wrap items-center gap-6 rounded-xl border bg-background p-6 text-foreground\">",
         *demo_calls.map { "    <%= #{_1} %>" },
         "  </div>" ]
      end
      [ "<div class=\"flex w-full min-w-0 flex-col gap-4\">", *panel.(""), *panel.("dark "), "</div>" ].join("\n") + "\n"
    end

    # Every file of the port, by its path in the item's folder. Built once:
    # building it is what finds a drawing the shape cannot carry.
    def files
      base = "files/app/components/community/#{folder}"
      @files ||= {
        "item.yml" => item_yml,
        "LICENSE" => license,
        "demo.html.erb" => demo,
        "#{base}/component.rb" => component_rb,
        "#{base}/component.html.erb" => template,
        "#{base}/style.rb" => style_rb,
        "#{base}/preview.rb" => preview_rb
      }
    end

    # What the drawings leave out of the original, said in the report.
    def dropped = drawings.values.flat_map { _1[:drawing].dropped }.uniq

    def write(checkout, force: false)
      folder_path = File.join(checkout, "registry/items", name)
      if File.exist?(folder_path)
        raise Unsupported, "registry/items/#{name} is there already (--force replaces it)" unless force

        FileUtils.rm_rf(Dir.glob(File.join(folder_path, "*")) - [ File.join(folder_path, "screenshot.webp") ])
      end
      contents = files
      contents.each do |relative, content|
        target = File.join(folder_path, relative)
        FileUtils.mkdir_p(File.dirname(target))
        File.write(target, content)
      end
      folder_path
    end
  end

  # --------------------------------------------------------------- the CLI

  def self.run(argv)
    report = argv.delete("--report")
    force = argv.delete("--force")
    colour = Hash.new { |h, k| h[k] = [] }
    if (at = argv.index("--colour"))
      list = argv.delete_at(at + 1) or abort "--colour needs a file"
      argv.delete_at(at)
      File.readlines(list, chomp: true).map(&:split).each { |item, tag| colour[item] << tag if tag }
    end
    load_naming
    if report
      names = argv.empty? ? Dir[File.join(SOURCES, "*.json")].map { File.basename(_1, ".json") }.sort : argv
      report(names)
    else
      checkout, *items = argv
      abort "usage: generate.rb CHECKOUT [--force] ITEM... | generate.rb --report [ITEM...]" unless checkout && items.any?
      abort "#{checkout} has no registry/items" unless File.directory?(File.join(checkout, "registry/items"))

      failed = 0
      items.each do |name|
        item = Item.new(name, colour: colour.fetch(name, []))
        missing = item.colour - item.coloured.keys
        raise Unsupported, "no colour taken for #{missing.join(", ")}" if missing.any?

        folder = item.write(checkout, force: force)
        coloured = item.coloured.keys
        puts "#{item.name}: #{folder}#{" (coloured #{coloured.join(", ")})" if coloured.any?}" \
             "#{" (dropped #{item.dropped.join(", ")})" if item.dropped.any?}"
      rescue Unsupported => e
        failed += 1
        warn "#{name}: not written: #{e.message}"
      end
      exit(failed.zero? ? 0 : 1)
    end
  end

  def self.load_naming
    require NAMING
  end

  def self.report(names)
    refused = {}
    shapes = Hash.new(0)
    dropped = Hash.new { |h, k| h[k] = [] }
    names.each do |name|
      item = Item.new(name)
      item.files
      shapes[item.forms.map { |form, by| "#{form}:#{by.keys.join("+")}" }.join(" ")] += 1
      item.dropped.each { dropped[_1] << name }
    rescue Unsupported => e
      refused[name] = e.message
    end
    handled = names.size - refused.size
    puts "handled #{handled} of #{names.size} (#{(100.0 * handled / names.size).round(1)}%)"
    puts "\nshapes:"
    shapes.sort_by { -_2 }.each { |shape, count| puts format("  %-40s %4d", shape, count) }
    puts "\ndropped (what the generator leaves out, by item):"
    dropped.sort_by { -_2.size }.each { |what, items| puts format("  %-44s %4d  %s", what, items.size, items.first(6).join(", ")) }
    puts "\nrefused:"
    refused.each { |name, why| puts "  #{name}: #{why}" }
  end
end

SvglGenerate.run(ARGV.dup) if $PROGRAM_NAME == __FILE__
