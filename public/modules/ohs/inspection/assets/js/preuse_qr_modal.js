/* ============================================================================
 * TERAS360 — PRE-USE DUAL QR MODAL (INPUT PRE-USE FORM + CLIENT VERIFICATION)
 * Uses local /assets/js/qrcode.min.js (100% offline-ready, instant rendering)
 * Call: openPreUseQrModal({
 *   module: 'padle-mixer',
 *   label: 'Paddle Mixer',
 *   equipments: ['PMX-01', ...],
 *   defaultMode: 'input' | 'client'
 * })
 * ============================================================================ */
(function () {
    if (window.openPreUseQrModal) return;

    const style = document.createElement('style');
    style.textContent = `
        .pu-qr-backdrop {
            position: fixed; inset: 0; background: rgba(15,23,42,0.55); z-index: 1055;
            display: none; align-items: center; justify-content: center; padding: 16px;
        }
        .pu-qr-modal {
            width: 100%; max-width: 470px; background: #fff; border-radius: 16px;
            box-shadow: 0 24px 50px rgba(15,23,42,0.28); overflow: hidden;
            font-family: 'Inter', -apple-system, sans-serif;
        }
        .pu-qr-hdr {
            padding: 15px 20px; border-bottom: 1px solid #f1f5f9;
            display: flex; align-items: center; justify-content: space-between; gap: 10px;
        }
        .pu-qr-hdr h4 { margin: 0; font-size: 15px; font-weight: 800; color: #0f172a; }
        .pu-qr-tabs {
            display: grid; grid-template-columns: 1fr 1fr; gap: 6px;
            background: #f1f5f9; padding: 5px; border-radius: 10px; margin-bottom: 12px;
        }
        .pu-qr-tab {
            border: none; background: transparent; border-radius: 8px; padding: 8px 10px;
            font-size: 12px; font-weight: 700; color: #475569; cursor: pointer;
            display: inline-flex; align-items: center; justify-content: center; gap: 6px;
            transition: all .15s ease;
        }
        .pu-qr-tab.active.is-input {
            background: #059669; color: #ffffff; box-shadow: 0 2px 8px rgba(5,150,105,.25);
        }
        .pu-qr-tab.active.is-client {
            background: #0f172a; color: #ffffff; box-shadow: 0 2px 8px rgba(15,23,42,.22);
        }
        .pu-qr-body { padding: 18px 20px 20px; text-align: center; }
        .pu-qr-desc { font-size: 12px; color: #475569; margin: 0 0 10px; line-height: 1.45; }
        .pu-qr-eq-row { display: flex; gap: 6px; margin-bottom: 10px; }
        .pu-qr-img-box {
            display: inline-flex; align-items: center; justify-content: center;
            padding: 14px; background: #fff; border: 1.5px solid #e2e8f0;
            border-radius: 12px; margin: 6px 0 12px; min-width: 238px; min-height: 238px;
        }
        .pu-qr-img-box.is-input { border-color: #cbd5e1; background: #ffffff; }
        .pu-qr-img-box img, .pu-qr-img-box canvas { display: block; margin: 0 auto; border-radius: 4px; }
        .pu-qr-url {
            width: 100%; padding: 8px 11px; border: 1px solid #cbd5e1; border-radius: 8px;
            font-size: 11.5px; color: #334155; background: #f8fafc; margin-bottom: 12px;
            box-sizing: border-box;
        }
        .pu-qr-actions { display: flex; gap: 7px; justify-content: center; flex-wrap: wrap; }
        .pu-qr-btn {
            padding: 8px 12px; border-radius: 8px; font-size: 12px; font-weight: 700;
            cursor: pointer; border: 1px solid #cbd5e1; background: #fff; color: #0f172a;
            text-decoration: none; display: inline-flex; align-items: center; gap: 6px;
        }
        .pu-qr-btn.primary { background: #0f172a; color: #fff; border-color: #0f172a; }
        .pu-qr-btn.emerald { background: #059669; color: #fff; border-color: #059669; }
        .pu-qr-btn:hover { opacity: 0.92; }
    `;
    document.head.appendChild(style);

    const wrap = document.createElement('div');
    wrap.className = 'pu-qr-backdrop';
    wrap.id = 'puQrBackdrop';
    wrap.innerHTML = `
        <div class="pu-qr-modal">
            <div class="pu-qr-hdr">
                <h4 id="puQrTitle"><i class="fas fa-qrcode" style="color:#059669;margin-right:6px;"></i> Pre-Use QR Generator</h4>
                <button type="button" onclick="closePreUseQrModal()" style="border:none;background:transparent;font-size:21px;color:#64748b;cursor:pointer;line-height:1;">&times;</button>
            </div>
            <div class="pu-qr-body">
                <div class="pu-qr-tabs" role="tablist">
                    <button type="button" class="pu-qr-tab is-input active" id="puQrTabInput" onclick="setPreUseQrMode('input')">
                        <i class="fas fa-pen-to-square"></i> QR Input Pre-Use
                    </button>
                    <button type="button" class="pu-qr-tab is-client" id="puQrTabClient" onclick="setPreUseQrMode('client')">
                        <i class="fas fa-shield-check"></i> QR Client Check
                    </button>
                </div>

                <p class="pu-qr-desc" id="puQrDesc"></p>

                <div class="pu-qr-eq-row">
                    <select id="puQrEqSelect" class="pu-qr-url" style="margin-bottom:0;cursor:pointer;display:none;flex:1;"></select>
                    <input type="text" id="puQrEqCustom" class="pu-qr-url" style="margin-bottom:0;flex:1;" placeholder="Opsional: Ketik Unit / Equipment ID (mis. PMX-01)" oninput="onPreUseEqTyped(this.value)">
                </div>

                <div class="pu-qr-img-box is-input" id="puQrCanvasWrap"></div>
                <input type="text" id="puQrUrlInput" class="pu-qr-url" readonly>

                <div class="pu-qr-actions">
                    <button type="button" class="pu-qr-btn emerald" id="puQrCopyBtn"><i class="fas fa-copy"></i> Copy Link</button>
                    <button type="button" class="pu-qr-btn" id="puQrDlBtn" onclick="downloadPreUseQrPng()"><i class="fas fa-download"></i> PNG</button>
                    <a href="#" target="_blank" rel="noopener" class="pu-qr-btn" id="puQrOpenBtn"><i class="fas fa-external-link-alt"></i> Open Form</a>
                    <button type="button" class="pu-qr-btn primary" onclick="printPreUseQr()"><i class="fas fa-print"></i> Print Sticker</button>
                </div>
            </div>
        </div>
    `;
    document.body.appendChild(wrap);
    wrap.addEventListener('click', e => { if (e.target === wrap) closePreUseQrModal(); });

    let currentMod  = 'all';
    let currentLbl  = 'Pre-Use Inspection';
    let currentMode = 'input'; // 'input' | 'client'
    let currentEq   = '';

    function escHtml(s) {
        return String(s || '').replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
    }

    function ensureQrLib(cb) {
        if (typeof window.QRCode === 'function') { cb(); return; }
        const existing = document.querySelector('script[data-pu-qrlib]');
        if (existing) {
            existing.addEventListener('load', cb, { once: true });
            return;
        }
        const s = document.createElement('script');
        s.src = '/assets/js/qrcode.min.js';
        s.setAttribute('data-pu-qrlib', '1');
        s.onload = cb;
        document.head.appendChild(s);
    }

    function renderQrLocal(fullUrl) {
        const box = document.getElementById('puQrCanvasWrap');
        if (!box) return;
        box.innerHTML = '';
        ensureQrLib(function () {
            box.innerHTML = '';
            try {
                new window.QRCode(box, {
                    text: fullUrl,
                    width: 210,
                    height: 210,
                    colorDark: '#000000',
                    colorLight: '#ffffff',
                    correctLevel: window.QRCode.CorrectLevel ? window.QRCode.CorrectLevel.M : 0
                });
            } catch (e) {
                box.innerHTML = '<div style="font-size:12px;color:#b91c1c;">QR render error</div>';
            }
        });
    }

    function refreshQr() {
        const isInput = (currentMode === 'input');
        const path = isInput
            ? '/modules/inspection/input_preuse.php'
            : '/modules/inspection/public_preuse.php';
        const base = window.location.origin + path;
        const qs = new URLSearchParams();
        if (currentMod && currentMod !== 'all') qs.set('module', currentMod);
        if (currentEq) qs.set('equipment', currentEq);
        const fullUrl = base + (qs.toString() ? '?' + qs.toString() : '');

        document.getElementById('puQrTabInput').classList.toggle('active', isInput);
        document.getElementById('puQrTabClient').classList.toggle('active', !isInput);
        document.getElementById('puQrCanvasWrap').classList.toggle('is-input', isInput);

        document.getElementById('puQrDesc').innerHTML = isInput
            ? '<strong>QR Input Pre-Use (Tanpa Login):</strong> Scan oleh Operator / Inspektor di lapangan untuk langsung mengisi formulir Pre-Use Inspection.'
            : '<strong>QR Client Verification (Tanpa Login):</strong> Scan oleh Client / Auditor untuk melihat bukti &amp; riwayat kelayakan alat.';

        const openBtn = document.getElementById('puQrOpenBtn');
        openBtn.href = fullUrl;
        openBtn.innerHTML = isInput
            ? '<i class="fas fa-external-link-alt"></i> Buka Form Input'
            : '<i class="fas fa-external-link-alt"></i> Open Public View';

        document.getElementById('puQrUrlInput').value = fullUrl;
        renderQrLocal(fullUrl);
    }

    window.setPreUseQrMode = function (mode) {
        currentMode = (mode === 'client') ? 'client' : 'input';
        refreshQr();
    };

    window.onPreUseEqTyped = function (val) {
        currentEq = String(val || '').trim();
        const sel = document.getElementById('puQrEqSelect');
        if (sel && sel.style.display !== 'none') {
            const match = Array.from(sel.options).some(o => o.value === currentEq);
            sel.value = match ? currentEq : '';
        }
        refreshQr();
    };

    document.getElementById('puQrCopyBtn').addEventListener('click', function () {
        const val = document.getElementById('puQrUrlInput').value;
        navigator.clipboard?.writeText(val).then(() => {
            this.innerHTML = '<i class="fas fa-check"></i> Copied!';
            setTimeout(() => { this.innerHTML = '<i class="fas fa-copy"></i> Copy Link'; }, 1600);
        });
    });

    window.openPreUseQrModal = function (opts) {
        opts = opts || {};
        currentMod  = opts.module || 'all';
        currentLbl  = opts.label || 'Pre-Use Inspection';
        currentMode = opts.defaultMode || (currentMod === 'all' ? 'client' : 'input');
        currentEq   = '';

        document.getElementById('puQrTitle').innerHTML =
            '<i class="fas fa-qrcode" style="color:#059669;margin-right:6px;"></i> QR Code — ' + escHtml(currentLbl);

        const eqSel = document.getElementById('puQrEqSelect');
        const eqCus = document.getElementById('puQrEqCustom');
        const eqs = Array.isArray(opts.equipments) ? opts.equipments : [];
        if (eqCus) eqCus.value = '';

        if (eqs.length > 0) {
            eqSel.style.display = 'block';
            eqSel.innerHTML = '<option value="">Semua Unit (' + escHtml(currentLbl) + ')</option>'
                + eqs.map(x => `<option value="${escHtml(x)}">${escHtml(x)}</option>`).join('');
            eqSel.onchange = function () {
                currentEq = eqSel.value;
                if (eqCus) eqCus.value = currentEq;
                refreshQr();
            };
        } else {
            eqSel.style.display = 'none';
            eqSel.onchange = null;
        }
        refreshQr();
        wrap.style.display = 'flex';
    };

    window.closePreUseQrModal = function () { wrap.style.display = 'none'; };

    window.downloadPreUseQrPng = function () {
        const box = document.getElementById('puQrCanvasWrap');
        const canvas = box?.querySelector('canvas');
        const imgEl = box?.querySelector('img');
        const dataUrl = canvas ? canvas.toDataURL('image/png') : (imgEl ? imgEl.src : '');
        if (!dataUrl) return;
        const a = document.createElement('a');
        const slug = (currentMod + (currentEq ? '_' + currentEq : '') + '_' + currentMode).replace(/[^a-zA-Z0-9_-]+/g, '_');
        a.href = dataUrl;
        a.download = 'QR_PreUse_' + slug + '.png';
        a.click();
    };

    window.printPreUseQr = function () {
        const box = document.getElementById('puQrCanvasWrap');
        const canvas = box?.querySelector('canvas');
        const imgEl = box?.querySelector('img');
        const imgSrc = canvas ? canvas.toDataURL('image/png') : (imgEl ? imgEl.src : '');
        const url = document.getElementById('puQrUrlInput').value;
        const isInput = (currentMode === 'input');
        const accent = isInput ? '#059669' : '#0f172a';
        const badgeTxt = isInput ? 'INPUT PRE-USE INSPECTION FORM' : 'CLIENT VERIFICATION — PRE-USE LOG';
        const subTxt = isInput
            ? 'Scan QR untuk mengisi formulir Pre-Use Inspection (Tanpa Login)'
            : 'Scan QR untuk mengecek bukti & riwayat Pre-Use Inspection';

        const w = window.open('', '_blank', 'width=460,height=580');
        w.document.write(`
            <html><head><title>Print QR Sticker — TERAS360</title></head>
            <body style="font-family:Inter,Arial,sans-serif;text-align:center;padding:24px;">
                <div style="border:2.5px solid ${accent};border-radius:16px;padding:20px;display:inline-block;max-width:320px;">
                    <div style="font-size:11px;font-weight:800;letter-spacing:.06em;color:#475569;">PT. TERAS TEKNIK PERDANA — TERAS360</div>
                    <div style="display:inline-block;margin:8px 0 6px;padding:4px 10px;border-radius:999px;background:${accent};color:#fff;font-size:10px;font-weight:800;letter-spacing:.04em;">${badgeTxt}</div>
                    <div style="font-size:17px;font-weight:800;color:#0f172a;margin:4px 0;">${escHtml(currentLbl)}${currentEq ? ' (' + escHtml(currentEq) + ')' : ''}</div>
                    <div style="font-size:11.5px;color:#475569;margin-bottom:12px;">${subTxt}</div>
                    <img src="${imgSrc}" width="220" height="220" style="display:block;margin:0 auto;">
                    <div style="font-size:9.5px;color:#64748b;margin-top:10px;word-break:break-all;">${escHtml(url)}</div>
                </div>
                <script>window.onload=function(){setTimeout(function(){window.print();},300);}<\/script>
            </body></html>
        `);
        w.document.close();
    };
})();
