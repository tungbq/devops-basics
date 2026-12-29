/* Remember which steps of the learning path are done. The list stays in this
   browser and is not sent anywhere. Without JavaScript, all links still work. */
(function () {
  "use strict";

  var KEY = "devops-basics-path";
  var LAST = 8;

  function read() {
    try { return JSON.parse(localStorage.getItem(KEY)) || []; } catch (error) { return []; }
  }

  function write(done) {
    try { localStorage.setItem(KEY, JSON.stringify(done)); } catch (error) { /* private window */ }
  }

  function show() {
    var done = read();
    document.querySelectorAll("[data-step]").forEach(function (item) {
      var isDone = done.indexOf(item.dataset.step) !== -1;
      item.classList.toggle("is-done", isDone);
      var note = item.querySelector(".path-note");
      if (isDone && !note) {
        note = document.createElement("span");
        note.className = "path-note";
        note.textContent = " (done)";
        item.querySelector("a").appendChild(note);
      } else if (!isDone && note) {
        note.remove();
      }
    });

    var button = document.querySelector("[data-done]");
    if (button) {
      var step = button.dataset.done;
      var marked = done.indexOf(step) !== -1;
      button.hidden = false;
      button.setAttribute("aria-pressed", String(marked));
      button.textContent = marked ? "Step " + step + " is done" : "Mark step " + step + " as done";
    }

    var progress = document.querySelector("[data-progress]");
    var start = document.querySelector("[data-continue]");
    if (progress && done.length) {
      progress.textContent = done.length === LAST
        ? "You finished all " + LAST + " steps. The labs are next."
        : "You finished " + done.length + " of " + LAST + " steps.";
    }
    if (start && done.length && done.length < LAST) {
      var next = document.querySelector("[data-step]:not(.is-done) a");
      start.href = next.href;
      start.textContent = "Continue with step " + next.parentElement.dataset.step;
    }
  }

  document.addEventListener("click", function (event) {
    var button = event.target.closest("[data-done]");
    if (!button) return;
    var step = button.dataset.done;
    var done = read();
    write(done.indexOf(step) === -1 ? done.concat(step) : done.filter(function (other) { return other !== step; }));
    show();
  });

  show();
})();
