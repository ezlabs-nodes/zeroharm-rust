/* ============================================================================
 * HSE Management System by zeroharm.tech — UNIFIED TOP REPORTERS LEADERBOARD MODAL (1:1 HAZARD REPORT STYLE)
 * Clean monochrome view with Month, Year, Date Range filters, 3 KPI cards,
 * ranked progress bars, and "View ->" quick-filter drill-down.
 * ============================================================================ */
(function () {
    if (window.openTerasTopReportersModal) return;

    const style = document.createElement('style');
    style.textContent = `
        .trm-backdrop { position:fixed; inset:0; background:rgba(15,23,42,0.52); z-index:1150; display:none; align-items:center; justify-content:center; padding:16px; }
        .trm-backdrop.open { display:flex; }
        .trm-modal { width:100%; max-width:860px; background:#fff; border-radius:16px; box-shadow:0 24px 60px rgba(15,23,42,0.28); overflow:hidden; display:flex; flex-direction:column; max-height:90vh; font-family:'Inter',-apple-system,sans-serif; }
        .trm-hdr { padding:18px 24px 14px; border-bottom:1px solid #f1f5f9; display:flex; align-items:flex-start; justify-content:space-between; gap:12px; }
        .trm-hdr h5 { margin:0; font-size:16px; font-weight:800; color:#0f172a; }
        .trm-hdr p { margin:3px 0 0; font-size:12.5px; color:#64748b; }
        .trm-close { border:none; background:transparent; font-size:22px; line-height:1; color:#64748b; cursor:pointer; padding:2px 6px; }
        .trm-close:hover { color:#0f172a; }
        .trm-body { padding:16px 24px 20px; overflow-y:auto; }
        .trm-filters { display:flex; gap:10px; align-items:flex-end; flex-wrap:wrap; margin-bottom:14px; }
        .trm-fg { display:flex; flex-direction:column; gap:4px; }
        .trm-fg label { font-size:11.5px; font-weight:600; color:#64748b; margin:0; }
        .trm-fg select, .trm-fg input[type="date"] { height:36px; border:1px solid #e2e8f0; border-radius:8px; padding:0 10px; font-size:12.5px; color:#0f172a; background:#fff; }
        .trm-range { display:flex; align-items:center; gap:6px; }
        .trm-btn-flt { height:36px; padding:0 16px; border:none; border-radius:8px; background:#0f172a; color:#fff; font-size:12.5px; font-weight:700; cursor:pointer; }
        .trm-btn-flt:hover { background:#1e293b; }
        .trm-btn-rst { height:36px; padding:0 14px; border:1px solid #cbd5e1; border-radius:8px; background:#fff; color:#475569; font-size:12.5px; font-weight:600; cursor:pointer; }
        .trm-btn-rst:hover { background:#f8fafc; }
        .trm-kpis { display:grid; grid-template-columns:repeat(3,1fr); gap:12px; margin-bottom:16px; }
        @media (max-width:600px){ .trm-kpis { grid-template-columns:1fr; } }
        .trm-kpi { border:1px solid #e5e7eb; border-radius:10px; padding:12px 16px; background:#fff; }
        .trm-kpi-l { font-size:10.5px; font-weight:700; text-transform:uppercase; letter-spacing:.04em; color:#64748b; }
        .trm-kpi-v { font-size:22px; font-weight:800; color:#0f172a; margin-top:2px; }
        .trm-tbl-wrap { max-height:360px; overflow-y:auto; border-top:1px solid #f1f5f9; }
        .trm-tbl { width:100%; border-collapse:collapse; font-size:12.5px; }
        .trm-tbl th { position:sticky; top:0; z-index:2; background:#fff; padding:10px 10px; font-size:10.5px; font-weight:700; text-transform:uppercase; letter-spacing:.04em; color:#64748b; border-bottom:1px solid #e5e7eb; text-align:left; }
        .trm-tbl th.c, .trm-tbl td.c { text-align:center; }
        .trm-tbl td { padding:12px 10px; border-bottom:1px solid #f1f5f9; vertical-align:middle; color:#0f172a; }
        .trm-tbl tbody tr:hover { background:#f8fafc; }
        .trm-rk { display:inline-flex; align-items:center; justify-content:center; width:28px; height:28px; border-radius:7px; font-size:11.5px; font-weight:800; background:#f1f5f9; color:#475569; }
        .trm-rk.top3 { background:#0f172a; color:#fff; }
        .trm-bar-bg { width:64px; height:4px; background:#e2e8f0; border-radius:999px; margin:4px auto 0; overflow:hidden; }
        .trm-bar-fill { height:100%; background:#0f172a; border-radius:999px; }
        .trm-view-btn { padding:5px 12px; border:1px solid #cbd5e1; border-radius:7px; background:#fff; color:#0f172a; font-size:12px; font-weight:600; cursor:pointer; white-space:nowrap; }
        .trm-view-btn:hover { background:#0f172a; color:#fff; border-color:#0f172a; }
    `;
    document.head.appendChild(style);

    const wrap = document.createElement('div');
    wrap.className = 'trm-backdrop';
    wrap.id = 'terasTopReportersBackdrop';
    wrap.innerHTML = `
        <div class="trm-modal">
            <div class="trm-hdr">
                <div>
                    <h5 id="trmTitle">Top Reporters</h5>
                    <p>Leaderboard ranking by reporter &mdash; clean monochrome view</p>
                </div>
                <button type="button" class="trm-close" onclick="closeTerasTopReportersModal()" aria-label="Close">&times;</button>
            </div>
            <div class="trm-body">
                <div class="trm-filters">
                    <div class="trm-fg" style="min-width:130px;flex:1;">
                        <label>Month</label>
                        <select id="trmMonth">
                            <option value="">All Months</option>
                            <option value="01">Januari</option><option value="02">Februari</option><option value="03">Maret</option>
                            <option value="04">April</option><option value="05">Mei</option><option value="06">Juni</option>
                            <option value="07">Juli</option><option value="08">Agustus</option><option value="09">September</option>
                            <option value="10">Oktober</option><option value="11">November</option><option value="12">Desember</option>
                        </select>
                    </div>
                    <div class="trm-fg" style="min-width:105px;">
                        <label>Year</label>
                        <select id="trmYear"><option value="">All Years</option></select>
                    </div>
                    <div class="trm-fg" style="flex:1.8;min-width:250px;">
                        <label>Date Range (e.g., 1&ndash;30)</label>
                        <div class="trm-range">
                            <input type="date" id="trmFrom" style="flex:1;">
                            <span style="font-size:12px;color:#64748b;">to</span>
                            <input type="date" id="trmTo" style="flex:1;">
                        </div>
                    </div>
                    <div style="display:flex;gap:6px;">
                        <button type="button" class="trm-btn-flt" id="trmApplyBtn">Filter</button>
                        <button type="button" class="trm-btn-rst" id="trmResetBtn">Reset</button>
                    </div>
                </div>

                <div class="trm-kpis">
                    <div class="trm-kpi"><div class="trm-kpi-l">ACTIVE REPORTERS</div><div class="trm-kpi-v" id="trmKpi1">0</div></div>
                    <div class="trm-kpi"><div class="trm-kpi-l">TOTAL REPORTED</div><div class="trm-kpi-v" id="trmKpi2">0</div></div>
                    <div class="trm-kpi"><div class="trm-kpi-l" id="trmKpi3Lbl">CLOSURE RATE</div><div class="trm-kpi-v" id="trmKpi3">0%</div></div>
                </div>

                <div class="trm-tbl-wrap">
                    <table class="trm-tbl">
                        <thead>
                            <tr>
                                <th class="c" style="width:58px;">RANK</th>
                                <th>REPORTED BY</th>
                                <th>AREA / PROJECT</th>
                                <th class="c" style="width:95px;">TOTAL</th>
                                <th class="c" style="width:95px;" id="trmCol1Lbl">METRIC 1</th>
                                <th class="c" style="width:85px;" id="trmCol2Lbl">METRIC 2</th>
                                <th class="c" style="width:90px;">ACTION</th>
                            </tr>
                        </thead>
                        <tbody id="trmTbody"></tbody>
                    </table>
                </div>
            </div>
        </div>
    `;
    document.body.appendChild(wrap);
    wrap.addEventListener('click', e => { if (e.target === wrap) closeTerasTopReportersModal(); });

    let cfg = null;

    function esc(s) {
        return String(s || '').replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;').replace(/'/g,'&#39;');
    }

    function renderLeaderboard() {
        if (!cfg) return;
        const m = document.getElementById('trmMonth').value;
        const y = document.getElementById('trmYear').value;
        const df = document.getElementById('trmFrom').value;
        const dt = document.getElementById('trmTo').value;

        const filtered = (cfg.records || []).filter(r => {
            const d = String(r.date || '').slice(0, 10);
            if (y && d.slice(0, 4) !== y) return false;
            if (m && d.slice(5, 7) !== m) return false;
            if (df && d && d < df) return false;
            if (dt && d && d > dt) return false;
            return true;
        });

        const byRep = new Map();
        let sumM2 = 0, sumM1 = 0;
        filtered.forEach(r => {
            const name = String(r.reporter || 'Unknown').trim() || 'Unknown';
            const key = name.toLowerCase();
            if (!byRep.has(key)) byRep.set(key, { name, area: r.area || '—', total: 0, m1: 0, m2: 0 });
            const cur = byRep.get(key);
            cur.total += 1;
            cur.m1 += Number(r.m1 || 0);
            cur.m2 += Number(r.m2 || 0);
            if (cur.area === '—' && r.area) cur.area = r.area;
            sumM1 += Number(r.m1 || 0);
            sumM2 += Number(r.m2 || 0);
        });

        const list = Array.from(byRep.values()).sort((a, b) => b.total - a.total || a.name.localeCompare(b.name));
        const maxVal = list.length ? list[0].total : 1;

        document.getElementById('trmKpi1').textContent = list.length.toLocaleString();
        document.getElementById('trmKpi2').textContent = filtered.length.toLocaleString();
        if (cfg.kpi3Mode === 'sum1') {
            document.getElementById('trmKpi3').textContent = sumM1.toLocaleString();
        } else {
            const pct = filtered.length > 0 ? ((sumM2 / filtered.length) * 100).toFixed(1) + '%' : '0%';
            document.getElementById('trmKpi3').textContent = pct;
        }

        const tb = document.getElementById('trmTbody');
        if (!list.length) {
            tb.innerHTML = '<tr><td colspan="7" class="c" style="padding:32px;color:#64748b;">No records match the selected period.</td></tr>';
            return;
        }
        tb.innerHTML = list.map((it, idx) => {
            const rk = String(idx + 1).padStart(2, '0');
            const pctW = Math.max(6, Math.round((it.total / maxVal) * 100));
            return `<tr>
                <td class="c"><span class="trm-rk ${idx < 3 ? 'top3' : ''}">${rk}</span></td>
                <td style="font-weight:700;color:#0f172a;">${esc(it.name)}</td>
                <td style="color:#64748b;font-size:12px;">${esc(it.area)}</td>
                <td class="c">
                    <div style="font-weight:800;color:#0f172a;">${it.total.toLocaleString()}</div>
                    <div class="trm-bar-bg"><div class="trm-bar-fill" style="width:${pctW}%;"></div></div>
                </td>
                <td class="c" style="color:#64748b;">${it.m1.toLocaleString()}</td>
                <td class="c" style="color:#64748b;">${it.m2.toLocaleString()}</td>
                <td class="c"><button type="button" class="trm-view-btn" data-rep="${esc(it.name)}">View &rarr;</button></td>
            </tr>`;
        }).join('');

        tb.querySelectorAll('.trm-view-btn').forEach(btn => {
            btn.addEventListener('click', () => {
                const nm = btn.getAttribute('data-rep') || '';
                closeTerasTopReportersModal();
                if (cfg && typeof cfg.onView === 'function') cfg.onView(nm);
            });
        });
    }

    document.getElementById('trmApplyBtn').addEventListener('click', renderLeaderboard);
    document.getElementById('trmResetBtn').addEventListener('click', () => {
        ['trmMonth', 'trmYear', 'trmFrom', 'trmTo'].forEach(id => { document.getElementById(id).value = ''; });
        renderLeaderboard();
    });

    window.openTerasTopReportersModal = function (options) {
        cfg = options || {};
        document.getElementById('trmTitle').textContent = cfg.title || 'Top Reporters';
        document.getElementById('trmKpi3Lbl').textContent = cfg.kpi3Label || 'CLOSURE RATE';
        document.getElementById('trmCol1Lbl').textContent = cfg.col1Label || 'HIGH / ISSUE';
        document.getElementById('trmCol2Lbl').textContent = cfg.col2Label || 'CLOSED';

        const yrs = new Set();
        (cfg.records || []).forEach(r => {
            const y = String(r.date || '').slice(0, 4);
            if (/^\d{4}$/.test(y)) yrs.add(y);
        });
        const ySel = document.getElementById('trmYear');
        ySel.innerHTML = '<option value="">All Years</option>' + Array.from(yrs).sort().reverse().map(y => `<option value="${y}">${y}</option>`).join('');
        ['trmMonth', 'trmYear', 'trmFrom', 'trmTo'].forEach(id => { document.getElementById(id).value = ''; });

        renderLeaderboard();
        wrap.classList.add('open');
    };

    window.closeTerasTopReportersModal = function () {
        wrap.classList.remove('open');
    };
})();
