/* ZeroHarm Operations Suite — Subdomain & Section Focus Helper */
(function () {
  function focusOpsSection() {
    var hash = (window.location.hash || "").replace("#", "").toLowerCase();
    var params = new URLSearchParams(window.location.search);
    var mod = (params.get("module") || hash || "").toLowerCase();
    if (!mod) return;

    var tabs = document.querySelectorAll(".ops-module-tab[data-ops-mod]");
    tabs.forEach(function (tab) {
      tab.classList.toggle("active", tab.getAttribute("data-ops-mod") === mod);
    });

    var target = document.getElementById("ops-" + mod);
    if (target) {
      target.classList.add("ops-highlight");
      target.scrollIntoView({ behavior: "smooth", block: "start" });
    }
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", focusOpsSection);
  } else {
    focusOpsSection();
  }
  window.addEventListener("hashchange", focusOpsSection);
})();
