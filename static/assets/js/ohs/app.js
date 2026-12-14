/* ============================================
   HSE Management System by zeroharm.tech - SHARED APP JS
   Dual-Rail Sidebar, Settings/Appearance Pane, Theme, Topbar, Notifications
   zeroharm.tech
   ============================================ */

function initTheme() {
    const savedTheme = localStorage.getItem('theme') || 'light';
    applyThemeMode(savedTheme, false);
}

function applyThemeMode(mode, save = true) {
    const isDark = mode === 'dark';
    document.body.classList.toggle('dark-mode', isDark);
    document.body.classList.toggle('light-mode', !isDark);
    document.documentElement.setAttribute('data-theme', isDark ? 'dark' : 'light');
    if (save) {
        localStorage.setItem('theme', isDark ? 'dark' : 'light');
    }
    updateThemeButtonsUI(isDark);
    document.dispatchEvent(new CustomEvent('themeChanged', { detail: { isDark } }));
}

function setThemeMode(mode) {
    applyThemeMode(mode === 'dark' ? 'dark' : 'light', true);
}

function toggleTheme() {
    const currentlyDark = document.body.classList.contains('dark-mode');
    applyThemeMode(currentlyDark ? 'light' : 'dark', true);
}

function updateThemeButtonsUI(isDark) {
    const lightBtn = document.getElementById('sbThemeLight');
    const darkBtn  = document.getElementById('sbThemeDark');
    if (lightBtn) lightBtn.classList.toggle('active', !isDark);
    if (darkBtn)  darkBtn.classList.toggle('active', isDark);

    const themeIcon = document.getElementById('themeIcon');
    const themeText = document.getElementById('themeText');
    if (themeIcon) themeIcon.className = isDark ? 'fas fa-sun' : 'fas fa-moon';
    if (themeText) themeText.textContent = isDark ? 'Light Mode' : 'Dark Mode';
}

function syncTableAndMapsAfterSidebar() {
    window.dispatchEvent(new Event('resize'));
    document.dispatchEvent(new CustomEvent('sidebarToggled'));
    setTimeout(() => {
        window.dispatchEvent(new Event('resize'));
        document.dispatchEvent(new CustomEvent('sidebarToggled'));
    }, 300);
}

function toggleSidebar() {
    const sidebar = document.getElementById('sidebar');
    if (!sidebar) return;
    hideSidebarFlyout();
    sidebar.classList.toggle('collapsed');
    localStorage.setItem('sidebarCollapsed', sidebar.classList.contains('collapsed') ? 'true' : 'false');
    syncTableAndMapsAfterSidebar();
}

function toggleMobileSidebar() {
    const sidebar = document.getElementById('sidebar');
    if (!sidebar) return;
    if (window.innerWidth <= 768) {
        sidebar.classList.toggle('show');
        sidebar.classList.remove('collapsed');
    } else {
        toggleSidebar();
    }
}

function openSidebarSubpane(paneName) {
    const sidebar = document.getElementById('sidebar');
    if (sidebar) {
        if (window.innerWidth <= 768) {
            sidebar.classList.add('show');
        } else if (sidebar.classList.contains('collapsed')) {
            sidebar.classList.remove('collapsed');
            localStorage.setItem('sidebarCollapsed', 'false');
            syncTableAndMapsAfterSidebar();
        }
    }

    const navPane      = document.getElementById('subpane-nav');
    const settingsPane = document.getElementById('subpane-settings');
    const titleEl      = document.getElementById('subpanelTitle');
    const tabNav       = document.getElementById('tabBtnNav');
    const tabSettings  = document.getElementById('tabBtnSettings');
    const railSettings = document.getElementById('railBtnSettings');

    if (paneName === 'settings') {
        if (navPane) navPane.style.display = 'none';
        if (settingsPane) settingsPane.style.display = 'block';
        if (titleEl) titleEl.textContent = 'Settings';
        if (tabNav) tabNav.classList.remove('active');
        if (tabSettings) tabSettings.classList.add('active');
        if (railSettings) railSettings.classList.add('active');
        localStorage.setItem('sidebarActivePane', 'settings');
    } else {
        if (settingsPane) settingsPane.style.display = 'none';
        if (navPane) navPane.style.display = 'block';
        if (titleEl) titleEl.textContent = 'HSE MANAGEMENT SYSTEM';
        if (tabSettings) tabSettings.classList.remove('active');
        if (tabNav) tabNav.classList.add('active');
        if (railSettings) railSettings.classList.remove('active');
        localStorage.setItem('sidebarActivePane', 'nav');
    }
}

