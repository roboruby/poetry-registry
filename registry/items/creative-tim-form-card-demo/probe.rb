# frozen_string_literal: true

# The demo has no server to post to: hold the submit back and count it.
js(%{(() => {
  window.signUps = 0;
  document.addEventListener("submit", (event) => { event.preventDefault(); window.signUps += 1; }, true);
})()})

expect("three labelled fields are on the page") { count("#demo form label") == 3 }
click text: "Sign Up"
expect("Sign Up submits the form once") { js("window.signUps") == 1 }
expect("the form holds the three named fields") do
  js(%{Array.from(new FormData(document.querySelector("#demo form")).keys()).filter((key) => key.startsWith("user[")).join(",")}) == "user[name],user[email],user[password]"
end
