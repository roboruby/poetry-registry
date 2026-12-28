# frozen_string_literal: true

# script/motion_rules.rb: an item's motion follows the page's data-motion
# before the system's setting, in its stylesheet, its classes and its
# scripts. Plain Ruby, with no host to start:
#
#   ruby test/script/motion_rules_test.rb
require "minitest/autorun"
require_relative "../../script/motion_rules"

class MotionRulesTest < Minitest::Test
  STILL = <<~CSS
    @media (prefers-reduced-motion: reduce) {
      :where(:root:not([data-motion="full"])) {
        .one { animation: none; }
      }
    }
    :where(:root[data-motion="reduce"]) {
      .one { animation: none; }
    }
  CSS
  MOVES = <<~CSS
    @media (prefers-reduced-motion: no-preference) {
      :where(:root:not([data-motion="reduce"])) {
        .one { animation: turn 1s; }
      }
    }
    :where(:root[data-motion="full"]) {
      .one { animation: turn 1s; }
    }
  CSS

  def css(text) = MotionRules.problems(css: text, files: {})
  def file(name, text) = MotionRules.problems(css: nil, files: { name => text })

  def test_a_stylesheet_that_asks_the_page_first_is_right_both_ways
    assert_empty css(STILL)
    assert_empty css(MOVES)
    assert_empty css(STILL + MOVES)
    assert_empty css(nil), "an item with no stylesheet"
    assert_empty css(".one { transition: opacity 1s; }"), "one that asks nothing"
  end

  def test_the_page_can_be_named_in_the_selector_itself_and_without_quotes
    assert_empty css(<<~CSS)
      @media (prefers-reduced-motion:reduce){:root:not([data-motion=full]) .one{animation:none}}
      :root[data-motion=reduce] .one{animation:none}
    CSS
  end

  def test_a_query_beside_another_one_is_read_too
    said = css("@media (pointer: coarse) and (prefers-reduced-motion: no-preference) { .one { animation: turn 1s; } }")

    assert_equal 1, said.size
    assert_includes said.first, "@media (pointer: coarse) and (prefers-reduced-motion: no-preference)"
  end

  def test_a_query_that_asks_the_system_alone_says_both_things_to_add
    said = css("@media (prefers-reduced-motion: reduce) { .one { animation: none; } }").first

    assert_includes said, 'leave out :root:not([data-motion="full"]) inside it'
    assert_includes said, 'give the same rules to :root[data-motion="reduce"] beside it'
  end

  def test_half_of_it_is_named_by_what_it_lacks
    inside, beside = STILL.split(/(?<=^\}\n)/, 2)
    alone = css(inside).first
    bare = css("@media (prefers-reduced-motion: reduce) {\n  .one { animation: none; }\n}\n#{beside}").first

    assert_includes alone, "beside it"
    refute_includes alone, "leave out"
    assert_includes bare, "leave out"
    refute_includes bare, "beside it"
  end

  def test_the_page_named_the_wrong_way_round_is_no_answer
    said = css(STILL.gsub('"full"', '"FULL"').gsub('"reduce"', '"full"').gsub('"FULL"', '"reduce"'))

    assert_equal 1, said.size, "a still rule left out of the still page, and given to the moving one"
  end

  def test_each_query_answers_for_itself
    assert_equal 1, css(STILL + "@media (prefers-reduced-motion: no-preference) { .two { animation: turn 1s; } }").size,
                 "one query asked right does not speak for another"
  end

  def test_what_the_page_says_in_a_comment_is_no_rule
    said = css("/* :root:not([data-motion=\"full\"]) and :root[data-motion=\"reduce\"] */\n" \
               "@media (prefers-reduced-motion: reduce) { .one { animation: none; } }")

    assert_equal 1, said.size
    assert_empty css("/* @media (prefers-reduced-motion: reduce) { .one { animation: none; } } */")
  end

  def test_a_query_written_as_not_or_with_no_value_is_asked_to_say_which
    assert_includes css("@media not (prefers-reduced-motion: reduce) { .one { animation: turn 1s; } }").first, "ask for reduce or for no-preference"
    assert_includes css("@media (prefers-reduced-motion) { .one { animation: none; } }").first, "ask for reduce or for no-preference"
  end

  def test_the_classes_that_read_the_system_alone_are_refused_wherever_they_stand
    assert_equal [ "its demo: motion-reduce: follows the system's setting and not the page's; use motion-off:" ],
                 file("its demo", '<div class="motion-reduce:hidden md:motion-reduce:flex">')
    assert_includes file("style.rb", 'base "animate-spin group-hover:motion-safe:[scale:2]"').first, "use motion-on:"
    assert_equal 2, file("style.rb", 'base "motion-safe:animate-spin motion-reduce:-translate-x-2"').size
  end

  def test_the_classes_that_read_the_page_and_words_like_them_are_not
    assert_empty file("style.rb", 'base "motion-off:hidden motion-on:animate-spin"')
    assert_empty file("its demo", "<p>What motion-reduce: does, said in words.</p>")
    assert_empty file("its demo", '<div data-no-motion-reduce:x="1">')
  end

  def test_a_script_that_asks_the_system_alone_is_refused
    asks = 'if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return'

    assert_includes file("one_controller.js", asks).first, "never reads the page's data-motion"
    assert_equal 1, file("popup.js", "const CSS = `@media (prefers-reduced-motion:reduce){.one{animation:none}}`").size,
                 "a stylesheet a script writes"
    assert_equal 1, file("one_controller.js", "// data-motion on <html> decides\n#{asks}").size, "the page in a comment"
    assert_equal 1, file("one_controller.js", "/* prefersReducedMotion() */\nconst prefersReducedMotion = 1\n#{asks}").size,
                 "a name of its own"
  end

  def test_a_script_that_reads_the_page_as_well_is_right
    asks = 'window.matchMedia("(prefers-reduced-motion: reduce)").matches'

    assert_empty file("one_controller.js", "const setting = document.documentElement.dataset.motion\nreturn setting === \"reduce\" || #{asks}")
    assert_empty file("one_controller.js", "import { prefersReducedMotion } from \"@poetry/motion/policy\"\nconst QUERY = \"(prefers-reduced-motion: reduce)\"")
    assert_empty file("popup.js", "const CSS = `@media (prefers-reduced-motion:reduce){:root:not([data-motion=\"full\"]) .one{animation:none}}`")
    assert_empty file("one_controller.js", "// the original asks (prefers-reduced-motion: reduce)\nexport default 1")
    assert_empty file("one_controller.js", "export default 1")
  end

  def test_only_a_script_is_read_as_one
    assert_empty file("its demo", "<p>Honors prefers-reduced-motion.</p>")
    assert_empty file("component.rb", "# prefers-reduced-motion stills it")
  end
end
