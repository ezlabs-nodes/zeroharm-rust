
document.addEventListener('DOMContentLoaded', () => {
    if ('serviceWorker' in navigator) {
        window.addEventListener('load', () => {
            navigator.serviceWorker.register('/sw.js').catch(() => {});
        });
    }

    const currentPath = window.location.pathname.toLowerCase();
    const navItems = document.querySelectorAll('.bottom-nav-item');
    navItems.forEach((item) => {
        const href = (item.getAttribute('href') || '').toLowerCase();
        if (!href || item.classList.contains('fab')) return;
        const cleanHref = href.replace(/\/$/, '');
        const cleanCur = currentPath.replace(/\/$/, '');
        if (cleanCur === cleanHref || (cleanHref !== '' && cleanCur.startsWith(cleanHref + '/'))) {
            item.classList.add('active');
        }
    });

    function wrapResponsiveTables() {
        const area = document.querySelector('.content-area') || document.body;
        area.querySelectorAll('table').forEach((tbl) => {
            if (tbl.closest('.table-responsive, .t360-table-scroll, .fc, .swal2-container')) return;
            const wrapper = document.createElement('div');
            wrapper.className = 't360-table-scroll';
            tbl.parentNode.insertBefore(wrapper, tbl);
            wrapper.appendChild(tbl);
        });
    }
    wrapResponsiveTables();

    function adaptInlineGrids() {
        if (window.innerWidth > 768) return;
        const area = document.querySelector('.content-area');
        if (!area) return;
        area.querySelectorAll('[style*="grid-template-columns"]').forEach((el) => {
            if (el.dataset.t360GridChecked) return;
            el.dataset.t360GridChecked = '1';
            const style = (el.getAttribute('style') || '').toLowerCase();
            if (/repeat\(\s*[3-9]|1fr\s+1fr\s+1fr|\d+px\s+1fr|1fr\s+\d+px/i.test(style)) {
                el.classList.add('t360-mob-stack');
            }
        });
    }
    adaptInlineGrids();
    window.addEventListener('resize', adaptInlineGrids, { passive: true });

    const sidebar = document.querySelector('.sidebar.uui-sidebar');
    if (sidebar) {
        let sbStartX = 0;
        sidebar.addEventListener('touchstart', (e) => {
            sbStartX = e.touches[0].clientX;
        }, { passive: true });
        sidebar.addEventListener('touchend', (e) => {
            const dx = e.changedTouches[0].clientX - sbStartX;
            if (dx < -65 && sidebar.classList.contains('show')) {
                sidebar.classList.remove('show');
            }
        }, { passive: true });
    }

    let touchStartY = 0;
    let ptrDragging = false;
    const ptrEl = document.createElement('div');
    ptrEl.className = 'ptr-element';
    ptrEl.innerHTML = '<i class="fas fa-sync-alt fa-spin me-2"></i> Memperbarui data...';
    document.body.prepend(ptrEl);

    window.addEventListener('touchstart', (e) => {
        if (window.scrollY <= 2 && !document.querySelector('.modal.show, .sidebar.show, .t360-apk-overlay.show')) {
            touchStartY = e.touches[0].clientY;
            ptrDragging = true;
        } else {
            ptrDragging = false;
        }
    }, { passive: true });

    window.addEventListener('touchend', (e) => {
        if (!ptrDragging) return;
        ptrDragging = false;
        const dy = e.changedTouches[0].clientY - touchStartY;
        if (dy > 135 && window.scrollY <= 2) {
            ptrEl.classList.add('ptr-refreshing');
            setTimeout(() => window.location.reload(), 550);
        }
    }, { passive: true });

    const APK_URL = '/downloads/zeroharm.apk';
    const STORAGE_KEY = 't360_apk_prompt_v1';
    const ua = navigator.userAgent || '';
    const isMobileDevice = /Android|webOS|iPhone|iPad|iPod|BlackBerry|IEMobile|Opera Mini/i.test(ua) || window.innerWidth <= 820;
    const isStandalonePwa = window.matchMedia('(display-mode: standalone)').matches || window.navigator.standalone === true;
    const forcePrompt = new URLSearchParams(window.location.search).get('apk_prompt') === '1';

    function showApkToast(msg) {
        let toast = document.getElementById('t360ApkToast');
        if (!toast) {
            toast = document.createElement('div');
            toast.id = 't360ApkToast';
            toast.className = 't360-apk-toast';
            document.body.appendChild(toast);
        }
        toast.textContent = msg;
        toast.classList.add('show');
        setTimeout(() => toast.classList.remove('show'), 3200);
    }

    function openApkDownloadPrompt() {
        if (document.getElementById('t360ApkPromptOverlay')) return;
        const overlay = document.createElement('div');
        overlay.id = 't360ApkPromptOverlay';
        overlay.className = 't360-apk-overlay';
        overlay.setAttribute('role', 'dialog');
        overlay.setAttribute('aria-modal', 'true');
        overlay.innerHTML = `
            <div class="t360-apk-card">
                <div class="t360-apk-head">
                    <div class="t360-apk-icon"><i class="fab fa-android"></i></div>
                    <div>
                        <h4 class="t360-apk-title">Download Aplikasi HSE Management System by zeroharm.tech?</h4>
                    </div>
                </div>
                <p class="t360-apk-sub">
                    Tersedia aplikasi Android resmi <strong>HSE Management System by zeroharm.tech HSE (zeroharm.apk)</strong> untuk akses lebih cepat, nyaman, dan responsif di HP. Ingin mengunduh sekarang?
                </p>
                <div class="t360-apk-actions">
                    <button type="button" class="t360-apk-btn no" id="t360ApkBtnNo">No</button>
                    <button type="button" class="t360-apk-btn yes" id="t360ApkBtnYes">
                        <i class="fas fa-download"></i> Yes
                    </button>
                </div>
            </div>
        `;
        document.body.appendChild(overlay);
        requestAnimationFrame(() => overlay.classList.add('show'));

        const closeModal = (choice) => {
            try { sessionStorage.setItem(STORAGE_KEY, choice); } catch (_) {}
            overlay.classList.remove('show');
            setTimeout(() => overlay.remove(), 260);
        };

        document.getElementById('t360ApkBtnNo').addEventListener('click', () => {
            closeModal('no');
        });

        document.getElementById('t360ApkBtnYes').addEventListener('click', () => {
            closeModal('yes');
            showApkToast('Mengunduh zeroharm.apk...');
            const a = document.createElement('a');
            a.href = APK_URL;
            a.setAttribute('download', 'zeroharm.apk');
            document.body.appendChild(a);
            a.click();
            a.remove();
        });
    }

    const alreadyAnswered = (() => {
        try { return sessionStorage.getItem(STORAGE_KEY); } catch (_) { return null; }
    })();
    if (forcePrompt || (isMobileDevice && !isStandalonePwa && !alreadyAnswered)) {
        setTimeout(openApkDownloadPrompt, 900);
    }
});
