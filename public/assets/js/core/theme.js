(function () {
  function applyTheme(theme) {
    var isDark = theme === "dark";
    document.documentElement.setAttribute("data-theme", isDark ? "dark" : "light");
    if (document.body) {
      document.body.classList.toggle("dark-mode", isDark);
      document.body.classList.toggle("light-mode", !isDark);
    }
    try {
      localStorage.setItem("zh_theme", isDark ? "dark" : "light");
      localStorage.setItem("theme", isDark ? "dark" : "light");
    } catch (_) {}

    var btnDark = document.getElementById("theme-btn-dark");
    var btnLight = document.getElementById("theme-btn-light");
    if (btnDark && btnLight) {
      btnDark.classList.toggle("active", isDark);
      btnLight.classList.toggle("active", !isDark);
    }
    var pill = document.getElementById("themeTogglePill");
    if (pill) {
      pill.classList.toggle("is-dark", isDark);
      pill.setAttribute("aria-pressed", isDark ? "true" : "false");
    }
    document.dispatchEvent(new CustomEvent("themeChanged", { detail: { isDark: isDark } }));
  }

  function initialTheme() {
    try {
      var saved = localStorage.getItem("zh_theme") || localStorage.getItem("theme");
      if (saved === "dark" || saved === "light") return saved;
    } catch (_) {}
    return "light";
  }

  function syncActiveRailNav() {
    var path = window.location.pathname.replace(/\/+$/, "") || "/";
    var buttons = document.querySelectorAll(".icon-rail .rail-btn[href]");
    if (!buttons.length) return;
    buttons.forEach(function (el) {
      var href = (el.getAttribute("href") || "").replace(/\/+$/, "") || "/";
      var isMatch = path === href || (href !== "/" && href !== "/ohs" && path.indexOf(href + "/") === 0);
      el.classList.toggle("active", isMatch);
    });
  }

  window.zhSetTheme = function (theme) {
    applyTheme(theme === "dark" ? "dark" : "light");
  };

  window.zhToggleTheme = function () {
    var current = document.documentElement.getAttribute("data-theme") || "light";
    applyTheme(current === "dark" ? "light" : "dark");
  };

  window.zhTogglePassword = function (id) {
    var input = document.getElementById(id);
    if (!input) return;
    input.type = input.type === "password" ? "text" : "password";
  };

  var init = initialTheme();
  document.documentElement.setAttribute("data-theme", init);
  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", function () {
      applyTheme(init);
      syncActiveRailNav();
    });
  } else {
    applyTheme(init);
    syncActiveRailNav();
  }
})();
