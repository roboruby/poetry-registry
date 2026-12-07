# frozen_string_literal: true

# The words fall, as the original's do. poetry_word_rotate turns down here:
# the words waiting sit 50 px above, faded. With motion on, the first word
# drops in at once on load; at a turn the word leaving carries
# data-ending-style and drops 50 px out of sight in a quarter second while
# the next waits above, then the next drops in over the following quarter
# second, and the leaving state goes once its transition has run. The proof
# runs with motion reduced, where the first word stays still, so the steps
# turn motion on for the page (data-motion="full", the switch poetry-motion
# reads), put a fresh copy of the first heading's words in place so the
# controller connects again, and read each word's offset and opacity every
# frame through the first turn.
rotate = '[data-slot="magicui-word-rotate"] [data-slot="word-rotate"]'
# A word of the first heading as [opacity, vertical offset in px].
offset = lambda do |nth|
  js(<<~JS)
    (() => {
      const word = document.querySelector('#{rotate}').querySelectorAll('[data-slot="word-rotate-word"]')[#{nth}];
      const style = getComputedStyle(word);
      return [Number(style.opacity), parseFloat(style.translate.split(" ")[1] || "0") || 0];
    })()
  JS
end

expect("the words turn down") { attr(rotate, "data-direction") == "down" }
expect("the first word shows in place") { offset.call(0) == [ 1, 0 ] }
expect("the next waits 50 px above, hidden") { offset.call(1) == [ 0, -50 ] }

# The pointer rests off the first heading, which a hover would pause.
hover text: "Slower, longer words"
js(<<~JS)
  (() => {
    document.documentElement.dataset.motion = "full";
    const rotate = document.querySelector('#{rotate}');
    const copy = rotate.cloneNode(true);
    const words = Array.from(copy.querySelectorAll('[data-slot="word-rotate-word"]'));
    const state = (word) => {
      const style = getComputedStyle(word);
      return [word.hasAttribute("data-active"), word.hasAttribute("data-ending-style"), Number(style.opacity),
              parseFloat(style.translate.split(" ")[1] || "0") || 0];
    };
    const started = performance.now();
    window.wordReadings = [];
    const frame = () => {
      const now = performance.now() - started;
      window.wordReadings.push([now, ...words.slice(0, 2).map(state)]);
      if (now < 3400) requestAnimationFrame(frame);
    };
    rotate.replaceWith(copy);
    requestAnimationFrame(frame);
    return true;
  })()
JS
wait 3.6
readings = js("window.wordReadings")
turn = readings.find { |_, _, arriving| arriving[0] }&.first
between = ->(from, to) { readings.select { |time, *| time.between?(from, to) } }
after_turn = ->(from, to) { turn ? between.call(turn + from, turn + to) : [] }
rests = ->(word) { word[3].abs < 0.5 && word[2] > 0.99 }

note("the turn, ms after the words were put back", turn&.round)
expect("on load the first word drops in from above at once") do
  between.call(0, 200).any? { |_, word, _| word[3].between?(-49, -1) && word[2].between?(0.02, 0.98) }
end
expect("and rests in place by 0.3 s") { between.call(320, 2300).then { |held| held.any? && held.all? { |_, word, _| rests.call(word) } } }
expect("the next word turns at 2.5 s") { turn&.between?(2_400, 2_750) }
expect("the word leaving carries data-ending-style as it goes") { after_turn.call(0, 300).then { |held| held.any? && held.all? { |_, word, _| word[1] && !word[0] } } }
expect("it drops out below as it fades") do
  after_turn.call(80, 170).any? { |_, word, _| word[3].between?(5, 49) && word[2].between?(0.02, 0.95) } &&
    after_turn.call(270, 330).all? { |_, word, _| word[3] >= 49 && word[2] <= 0.02 }
end
expect("the next waits 50 px above, hidden, while it goes") do
  after_turn.call(0, 200).then { |held| held.any? && held.all? { |_, _, arriving| arriving[3] <= -49 && arriving[2] <= 0.02 } }
end
expect("then drops in from above") do
  after_turn.call(290, 460).any? { |_, _, arriving| arriving[3].between?(-45, -1) } &&
    after_turn.call(560, 900).then { |held| held.any? && held.all? { |_, _, arriving| rests.call(arriving) } }
end
expect("the leaving state goes once its transition has run") do
  after_turn.call(500, 900).then { |held| held.any? && held.none? { |_, word, _| word[1] } }
end
