/* SUMMIT Portal — Interactive Carousel, Calendar & Announcements */
(function () {
  var currentSlide = 0;
  var slideTimer = null;

  window.summitGoSlide = function (idx) {
    var slides = document.querySelectorAll(".summit-slide");
    var dots = document.querySelectorAll(".summit-slide-dot");
    if (!slides.length) return;
    currentSlide = (idx + slides.length) % slides.length;
    slides.forEach(function (s, i) { s.classList.toggle("active", i === currentSlide); });
    dots.forEach(function (d, i) { d.classList.toggle("active", i === currentSlide); });
  };

  function startCarousel() {
    var slides = document.querySelectorAll(".summit-slide");
    if (slides.length <= 1) return;
    slideTimer = setInterval(function () {
      window.summitGoSlide(currentSlide + 1);
    }, 5500);
  }

  var calYear = 2026;
  var calMonth = 11; // December (0-indexed)
  var monthNames = ["Januari","Februari","Maret","April","Mei","Juni","Juli","Agustus","September","Oktober","November","Desember"];
  var eventsByDay = {
    "2026-12-10": { tag: "HSE BRIEFING · 07:30 WITA", title: "Weekly Toolbox Meeting & Safety Stand-Down", loc: "Workshop Area B", desc: "Review temuan hazard minggu berjalan dan kesiapan Permit-to-Work." },
    "2026-12-14": { tag: "COMPLIANCE AUDIT · 08:30 - 16:00 WITA", title: "ISO 45001:2018 Surveillance Audit", loc: "Site Smelter A - Kalimantan Timur", desc: "Audit eksternal sistem manajemen K3 dan verifikasi kesiapan operasional." },
    "2026-12-18": { tag: "EMERGENCY DRILL · 09:00 WITA", title: "Simulasi Tanggap Darurat Kebakaran & Evakuasi", loc: "Plant Boiler House", desc: "Latihan berkala ERP bersama tim pemadam dan P3K site." },
    "2026-12-22": { tag: "TRAINING · 13:00 WITA", title: "Refresher Working at Height & LOTO", loc: "HSE Training Center", desc: "Sertifikasi ulang pekerja lapangan untuk pekerjaan berisiko tinggi." },
    "2026-12-29": { tag: "MANAGEMENT REVIEW · 10:00 WITA", title: "Q4 HSE Performance & TRIR Evaluation", loc: "Main Conference Room", desc: "Evaluasi capaian Safe Man-Hours dan rencana kerja K3 2027." }
  };

  function renderEventDetail(key) {
    var ev = eventsByDay[key];
    var tagEl = document.getElementById("summitEvTag");
    var titleEl = document.getElementById("summitEvTitle");
    var locEl = document.getElementById("summitEvLoc");
    var descEl = document.getElementById("summitEvDesc");
    if (!tagEl || !titleEl) return;
    if (ev) {
      tagEl.textContent = ev.tag;
      titleEl.textContent = ev.title;
      locEl.textContent = ev.loc;
      descEl.textContent = ev.desc;
    } else {
      tagEl.textContent = "JADWAL TERSEDIA · " + key;
      titleEl.textContent = "Tidak ada agenda terjadwal";
      locEl.textContent = "zeroharm.tech Operations";
      descEl.textContent = "Klik '+ Update Acara' untuk menambahkan agenda kegiatan baru pada tanggal ini.";
    }
  }

  function renderCalendar() {
    var grid = document.getElementById("summitCalGrid");
    var title = document.getElementById("summitCalTitle");
    if (!grid || !title) return;
    title.textContent = monthNames[calMonth] + " " + calYear;

    var html = "<div class='summit-cal-head'>Min</div><div class='summit-cal-head'>Sen</div><div class='summit-cal-head'>Sel</div><div class='summit-cal-head'>Rab</div><div class='summit-cal-head'>Kam</div><div class='summit-cal-head'>Jum</div><div class='summit-cal-head'>Sab</div>";
    var firstDay = new Date(calYear, calMonth, 1).getDay();
    var daysInMonth = new Date(calYear, calMonth + 1, 0).getDate();
    var prevMonthDays = new Date(calYear, calMonth, 0).getDate();

    for (var p = firstDay - 1; p >= 0; p--) {
      html += "<span class='summit-cal-day muted'>" + (prevMonthDays - p) + "</span>";
    }
    for (var d = 1; d <= daysInMonth; d++) {
      var mm = String(calMonth + 1).padStart(2, "0");
      var dd = String(d).padStart(2, "0");
      var key = calYear + "-" + mm + "-" + dd;
      var cls = "summit-cal-day tabular";
      if (calYear === 2026 && calMonth === 11 && d === 14) cls += " today";
      if (eventsByDay[key]) cls += " has-event";
      html += "<button type='button' class='" + cls + "' onclick=\"summitSelectDay('" + key + "')\">" + d + "</button>";
    }
    grid.innerHTML = html;
  }

  window.summitSelectDay = function (key) { renderEventDetail(key); };
  window.summitShiftMonth = function (delta) {
    calMonth += delta;
    if (calMonth < 0) { calMonth = 11; calYear--; }
    if (calMonth > 11) { calMonth = 0; calYear++; }
    renderCalendar();
  };

  function boot() {
    startCarousel();
    renderCalendar();
    renderEventDetail("2026-12-14");
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", boot);
  } else {
    boot();
  }
})();