function openSidebarSettings(settingKey) {
    openSidebarSubpane('settings');
    document.querySelectorAll('.uui-setting-item').forEach(el => {
        el.classList.toggle('active', el.getAttribute('data-setting') === settingKey);
    });
    if (settingKey === 'appearance') {
        const drawer = document.getElementById('appearanceDrawer');
        if (drawer) drawer.classList.add('open');
    } else if (settingKey === 'integrations') {
        const iDrawer = document.getElementById('integrationsDrawer');
        if (iDrawer) iDrawer.classList.add('open');
    }
}

function toggleSettingsPaneShortcut() {
    const settingsPane = document.getElementById('subpane-settings');
    const isSettingsOpen = settingsPane && settingsPane.style.display !== 'none';
    openSidebarSubpane(isSettingsOpen ? 'nav' : 'settings');
}

function toggleAppearanceDrawer() {
    const drawer = document.getElementById('appearanceDrawer');
    if (drawer) {
        drawer.classList.toggle('open');
    }
    document.querySelectorAll('.uui-setting-item').forEach(el => {
        el.classList.toggle('active', el.getAttribute('data-setting') === 'appearance');
    });
}

function loadSidebarState() {
    if (window.innerWidth > 768) {
        const saved = localStorage.getItem('sidebarCollapsed');
        const sidebar = document.getElementById('sidebar');
        if (sidebar && saved === 'true') {
            sidebar.classList.add('collapsed');
        }
    }
    const savedPane = localStorage.getItem('sidebarActivePane');
    if (savedPane === 'settings') {
        const navPane      = document.getElementById('subpane-nav');
        const settingsPane = document.getElementById('subpane-settings');
        const titleEl      = document.getElementById('subpanelTitle');
        const tabNav       = document.getElementById('tabBtnNav');
        const tabSettings  = document.getElementById('tabBtnSettings');
        if (navPane) navPane.style.display = 'none';
        if (settingsPane) settingsPane.style.display = 'block';
        if (titleEl) titleEl.textContent = 'Settings';
        if (tabNav) tabNav.classList.remove('active');
        if (tabSettings) tabSettings.classList.add('active');
    }
}

function toggleNotificationDropdown() {
    const dropdown = document.getElementById('notificationDropdown');
    if (dropdown) dropdown.classList.toggle('open');
}

function initNavDropdowns() {
    const toggles = document.querySelectorAll('.nav-dropdown-toggle');
    toggles.forEach(toggle => {
        toggle.addEventListener('click', function(e) {
            e.stopPropagation();
            this.classList.toggle('open');
            const menu = this.nextElementSibling;
            if (menu) menu.classList.toggle('show');
        });
    });
}

function updateDateTime() {
    const now = new Date();
    const lang = (window.I18nTranslator && typeof window.I18nTranslator.getLanguage === 'function')
        ? window.I18nTranslator.getLanguage()
        : (localStorage.getItem('zeroharm_hse_lang') || 'en');
    const pad = (n) => (n < 10 ? '0' + n : n);
    let dateStr = '';
    if (lang === 'id') {
        const days = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
        const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
        dateStr = `${days[now.getDay()]}, ${now.getDate()} ${months[now.getMonth()]} ${now.getFullYear()}, ${pad(now.getHours())}.${pad(now.getMinutes())}`;
    } else if (lang === 'zh') {
        const days = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
        dateStr = `${now.getFullYear()}年${now.getMonth() + 1}月${now.getDate()}日 ${days[now.getDay()]} ${pad(now.getHours())}:${pad(now.getMinutes())}`;
    } else {
        const days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
        const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
        dateStr = `${days[now.getDay()]}, ${now.getDate()} ${months[now.getMonth()]} ${now.getFullYear()}, ${pad(now.getHours())}:${pad(now.getMinutes())}`;
    }
    const dateElement = document.getElementById('currentDate');
    if (dateElement) dateElement.textContent = dateStr;
}

