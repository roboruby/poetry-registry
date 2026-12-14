# frozen_string_literal: true

module Community
  module ReuiFilters
    # The filter query as plain data, and what a host does with it on the
    # server. A query is always a group: { "id", "type" => "group",
    # "combinator" => "and" | "or", "rules" => [...] }, and each entry of
    # rules is a rule ({ "id", "type" => "rule", "path" => [...],
    # "operator", "value", "negated" }) or another group. It is the JSON the
    # component's hidden input submits, parsed back with Query.parse.
    #
    #   query = Query.query([ Query.rule(id: "r1", path: ["status"], operator: "is_any_of", value: %w[active]) ])
    #   Query.count(query)                       # => 1
    #   rows.select { |row| Query.match?(row, query) }
    #
    # match? reads a rule's path from the record (a hash by string or
    # symbol keys, or an object's methods, one segment at a time), or
    # through read: when the record stores it differently. A rule with
    # nothing to test yet (no operator, no value, an empty list or a half
    # filled range) matches everything, as does an empty group, so a
    # filter being built never empties the list under it.
    #
    # Adapted from ReUI's filters query model (MIT, Copyright (c) 2025
    # Keenthemes Inc), https://github.com/keenthemes/reui.
    module Query
      module_function

      # An empty or seeded query. The root's id defaults to "root".
      def query(rules = [], combinator: "and", id: "root")
        { "id" => id.to_s, "type" => "group", "combinator" => combinator.to_s, "rules" => rules.map { normalize(_1) } }
      end

      # One rule. Its id is given, never generated, so a page renders the
      # same markup every time.
      def rule(id:, path:, operator:, value: nil, negated: false)
        node = { "id" => id.to_s, "type" => "rule", "path" => Array(path).map(&:to_s),
                 "operator" => operator.to_s, "value" => value }
        node["negated"] = true if negated
        node
      end

      # A nested group, joined by and unless combinator: says or.
      def group(id:, combinator: "and", rules: [])
        { "id" => id.to_s, "type" => "group", "combinator" => combinator.to_s, "rules" => rules.map { normalize(_1) } }
      end

      # A query from its JSON (the hidden input's value) or a hash with
      # symbol keys; anything else is an empty query.
      def parse(json)
        data = json.is_a?(String) ? JSON.parse(json) : json
        data.is_a?(Hash) ? normalize(data) : query
      rescue JSON::ParserError
        query
      end

      # A node with string keys and its rules normalised the same way.
      def normalize(node)
        node = node.to_h.deep_stringify_keys
        return node unless node["type"] == "group" || node.key?("rules")

        node.merge("type" => "group", "combinator" => (node["combinator"] || "and").to_s,
                   "rules" => Array(node["rules"]).map { normalize(_1) })
      end

      def rule?(node) = node["type"] == "rule"
      def group?(node) = node["type"] == "group"

      # Every rule, at any depth, in order.
      def rules(node)
        return [ node ] if rule?(node)

        node["rules"].flat_map { rules(_1) }
      end

      # How many rules the query holds, at any depth.
      def count(node) = rules(normalize(node)).size

      def empty?(node) = count(node).zero?

      # Whether a rule has a condition yet.
      def complete?(rule) = rule["operator"].to_s != ""

      # The rules as conditions ({ path:, field:, operator:, values:,
      # negated: }), value always a list. Lossy: the groups are dropped, so
      # only a query whose groups share the root's combinator reads back
      # true. A rule without a condition is left out.
      def conditions(query)
        rules(normalize(query)).select { complete?(_1) }.map do |rule|
          { path: rule["path"], field: rule["path"].first, operator: rule["operator"],
            values: list(rule["value"]), negated: rule["negated"] ? true : false }
        end
      end

      # Whether a record passes the query: groups by their combinator,
      # rules by their operator, a negated rule turned round.
      def match?(record, query, read: nil)
        visit(record, normalize(query), read)
      end

      def visit(record, node, read)
        if group?(node)
          return true if node["rules"].empty?

          tests = node["rules"].map { |child| -> { visit(record, child, read) } }
          return node["combinator"] == "or" ? tests.any?(&:call) : tests.all?(&:call)
        end
        return true if incomplete?(node["operator"], node["value"])

        test = TESTS[node["operator"].to_s]
        return true unless test

        actual = read ? read.call(record, node["path"]) : dig(record, node["path"])
        result = test.call(actual, node["value"])
        node["negated"] ? !result : result
      end

      # Nothing to test yet: no operator, no value, an empty list, a range
      # missing a bound. empty and not_empty need no value.
      def incomplete?(operator, value)
        return true if operator.to_s == ""
        return false if %w[empty not_empty].include?(operator.to_s)
        return true if value.nil? || value == ""
        return false unless value.is_a?(Array)

        value.empty? || value.any? { _1.nil? || _1 == "" }
      end

      # A path walked into a record, one segment at a time.
      def dig(record, path)
        Array(path).reduce(record) do |value, key|
          if value.is_a?(Hash) then value.key?(key) ? value[key] : value[key.to_sym]
          elsif value.respond_to?(key) then value.public_send(key)
          end
        end
      end

      def list(value)
        return [] if value.nil?

        value.is_a?(Array) ? value : [ value ]
      end

      def text(value) = value.to_s.downcase

      def number(value) = Float(value, exception: false)

      def between?(actual, value)
        from, to = list(value).map { number(_1) }
        figure = number(actual)
        return false unless figure && from && to

        figure.between?(from, to)
      end

      def compare(actual, value)
        left = number(actual)
        right = number(value)
        return false unless left && right

        yield left, right
      end

      def blank_value?(value) = value.nil? || value == "" || (value.is_a?(Array) && value.empty?)

      # One test per operator of the catalog.
      TESTS = {
        "contains" => ->(actual, value) { text(actual).include?(text(value)) },
        "not_contains" => ->(actual, value) { !text(actual).include?(text(value)) },
        "starts_with" => ->(actual, value) { text(actual).start_with?(text(value)) },
        "ends_with" => ->(actual, value) { text(actual).end_with?(text(value)) },
        "is" => ->(actual, value) { actual.to_s == value.to_s },
        "is_not" => ->(actual, value) { actual.to_s != value.to_s },
        "is_any_of" => ->(actual, value) { list(value).map(&:to_s).include?(actual.to_s) },
        "is_none_of" => ->(actual, value) { !list(value).map(&:to_s).include?(actual.to_s) },
        "has_any_of" => ->(actual, value) { list(actual).map(&:to_s).intersect?(list(value).map(&:to_s)) },
        "has_all_of" => ->(actual, value) { (list(value).map(&:to_s) - list(actual).map(&:to_s)).empty? },
        "has_none_of" => ->(actual, value) { !list(actual).map(&:to_s).intersect?(list(value).map(&:to_s)) },
        "eq" => ->(actual, value) { compare(actual, value) { _1 == _2 } },
        "neq" => ->(actual, value) { !compare(actual, value) { _1 == _2 } },
        "gt" => ->(actual, value) { compare(actual, value) { _1 > _2 } },
        "gte" => ->(actual, value) { compare(actual, value) { _1 >= _2 } },
        "lt" => ->(actual, value) { compare(actual, value) { _1 < _2 } },
        "lte" => ->(actual, value) { compare(actual, value) { _1 <= _2 } },
        "between" => ->(actual, value) { between?(actual, value) },
        "not_between" => ->(actual, value) { !between?(actual, value) },
        "empty" => ->(actual, _value) { blank_value?(actual) },
        "not_empty" => ->(actual, _value) { !blank_value?(actual) }
      }.freeze

      # How the expression reads each operator.
      EXPRESSION_WORDS = {
        "contains" => "contains", "not_contains" => "does not contain", "starts_with" => "starts with",
        "ends_with" => "ends with", "is" => "is", "is_not" => "is not", "empty" => "is empty",
        "not_empty" => "is not empty", "eq" => "=", "neq" => "!=", "gt" => ">", "gte" => ">=", "lt" => "<",
        "lte" => "<=", "between" => "between", "not_between" => "not between", "is_any_of" => "is any of",
        "is_none_of" => "is none of", "has_any_of" => "has any of", "has_all_of" => "has all of",
        "has_none_of" => "has none of"
      }.freeze

      # The query as one line of text, nested groups in brackets, each rule
      # named by its field's column: (or its dotted path): "state is any of
      # ('active') AND (amount >= 25000 OR seats >= 500)". The root is not
      # bracketed. "everything" when the query holds nothing.
      def expression(query, columns: {})
        text = describe(normalize(query), columns.transform_keys(&:to_s), 0)
        text.empty? ? "everything" : text
      end

      def describe(node, columns, depth)
        return describe_rule(node, columns) if rule?(node)

        inner = node["rules"].map { describe(_1, columns, depth + 1) }.reject(&:empty?)
        return "" if inner.empty?

        joined = inner.join(" #{node["combinator"].upcase} ")
        depth.zero? ? joined : "(#{joined})"
      end

      def describe_rule(rule, columns)
        key = rule["path"].join(".")
        column = columns[key] || key
        return "#{column} ..." unless complete?(rule)

        word = EXPRESSION_WORDS[rule["operator"]] || rule["operator"]
        value = rule["value"]
        values = list(value)
        text = if value.nil? then "#{column} #{word}"
        elsif %w[between not_between].include?(rule["operator"])
                 "#{column} #{word} #{literal(values[0])} and #{literal(values[1])}"
        elsif values.size > 1 then "#{column} #{word} (#{values.map { literal(_1) }.join(", ")})"
        else "#{column} #{word} #{literal(values[0])}"
        end
        rule["negated"] ? "NOT (#{text})" : text
      end

      def literal(value)
        value.is_a?(Numeric) || value == true || value == false ? value.to_s : "'#{value}'"
      end
    end
  end
end
