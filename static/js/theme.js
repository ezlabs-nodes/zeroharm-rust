(function () {
  function applyTheme(theme) {
    document.documentElement.setAttribute("data-theme", theme);
    try { localStorage.setItem("zh_theme", theme); } catch (_) {}

    var hero = document.getElementById("login-hero-img");
    if (hero) {
      hero.src = theme === "dark"
        ? "/static/img/login-hero-night.jpg"
        : "/static/img/login-hero-day.jpg";
    }
    var btnDark = document.getElementById("theme-btn-dark");
    var btnLight = document.getElementById("theme-btn-light");
    if (btnDark && btnLight) {
      btnDark.classList.toggle("active", theme === "dark");
      btnLight.classList.toggle("active", theme !== "dark");
    }
  }

  function initialTheme() {
    try {
      var saved = localStorage.getItem("zh_theme");
      if (saved === "dark" || saved === "light") return saved;
    } catch (_) {}
    return "light";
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
    document.addEventListener("DOMContentLoaded", function () { applyTheme(init); });
  } else {
    applyTheme(init);
  }
})();
