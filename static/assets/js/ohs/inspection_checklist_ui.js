/* ============================================================================
 * HSE Management System by zeroharm.tech — CLEAN ENTERPRISE DYNAMIC INSPECTION CHECKLIST RENDERER
 * Exact Visual Style: Bold section heading, uppercase bilingual item label + *,
 * clean horizontal radio buttons: (•) OK   ( ) NOT OK   ( ) NOT APPLICABLE
 * ============================================================================ */
(function () {
    if (window.renderInspectionChecklist) return;

    const style = document.createElement('style');
    style.textContent = `
        .chk-panel {
            background: #ffffff;
            border: 1px solid #e5e7eb;
            border-radius: 10px;
            padding: 18px 20px;
            margin: 16px 0 18px;
        }
        .chk-panel-hdr {
            display: flex; align-items: center; justify-content: space-between;
            gap: 10px; flex-wrap: wrap; padding-bottom: 12px;
            border-bottom: 1px solid #f1f5f9; margin-bottom: 14px;
        }
        .chk-panel-title { font-size: 14px; font-weight: 700; color: #0f172a; }
        .chk-panel-tools { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; }
        .chk-stats-badge {
            font-size: 11.5px; font-weight: 600; color: #475569;
            background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 999px;
            padding: 3px 10px;
        }
        .chk-set-all-btn {
            border: 1px solid #cbd5e1; background: #fff; color: #0f172a;
            border-radius: 7px; padding: 4px 10px; font-size: 11.5px; font-weight: 600;
            cursor: pointer;
        }
        .chk-set-all-btn:hover { background: #f1f5f9; }
        .chk-sec-title {
            font-size: 13.5px; font-weight: 700; color: #1e293b;
            margin: 18px 0 12px;
        }
        .chk-sec-title:first-of-type { margin-top: 4px; }
        .chk-q-item {
            padding: 10px 0 14px 12px;
            border-bottom: 1px solid #f8fafc;
        }
        .chk-q-label {
            font-size: 12px; font-weight: 600; color: #475569;
            letter-spacing: 0.01em; margin-bottom: 8px; line-height: 1.45;
        }
        .chk-q-label .req-star { color: #2563eb; font-weight: 700; margin-left: 2px; }
        .chk-radio-row {
            display: flex; align-items: center; gap: 24px; flex-wrap: wrap;
        }
        .chk-radio-opt {
            display: inline-flex; align-items: center; gap: 7px;
            font-size: 12.5px; font-weight: 500; color: #334155; cursor: pointer;
            user-select: none;
        }
        .chk-radio-opt input[type="radio"] {
            width: 15px; height: 15px; accent-color: #2563eb; cursor: pointer;
        }
        .chk-radio-opt.is-notok input[type="radio"] { accent-color: #dc2626; }
        .chk-radio-opt.is-na input[type="radio"] { accent-color: #64748b; }
    `;
    document.head.appendChild(style);

    window.renderInspectionChecklist = function (opts) {
        const container  = document.getElementById(opts.containerId);
        const hiddenInp  = document.getElementById(opts.hiddenInputId);
        const checklists = opts.checklists || {};
        const category   = opts.category || '';
        const readOnly   = !!opts.readOnly;
        if (!container || !hiddenInp) return;

        let saved = {};
        try { saved = JSON.parse(hiddenInp.value || '{}') || {}; } catch (e) { saved = {}; }

        const tpl = checklists[category];
        if (!tpl || !Array.isArray(tpl.sections)) {
            container.innerHTML = '';
            return;
        }

        const radioPrefix = (opts.containerId || 'chk') + '_';
        let html = `<div class="chk-panel">
            <div class="chk-panel-hdr">
                <div class="chk-panel-title">${tpl.heading}</div>
                <div class="chk-panel-tools">
                    <span class="chk-stats-badge" id="${radioPrefix}stats">0 OK &bull; 0 NOT OK &bull; 0 N/A</span>
                    ${readOnly ? '' : `<button type="button" class="chk-set-all-btn" id="${radioPrefix}setAll"><i class="fas fa-check-double"></i> Set All OK</button>`}
                </div>
            </div>`;

        tpl.sections.forEach(sec => {
            html += `<div class="chk-sec-title">${sec.title}</div>`;
            sec.items.forEach(it => {
                const cur = saved[it.code] || 'OK';
                saved[it.code] = cur;
                const rName = radioPrefix + it.code;
                const dis = readOnly ? 'disabled' : '';
                html += `<div class="chk-q-item">
                    <div class="chk-q-label">${it.label} <span class="req-star">*</span></div>
                    <div class="chk-radio-row">
                        <label class="chk-radio-opt">
                            <input type="radio" name="${rName}" value="OK" data-code="${it.code}" ${cur === 'OK' ? 'checked' : ''} ${dis}> OK
                        </label>
                        <label class="chk-radio-opt is-notok">
                            <input type="radio" name="${rName}" value="NOT OK" data-code="${it.code}" ${cur === 'NOT OK' ? 'checked' : ''} ${dis}> NOT OK
                        </label>
                        <label class="chk-radio-opt is-na">
                            <input type="radio" name="${rName}" value="NOT APPLICABLE" data-code="${it.code}" ${cur === 'NOT APPLICABLE' ? 'checked' : ''} ${dis}> NOT APPLICABLE
                        </label>
                    </div>
                </div>`;
            });
        });

        html += `</div>`;
        container.innerHTML = html;

        function syncHidden() {
            const out = {};
            let ok = 0, notOk = 0, na = 0;
            container.querySelectorAll('input[type="radio"]:checked').forEach(r => {
                const c = r.getAttribute('data-code');
                const v = r.value;
                out[c] = v;
                if (v === 'OK') ok++;
                else if (v === 'NOT OK') notOk++;
                else na++;
            });
            hiddenInp.value = JSON.stringify(out);
            const st = document.getElementById(radioPrefix + 'stats');
            if (st) st.innerHTML = `<span style="color:#059669;">${ok} OK</span> &bull; <span style="color:#dc2626;">${notOk} NOT OK</span> &bull; <span>${na} N/A</span>`;
        }

        container.querySelectorAll('input[type="radio"]').forEach(r => r.addEventListener('change', syncHidden));
        const btnAll = document.getElementById(radioPrefix + 'setAll');
        if (btnAll) {
            btnAll.addEventListener('click', () => {
                container.querySelectorAll('input[type="radio"][value="OK"]').forEach(r => { r.checked = true; });
                syncHidden();
            });
        }
        syncHidden();
    };
})();