function initEventListeners() {
    document.getElementById('sidebarToggle')?.addEventListener('click', toggleSidebar);
    document.getElementById('mobileSidebarToggle')?.addEventListener('click', toggleMobileSidebar);
    document.getElementById('sidebarBackdrop')?.addEventListener('click', () => {
        document.getElementById('sidebar')?.classList.remove('show');
    });

    document.getElementById('notificationTrigger')?.addEventListener('click', (e) => {
        e.stopPropagation();
        toggleNotificationDropdown();
    });

    document.getElementById('themeToggleBtn')?.addEventListener('click', toggleTheme);

    document.getElementById('markAllRead')?.addEventListener('click', (e) => {
        e.preventDefault();
        const csrfToken = document.querySelector('meta[name="csrf-token"]')?.getAttribute('content') || '';
        document.querySelectorAll('.notif-item.unread').forEach(item => {
            item.classList.remove('unread');
            const dot = item.querySelector('.notif-unread-dot');
            if (dot) dot.remove();
        });
        const badge = document.querySelector('.notification-badge');
        if (badge) badge.style.display = 'none';

        fetch('/modules/notifications/api/mark_all_read.php', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: 'csrf_token=' + encodeURIComponent(csrfToken)
        }).catch(() => {});
    });

    document.querySelectorAll('.notif-item.unread').forEach(item => {
        item.addEventListener('click', function() {
            const notifId = this.getAttribute('data-id');
            const csrfToken = document.querySelector('meta[name="csrf-token"]')?.getAttribute('content') || '';
            if (notifId && csrfToken) {
                fetch('/modules/notifications/api/mark_read.php', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                    body: 'id=' + encodeURIComponent(notifId) + '&csrf_token=' + encodeURIComponent(csrfToken)
                });
            }
        });
    });

    document.addEventListener('click', function(event) {
        const notif = document.getElementById('notificationDropdown');
        const notifTrigger = document.getElementById('notificationTrigger');
        if (notif && notifTrigger && !notif.contains(event.target) && !notifTrigger.contains(event.target)) {
            notif.classList.remove('open');
            const notifMenu = document.getElementById('notificationMenu');
            if (notifMenu) notifMenu.classList.remove('show');
        }
    });

    document.querySelectorAll('.sidebar a').forEach(el => {
        el.addEventListener('click', () => {
            if (window.innerWidth <= 768) {
                document.getElementById('sidebar')?.classList.remove('show');
            }
        });
    });
    window.addEventListener('resize', () => {
        if (window.innerWidth > 768) {
            document.getElementById('sidebar')?.classList.remove('show');
        }
    });
}

function initCardClickHandler() {
    document.querySelectorAll('.stat-card[data-href], .overview-card[data-href], .notification-item[data-link]').forEach(card => {
        card.addEventListener('click', function(e) {
            e.stopPropagation();
            const href = this.getAttribute('data-href') || this.getAttribute('data-link');
            if (href) window.location.href = href;
        });
    });
}

let _flyoutCloseTimer = null;
let _flyoutActiveTrigger = null;

function hideSidebarFlyout() {
    const flyout = document.getElementById('uuiFlyout');
    if (flyout) flyout.classList.remove('open');
    if (_flyoutActiveTrigger) {
        _flyoutActiveTrigger.classList.remove('flyout-active');
        _flyoutActiveTrigger = null;
    }
}

