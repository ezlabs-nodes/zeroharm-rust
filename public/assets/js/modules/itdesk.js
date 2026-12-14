/* ZeroHarm IT Desk — Tab Navigation & Live Table Search */
(function () {
  window.itdSwitchTab = function (tabName) {
    var tabs = document.querySelectorAll(".itd-tab[data-itd-tab]");
    var panels = document.querySelectorAll(".itd-panel[data-itd-panel]");
    if (!tabs.length) return;
    var active = tabName || "dashboard";
    tabs.forEach(function (t) {
      t.classList.toggle("active", t.getAttribute("data-itd-tab") === active);
    });
    panels.forEach(function (p) {
      p.classList.toggle("active", p.getAttribute("data-itd-panel") === active);
    });
    if (window.history && window.history.replaceState) {
      var u = new URL(window.location.href);
      u.searchParams.set("tab", active);
      window.history.replaceState(null, "", u.toString());
    }
  };

  function boot() {
    var params = new URLSearchParams(window.location.search);
    var initial = params.get("tab") || "dashboard";
    window.itdSwitchTab(initial);

    var search = document.getElementById("itdTicketSearch");
    var tbl = document.getElementById("itdTicketTable");
    if (search && tbl) {
      search.addEventListener("input", function () {
        var q = (search.value || "").trim().toLowerCase();
        tbl.querySelectorAll("tbody tr").forEach(function (tr) {
          tr.style.display = !q || (tr.textContent || "").toLowerCase().indexOf(q) !== -1 ? "" : "none";
        });
      });
    }
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", boot);
  } else {
    boot();
  }
})();
