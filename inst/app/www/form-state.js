(function () {
  "use strict";
  Shiny.addCustomMessageHandler("submission-lock", function (locked) {
    document.querySelectorAll("input,select,textarea,button").forEach(function (element) {
      if (/^(event|visual|measured|structural)-/.test(element.id)) {
        element.disabled = locked;
        if (element.selectize) locked ? element.selectize.disable() : element.selectize.enable();
      }
    });
  });

  Shiny.addCustomMessageHandler("focus-shell-height", function (id) {
    const active = document.activeElement;
    if (active === document.body || active?.dataset?.shellHeightInput === id) {
      document.getElementById(id)?.focus();
    }
  });

  document.addEventListener("keydown", function (event) {
    if (event.key !== "Enter" || event.isComposing) return;
    const button = event.target.closest?.(".shell-entry-row")?.querySelector("[data-shell-height-input]");
    if (!button || event.target.id !== button.dataset.shellHeightInput) return;
    event.preventDefault();
    if (!event.repeat) button.click();
  });

  document.addEventListener("click", function (event) {
    const button = event.target.closest?.("[data-shell-height-input]");
    if (!button) return;
    const field = document.getElementById(button.dataset.shellHeightInput);
    // Flush Shiny's debounced height before its action-button handler runs.
    field.dispatchEvent(new Event("change", {bubbles: true}));
  }, true);
})();
