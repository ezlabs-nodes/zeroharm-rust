(function () {
  window.zhFilterEcosystem = function (group, btn) {
    document.querySelectorAll(".eco-tab").forEach(function (el) {
      el.classList.remove("active");
    });
    if (btn) btn.classList.add("active");

    var q = (document.getElementById("eco-search")?.value || "").trim().toLowerCase();
    var visible = 0;
    document.querySelectorAll(".eco-card").forEach(function (card) {
      var cat = card.getAttribute("data-group") || "core";
      var text = (card.textContent || "").toLowerCase();
      var matchGroup = group === "all" || cat === group;
      var matchText = !q || text.indexOf(q) !== -1;
      var show = matchGroup && matchText;
      card.style.display = show ? "flex" : "none";
      if (show) visible++;
    });
    var counter = document.getElementById("eco-count");
    if (counter) counter.textContent = "Showing " + visible + " systems";
  };
})();
