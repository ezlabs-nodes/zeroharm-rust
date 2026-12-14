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

  window.ohsToggleSubmenu = function (name) {
    var group = document.querySelector('.ohs-acc-group[data-sub="' + name + '"]');
    if (!group) return;
    group.classList.toggle("open");
  };

  window.ohsOpenSubmenu = function (name) {
    var sb = document.getElementById("ohsSidebar");
    if (sb && sb.classList.contains("collapsed")) {
      sb.classList.remove("collapsed");
      try { localStorage.setItem("ohs_sidebar_collapsed", "0"); } catch (_) {}
    }
    window.ohsSwitchSidebarTab("menu");
    document.querySelectorAll(".ohs-acc-group").forEach(function (g) {
      g.classList.toggle("open", g.getAttribute("data-sub") === name);
    });
  };

  window.ohsOpenNewHazard = function () {
    var modal = document.getElementById("newHazardModal");
    if (modal) modal.classList.add("open");
  };

  window.ohsFilterFeed = function (kind, btn) {
    document.querySelectorAll(".ohs-feed-tab").forEach(function (t) { t.classList.remove("active"); });
    if (btn) btn.classList.add("active");
    document.querySelectorAll(".ohs-feed-row[data-feed-kind]").forEach(function (row) {
      var rk = row.getAttribute("data-feed-kind");
      row.style.display = (kind === "all" || rk === kind) ? "flex" : "none";
    });
  };

  window.ohsCloseModal = function (id) {
    var el = document.getElementById(id);
    if (el) el.classList.remove("open");
  };

  window.ohsOpenEditHazard = function (btn) {
    var modal = document.getElementById("editHazardModal");
    var form = document.getElementById("editHazardForm");
    if (!modal || !form || !btn) return;
    form.action = "/ohs/hazards/" + btn.getAttribute("data-id") + "/update";
    document.getElementById("eh_title").value = btn.getAttribute("data-title") || "";
    document.getElementById("eh_location").value = btn.getAttribute("data-location") || "";
    document.getElementById("eh_category").value = btn.getAttribute("data-category") || "Unsafe Condition";
    document.getElementById("eh_risk_level").value = btn.getAttribute("data-risk") || "Medium";
    document.getElementById("eh_status").value = btn.getAttribute("data-status") || "Open";
    modal.classList.add("open");
  };

  window.ohsOpenEditPermit = function (btn) {
    var modal = document.getElementById("editPermitModal");
    var form = document.getElementById("editPermitForm");
    if (!modal || !form || !btn) return;
    form.action = "/ohs/permits/" + btn.getAttribute("data-id") + "/update";
    document.getElementById("ep_work_type").value = btn.getAttribute("data-work-type") || "Hot Work";
    document.getElementById("ep_work_description").value = btn.getAttribute("data-desc") || "";
    document.getElementById("ep_location").value = btn.getAttribute("data-location") || "";
    document.getElementById("ep_contractor_name").value = btn.getAttribute("data-contractor") || "";
    document.getElementById("ep_working_shift").value = btn.getAttribute("data-shift") || "Day Shift";
    document.getElementById("ep_risk_level").value = btn.getAttribute("data-risk") || "Medium";
    document.getElementById("ep_supervisor_owner").value = btn.getAttribute("data-supervisor") || "";
    modal.classList.add("open");
  };

  function initGlobalSearch() {
    var input = document.getElementById("ohsGlobalSearch");
    var box = document.getElementById("ohsSearchDropdown");
    if (!input || !box) return;
    var timer = null;
    input.addEventListener("input", function () {
      clearTimeout(timer);
      var q = (input.value || "").trim();
      if (q.length < 2) {
        box.classList.remove("open");
        box.innerHTML = "";
        return;
      }
      timer = setTimeout(function () {
        fetch("/api/v1/ohs/search?q=" + encodeURIComponent(q))
          .then(function (r) { return r.ok ? r.json() : null; })
          .then(function (data) {
            if (!data || !data.results || !data.results.length) {
              box.innerHTML = "<div style='padding:10px;font-size:12px;color:var(--muted);'>Tidak ada hasil untuk '" + q.replace(/</g, "&lt;") + "'</div>";
              box.classList.add("open");
              return;
            }
            box.innerHTML = data.results.map(function (h) {
              return "<a class='ohs-search-hit' href='" + h.url + "'><div style='display:flex;justify-content:space-between;gap:8px;'><strong style='font-size:12.5px;'>" + (h.title || "").replace(/</g, "&lt;") + "</strong><span class='badge badge-neutral mono' style='font-size:10px;'>" + h.kind + "</span></div><div style='font-size:11px;color:var(--muted);'>" + (h.code || "") + " · " + (h.subtitle || "").replace(/</g, "&lt;") + "</div></a>";
            }).join("");
            box.classList.add("open");
          })
          .catch(function () {});
      }, 220);
    });
    document.addEventListener("click", function (e) {
      if (!box.contains(e.target) && e.target !== input) box.classList.remove("open");
    });
  }

  function boot() {
    restoreSidebarState();
    syncActiveNav();
    startLiveClock();
    initTableFilter();
    initGlobalSearch();
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", boot);
  } else {
    boot();
  }
})();
