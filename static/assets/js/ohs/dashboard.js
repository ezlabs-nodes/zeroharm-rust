/* ZeroHarm OHS Module (k3.zeroharm.*) — Synced Dashboard Scripts */
(function () {
  function initTableFilter() {
    var inputs = document.querySelectorAll("[data-table-filter]");
    inputs.forEach(function (input) {
      var targetId = input.getAttribute("data-table-filter");
      var table = targetId ? document.getElementById(targetId) : null;
      if (!table) return;
      input.addEventListener("input", function () {
        var q = (input.value || "").trim().toLowerCase();
        var rows = table.querySelectorAll("tbody tr");
        rows.forEach(function (row) {
          var text = (row.textContent || "").toLowerCase();
          row.style.display = !q || text.indexOf(q) !== -1 ? "" : "none";
        });
      });
    });
  }

  function initSubmitGuard() {
    document.addEventListener("submit", function (e) {
      var form = e.target;
      if (!form || form.tagName !== "FORM") return;
      var btn = form.querySelector('button[type="submit"]');
      if (btn && !btn.disabled) {
        btn.setAttribute("aria-busy", "true");
      }
    });
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", function () {
      initTableFilter();
      initSubmitGuard();
    });
  } else {
    initTableFilter();
    initSubmitGuard();
  }
})();