function showSidebarFlyout(triggerEl) {
    const flyout = document.getElementById('uuiFlyout');
    const sidebar = document.getElementById('sidebar');
    if (!flyout || !sidebar || !triggerEl) return;

    const group = triggerEl.getAttribute('data-flyout');
    if (!group) return;

    const src = document.querySelector(`.uui-flyout-src[data-group="${group}"]`);
    if (!src) return;

    clearTimeout(_flyoutCloseTimer);

    if (_flyoutActiveTrigger && _flyoutActiveTrigger !== triggerEl) {
        _flyoutActiveTrigger.classList.remove('flyout-active');
    }
    _flyoutActiveTrigger = triggerEl;
    triggerEl.classList.add('flyout-active');

    flyout.innerHTML = src.innerHTML;

    const curPath = window.location.pathname.replace(/\/+$/, '') || '/';
    const curFull = curPath + window.location.search;
    flyout.querySelectorAll('.uui-flyout-item').forEach(link => {
        const href = link.getAttribute('href') || '';
        const normHref = href.replace(/\/+$/, '') || '/';
        if (normHref === curFull || (window.location.search === '' && normHref === curPath)) {
            link.classList.add('active');
        }
    });

    flyout.classList.add('open');

    const sbRect = sidebar.getBoundingClientRect();
    const trRect = triggerEl.getBoundingClientRect();
    const flyHeight = flyout.offsetHeight || 220;
    const flyWidth  = flyout.offsetWidth || 236;

    let left = sbRect.right + 10;
    if (left + flyWidth > window.innerWidth - 10) {
        left = Math.max(12, window.innerWidth - flyWidth - 12);
    }

    let top = trRect.top - 6;
    if (top + flyHeight > window.innerHeight - 12) {
        top = Math.max(12, window.innerHeight - flyHeight - 12);
    }

    flyout.style.left = left + 'px';
    flyout.style.top  = top + 'px';
}

function scheduleHideSidebarFlyout() {
    clearTimeout(_flyoutCloseTimer);
    _flyoutCloseTimer = setTimeout(hideSidebarFlyout, 180);
}

function initSidebarFlyouts() {
    const flyout = document.getElementById('uuiFlyout');
    const triggers = document.querySelectorAll('#sidebar [data-flyout]');
    if (!flyout || !triggers.length) return;

    triggers.forEach(trigger => {
        trigger.addEventListener('mouseenter', () => {
            if (window.innerWidth > 768) {
                showSidebarFlyout(trigger);
            }
        });
        trigger.addEventListener('mouseleave', () => {
            if (window.innerWidth > 768) {
                scheduleHideSidebarFlyout();
            }
        });
        trigger.addEventListener('click', (e) => {
            const clickedChevron = !!e.target.closest('.uui-chevron');
            if (clickedChevron || window.innerWidth <= 768) {
                e.preventDefault();
                e.stopPropagation();
                if (_flyoutActiveTrigger === trigger && flyout.classList.contains('open')) {
                    hideSidebarFlyout();
                } else {
                    showSidebarFlyout(trigger);
                }
            }
        });
    });

    flyout.addEventListener('mouseenter', () => clearTimeout(_flyoutCloseTimer));
    flyout.addEventListener('mouseleave', () => {
        if (window.innerWidth > 768) {
            scheduleHideSidebarFlyout();
        }
    });

    document.addEventListener('click', (e) => {
        if (!flyout.contains(e.target) && !e.target.closest('#sidebar [data-flyout]')) {
            hideSidebarFlyout();
        }
    });
    document.addEventListener('keydown', (e) => {
        if (e.key === 'Escape') hideSidebarFlyout();
    });
    window.addEventListener('scroll', hideSidebarFlyout, { passive: true });
}

document.addEventListener('DOMContentLoaded', function() {
    initTheme();
    initNavDropdowns();
    initSidebarFlyouts();
    initCardClickHandler();
    initEventListeners();
    loadSidebarState();
    updateDateTime();
    setInterval(updateDateTime, 60000);
});
