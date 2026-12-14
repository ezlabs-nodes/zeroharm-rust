/* ZeroHarm OHS Module (k3.zeroharm.localhost) — Dual-Rail Sidebar & Dashboard Scripts */
(function () {
  window.ohsToggleSidebar = function () {
    var sb = document.getElementById("ohsSidebar");
    if (!sb) return;
    sb.classList.toggle("collapsed");
    try {
      localStorage.setItem("ohs_sidebar_collapsed", sb.classList.contains("collapsed") ? "1" : "0");
    } catch (_) {}
  };

  window.ohsSwitchSidebarTab = function (tab) {
    var sb = document.getElementById("ohsSidebar");
    if (sb && sb.classList.contains("collapsed")) {
      sb.classList.remove("collapsed");
    }
    var paneMenu = document.getElementById("ohsPaneMenu");
    var paneSettings = document.getElementById("ohsPaneSettings");
    var btnMenu = document.getElementById("ohsTabMenu");
    var btnSettings = document.getElementById("ohsTabSettings");
    if (!paneMenu || !paneSettings) return;
    var isSettings = tab === "settings";
    paneMenu.style.display = isSettings ? "none" : "flex";
    paneSettings.style.display = isSettings ? "flex" : "none";
    if (btnMenu) btnMenu.classList.toggle("active", !isSettings);
    if (btnSettings) btnSettings.classList.toggle("active", isSettings);
  };

  function syncActiveNav() {
    var path = window.location.pathname.replace(/\/+$/, "") || "/";
    document.querySelectorAll("[data-nav-path]").forEach(function (el) {
      var target = (el.getAttribute("data-nav-path") || "").replace(/\/+$/, "");
      el.classList.toggle("active", target === path);
    });
  }

  function restoreSidebarState() {
    var sb = document.getElementById("ohsSidebar");
    if (!sb) return;
    try {
      if (localStorage.getItem("ohs_sidebar_collapsed") === "1") {
        sb.classList.add("collapsed");
      }
    } catch (_) {}
  }

  function startLiveClock() {
    var el = document.getElementById("ohsLiveClock");
    if (!el) return;
    function tick() {
      var now = new Date();
      var days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
      var months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
      var hh = String(now.getHours()).padStart(2, "0");
      var mm = String(now.getMinutes()).padStart(2, "0");
      el.textContent = days[now.getDay()] + ", " + now.getDate() + " " + months[now.getMonth()] + " " + now.getFullYear() + ", " + hh + ":" + mm;
    }
    tick();
    setInterval(tick, 30000);
  }

  function initTableFilter() {
    var inputs = document.querySelectorAll("[data-table-filter]");
    inputs.forEach(function (input) {
      var targetId = input.getAttribute("data-table-filter");
      var table = targetId ? document.getElementById(targetId) : null;
      if (!table) return;
      input.addEventListener("input", function () {
        var q = (input.value || "").trim().toLowerCase();
        table.querySelectorAll("tbody tr").forEach(function (row) {
          var text = (row.textContent || "").toLowerCase();
          row.style.display = !q || text.indexOf(q) !== -1 ? "" : "none";
        });
      });
    });
  }

  function boot() {
    restoreSidebarState();
    syncActiveNav();
    startLiveClock();
    initTableFilter();
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", boot);
  } else {
    boot();
  }
})();
