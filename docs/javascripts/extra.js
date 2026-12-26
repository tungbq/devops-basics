/* Show the live GitHub star count on the home page. The HTML already carries a
   rounded fallback, so nothing moves if the request fails or is rate limited. */
(function () {
  "use strict";

  fetch("https://api.github.com/repos/tungbq/devops-basics", {
    headers: { Accept: "application/vnd.github.v3+json" },
  })
    .then(function (response) { return response.json(); })
    .then(function (data) {
      var count = data.stargazers_count;
      if (!count) return;
      var text = count >= 1000 ? (count / 1000).toFixed(1).replace(/\.0$/, "") + "k" : String(count);
      ["gh-stars", "hero-stars"].forEach(function (id) {
        var element = document.getElementById(id);
        if (element) element.textContent = text;
      });
    })
    .catch(function () {});
})();
