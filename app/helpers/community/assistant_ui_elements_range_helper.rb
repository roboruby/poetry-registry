# frozen_string_literal: true

module Community
  # Range normalization for the numbers the assistant-ui elements take.
  #
  # Elements are driven by a caller's state, so a count, index or share can
  # arrive negative, past the end of its collection, or NaN. Left raw, those
  # reach the HTML: a negative percentage is an invalid CSS width the browser
  # drops (leaving a bar at its natural full width), and a negative slice
  # length counts from the end instead of returning nothing.
  #
  # Singleton methods only, so Rails's `helper :all` adds no bare `take` or
  # `at` to views: call them qualified,
  # `Community::AssistantUiElementsRangeHelper.clamp(value, 0, 100)`.
  #
  # A nil or non-numeric argument (a String, true, a Complex) counts as NaN,
  # the way the original treats a number it cannot use: `clamp` maps it to
  # `min`, `take` returns nothing, `index_in` and `at` take the first item,
  # `pct` and `progress_of` return 0 (and 0 for a total that is not > 0).
  # Strings are never parsed. The bounds (`min`, `max`) are the element's
  # own numbers and are expected to be real.
  #
  # Adapted from @assistant-ui/elements-range (MIT, Copyright (c) 2026
  # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
  module AssistantUiElementsRangeHelper
    # Constrains `value` to `min..max`. NaN (or a non-number) is decided
    # first and maps to `min`. Otherwise inverted bounds let `max` win:
    # `clamp(3, 1, 0)` is 0, which lets a floor of one item still yield none.
    def self.clamp(value, min, max)
      return min unless number?(value)

      lower = value > min ? value : min
      lower < max ? lower : max
    end

    # The first `count` items, for a `count` that may be out of range.
    def self.take(items, count)
      items.first(floor(clamp(count, 0, items.length)))
    end

    # The position `index` names in `items`, for an `index` out of range.
    def self.index_in(items, index)
      floor(clamp(index, 0, [ 0, items.length - 1 ].max))
    end

    # The item at `index`, for an `index` that may be out of range; nil when
    # `items` is empty.
    def self.at(items, index)
      return nil if items.empty?

      items[index_in(items, index)]
    end

    # `value` as a share of `total`, a percentage in `0..100` (a Float),
    # or 0 for a total that is not > 0.
    def self.pct(value, total)
      return 0 unless positive?(total)

      clamp(number?(value) ? value.fdiv(total) * 100 : Float::NAN, 0, 100)
    end

    # A `0..100` share as it should be announced: rounded to one decimal
    # (half up, as JavaScript's Math.round), so `aria-valuenow` never carries
    # float error. A whole share comes back an Integer (33.3, but 50).
    def self.announced(share)
      return Float::NAN unless number?(share)
      return share.to_f unless share.to_f.finite?

      rounded = (share * 10 + 0.5).floor / 10r
      rounded.denominator == 1 ? rounded.to_i : rounded.to_f
    end

    # A count of completed items out of `total`, in `0..total`; 0 for a
    # total that is not > 0.
    def self.progress_of(index, total)
      return 0 unless positive?(total)

      floor(clamp(index, 0, total))
    end

    def self.number?(value)
      value.is_a?(Numeric) && value.real? && !(value.respond_to?(:nan?) && value.nan?)
    end

    def self.positive?(total)
      number?(total) && total.positive?
    end

    # Math.floor: an infinite bound passes through instead of raising.
    def self.floor(value)
      value.is_a?(Float) && value.infinite? ? value : value.floor
    end
    private_class_method :number?, :positive?, :floor
  end
end
