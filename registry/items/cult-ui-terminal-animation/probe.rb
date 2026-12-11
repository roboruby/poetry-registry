# frozen_string_literal: true

# The terminal's four tabs. Motion reduced: build is shown finished, a
# click or an arrow key shows another tab finished at once, Refresh goes
# back to build. Motion on: Refresh types build's command a character at a
# time after 300 ms, shows the output after the command, each line in
# order after its delay, then the prompt, and the window rises again; a
# click on deploy plays deploy; a click on the tab shown plays nothing.
root = "#terminal-animation"
refresh = '[command="--refresh"][commandfor="terminal-animation"]'
slot = ->(name) { %([data-slot="cult-ui-terminal-animation-#{name}"]) }
panel = %(#{root} [data-slot="tabs-content"]:not([hidden]))
# What the shown tab holds: its tab, the typed command, the lines shown and the rest.
look = lambda do
  js(<<~JS)
    (() => {
      const panel = document.querySelector(#{panel.to_json});
      const tab = document.querySelector(`#{root} [data-slot="tabs-trigger"][aria-controls="${panel.id}"]`);
      const output = panel.querySelector(#{slot.("output").to_json});
      const lines = Array.from(panel.querySelectorAll(#{slot.("line").to_json}));
      return {
        tab: tab.textContent.trim(), selected: tab.getAttribute("aria-selected"),
        typed: panel.querySelector(#{slot.("typed").to_json}).textContent,
        command: panel.querySelector(#{slot.("reader").to_json}).textContent,
        cursor: !panel.querySelector(#{"#{slot.("command")} #{slot.("cursor")}".to_json}).hidden,
        output: !output.hidden,
        shown: output.hidden ? "" : lines.map((line) => (line.hidden ? "0" : "1")).join(""),
        lines: lines.length,
        prompt: !panel.querySelector(#{slot.("prompt").to_json}).hidden
      };
    })()
  JS
end
finished = lambda do |label, command|
  now = look.call
  now["tab"] == label && now["selected"] == "true" && now["typed"] == command && now["command"] == command &&
    !now["cursor"] && now["output"] && now["shown"] == "1" * now["lines"] && now["prompt"]
end
# Waits for a state that comes later, up to a deadline.
within = lambda do |seconds, &check|
  deadline = Time.now + seconds
  until check.call
    return false if Time.now > deadline

    sleep 0.05
  end
  true
end

expect("build is shown at load, finished: its command, its 12 lines and the prompt") do
  finished.call("build", "npm run build") && look.call["lines"] == 12
end
expect("the output is a polite log") { attr("#{panel} #{slot.("output")}", "role") == "log" && attr("#{panel} #{slot.("output")}", "aria-live") == "polite" }
expect("the screen reader's copy of the command is whole, the typed one hidden from it") do
  attr("#{panel} #{slot.("typed")}", "aria-hidden") == "true" && text("#{panel} #{slot.("reader")}") == "npm run build"
end
expect("a line takes its own colour, a blank one the muted") do
  js(<<~JS)
    (() => {
      const colour = (value) => {
        const swatch = document.createElement("span");
        swatch.style.color = value;
        document.querySelector(#{root.to_json}).append(swatch);
        const answer = getComputedStyle(swatch).color;
        swatch.remove();
        return answer;
      };
      const texts = document.querySelectorAll(#{"#{panel} #{slot.("line-text")}".to_json});
      return getComputedStyle(texts[4]).color === colour("#6FF7CC") &&
        getComputedStyle(texts[0]).color === colour("var(--muted-foreground)");
    })()
  JS
end
expect("the root wears the dark scheme in the light one") do
  js(%(document.querySelector(#{root.to_json}).classList.contains("dark") && !document.documentElement.classList.contains("dark")))
end

click text: "deploy"
expect("a click on deploy shows it finished at once, motion reduced") { finished.call("deploy", "vercel deploy --prod") }
focus %(#{root} [data-slot="tabs-trigger"][aria-selected="true"])
press "ArrowRight"
expect("ArrowRight moves on to test and shows it") { within.call(1) { finished.call("test", "npm test") } }
expect("and test has the focus") { active.include?("test") }
press "Home"
expect("Home goes back to install") { within.call(1) { finished.call("install", "npm install") } }
click refresh
expect("Refresh goes back to build, finished") { within.call(1) { finished.call("build", "npm run build") } }

# Motion on. A recorder keeps every state the shown tab passes through.
js(<<~JS)
  (() => {
    document.documentElement.dataset.motion = "full";
    const root = document.querySelector(#{root.to_json});
    window.terminalProbe = { log: [], start: 0 };
    const look = () => {
      const panel = document.querySelector(#{panel.to_json});
      const output = panel.querySelector(#{slot.("output").to_json});
      const lines = Array.from(panel.querySelectorAll(#{slot.("line").to_json}));
      return {
        t: Math.round(performance.now() - window.terminalProbe.start),
        tab: panel.dataset.value,
        typed: panel.querySelector(#{slot.("typed").to_json}).textContent,
        cursor: !panel.querySelector(#{"#{slot.("command")} #{slot.("cursor")}".to_json}).hidden,
        shown: output.hidden ? null : lines.map((line) => (line.hidden ? "0" : "1")).join(""),
        prompt: !panel.querySelector(#{slot.("prompt").to_json}).hidden
      };
    };
    document.addEventListener("click", () => { window.terminalProbe.start = performance.now(); window.terminalProbe.log = []; }, true);
    new MutationObserver(() => window.terminalProbe.log.push(look()))
      .observe(root, { subtree: true, childList: true, characterData: true, attributes: true, attributeFilter: ["hidden"] });
    return true;
  })()
JS

click refresh
expect("Refresh replays build to its prompt within 5 s") { within.call(5) { look.call["prompt"] && look.call["typed"] == "npm run build" } }
replay = js("window.terminalProbe.log")
note("states after Refresh", replay.size)
typed = replay.map { _1["typed"] }.chunk_while { _1 == _2 }.map(&:first)
note("the command as typed", typed)
expect("the command starts empty under the cursor, the output hidden") do
  first = replay.first
  first && first["typed"] == "" && first["cursor"] && first["shown"].nil? && !first["prompt"]
end
expect("it is typed one character at a time to the whole command") do
  typed == (0.."npm run build".size).map { "npm run build"[0, _1] }
end
first_letter = replay.find { _1["typed"] == "n" }
whole = replay.find { _1["typed"] == "npm run build" }
note("the first character and the whole command (ms)", [ first_letter&.dig("t"), whole&.dig("t") ])
expect("the first character comes after the 300 ms pause, the whole command after about 0.85 s") do
  first_letter && first_letter["t"] >= 280 && whole && whole["t"].between?(750, 2500)
end
expect("the cursor stays while the command is typed") { replay.select { _1["shown"].nil? }.all? { _1["cursor"] } }
shown = replay.filter_map { _1["shown"] }.uniq
note("the lines as they show", shown)
expect("the output appears with no line, then the lines show one by one, in order") do
  shown == (0..12).map { ("1" * _1).ljust(12, "0") }
end
output_at = replay.find { !_1["shown"].nil? }
expect("the output appears 250 ms after the command, the cursor gone") do
  output_at && !output_at["cursor"] && output_at["t"] - whole["t"] >= 250
end
prompt_at = replay.find { _1["prompt"] }
note("the prompt appears (ms)", prompt_at&.dig("t"))
expect("the prompt appears with the last line, at about 3.2 s") do
  prompt_at && prompt_at["shown"] == "1" * 12 && prompt_at["t"].between?(2900, 6000) &&
    replay.take_while { !_1["prompt"] }.none? { _1["shown"] == "1" * 12 }
end
expect("the window rose again from the click") do
  js(<<~JS)
    document.querySelector(#{slot.("window").to_json}).getAnimations().some((animation) =>
      animation.animationName === "community-cult-ui-terminal-animation-rise" && animation.startTime >= window.terminalProbe.start - 50)
  JS
end
expect("the prompt stays, its block blinking") do
  wait 0.8
  look.call["prompt"] && js(%(document.querySelector(#{"#{panel} #{slot.("prompt")} #{slot.("cursor")}".to_json}).getAnimations().length > 0))
end

click text: "build"
wait 0.5
expect("a click on the tab shown plays nothing") do
  js("window.terminalProbe.log").all? { _1["typed"] == "npm run build" && _1["shown"] == "1" * 12 } && finished.call("build", "npm run build")
end

click text: "deploy"
expect("a click on deploy plays deploy to its prompt within 6 s") { within.call(6) { look.call["prompt"] && look.call["tab"] == "deploy" } }
deploy = js("window.terminalProbe.log")
expect("deploy starts from an empty command and types its own") do
  deploy.first&.dig("typed") == "" && deploy.map { _1["typed"] }.uniq.last == "vercel deploy --prod"
end
expect("and shows its 12 lines in order") { deploy.filter_map { _1["shown"] }.uniq.last == "1" * 12 }

js("(() => { delete document.documentElement.dataset.motion; return true; })()")
