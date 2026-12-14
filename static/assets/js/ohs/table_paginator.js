/* ============================================================================
 * HSE Management System by zeroharm.tech — UNIFIED TABLE PAGINATOR (Matches Hazard Report Pagination 1:1)
 * Renders: Show [10|25|50|100] entries + "Showing X to Y of Z entries"
 *          + [Prev | 1 | 2 | 3 | 4 | 5 | ... | N | Next]
 * Works seamlessly with Quick Filter, Category Pills, and Column Sorting
 * by reading a `data-filtered="0"` flag on rows instead of fighting display:none.
 * ============================================================================ */
(function () {
    if (window.TerasTablePaginator) return;

    const style = document.createElement('style');
    style.textContent = `
        .tp-top-bar {
            display: flex; align-items: center; justify-content: space-between;
            padding: 10px 20px; border-bottom: 1px solid #f1f5f9; background: #fff;
            font-size: 13px; color: #475569; gap: 10px; flex-wrap: wrap;
        }
        .tp-length-wrap { display: inline-flex; align-items: center; gap: 8px; }
        .tp-length-select {
            height: 32px; padding: 0 10px; border: 1px solid #cbd5e1; border-radius: 6px;
            background: #fff; color: #0f172a; font-size: 13px; font-weight: 500; cursor: pointer;
        }
        .tp-footer-bar {
            display: flex; align-items: center; justify-content: space-between;
            padding: 14px 20px; border-top: 1px solid #e5e7eb; background: #fff;
            font-size: 13px; color: #475569; gap: 12px; flex-wrap: wrap;
        }
        .tp-info { color: #64748b; font-size: 13px; }
        .tp-pager {
            display: inline-flex; align-items: center; border-radius: 8px;
            overflow: hidden; border: 1px solid #d1d5db; background: #fff;
        }
        .tp-btn {
            min-width: 36px; height: 34px; padding: 0 12px; border: none;
            border-right: 1px solid #e2e8f0; background: #fff; color: #2563eb;
            font-size: 13px; font-weight: 500; cursor: pointer;
            display: inline-flex; align-items: center; justify-content: center;
            transition: background .12s ease, color .12s ease;
        }
        .tp-btn:last-child { border-right: none; }
        .tp-btn:hover:not(:disabled):not(.active):not(.ellipsis) { background: #eff6ff; color: #1d4ed8; }
        .tp-btn.active { background: #0d6efd; color: #ffffff; font-weight: 600; border-color: #0d6efd; }
        .tp-btn:disabled, .tp-btn.disabled {
            background: #f1f5f9; color: #94a3b8; cursor: not-allowed;
        }
        .tp-btn.ellipsis {
            background: #f1f5f9; color: #64748b; cursor: default; pointer-events: none;
        }
    `;
    document.head.appendChild(style);

    class TerasTablePaginator {
        constructor(tableSelector, opts) {
            this.table = document.querySelector(tableSelector);
            if (!this.table) return;
            this.tbody = this.table.querySelector('tbody');
            this.opts = Object.assign({ pageSize: 25, rowSelector: 'tr' }, opts || {});
            this.pageSize = this.opts.pageSize;
            this.currentPage = 1;

            this._buildBars();
            this.render(true);
        }

        _buildBars() {
            const wrap = this.table.closest('.in-table-wrap, .insp-table-wrap, .table-responsive') || this.table.parentElement;

            this.topBar = document.createElement('div');
            this.topBar.className = 'tp-top-bar';
            this.topBar.innerHTML = `
                <div class="tp-length-wrap">
                    <span>Show</span>
                    <select class="tp-length-select">
                        <option value="10">10</option>
                        <option value="25" selected>25</option>
                        <option value="50">50</option>
                        <option value="100">100</option>
                    </select>
                    <span>entries</span>
                </div>
                <div class="tp-top-info" style="font-size:12.5px;color:#64748b;"></div>
            `;
            const sel = this.topBar.querySelector('select');
            sel.value = String(this.pageSize);
            sel.addEventListener('change', () => {
                this.pageSize = parseInt(sel.value, 10) || 25;
                this.currentPage = 1;
                this.render();
            });
            wrap.parentNode.insertBefore(this.topBar, wrap);

            this.footerBar = document.createElement('div');
            this.footerBar.className = 'tp-footer-bar';
            this.footerBar.innerHTML = `<div class="tp-info"></div><div class="tp-pager"></div>`;
            wrap.parentNode.insertBefore(this.footerBar, wrap.nextSibling);
        }

        getAllRows() {
            return Array.from(this.tbody.querySelectorAll(this.opts.rowSelector)).filter(tr => {
                return !(tr.children.length === 1 && tr.children[0].hasAttribute('colspan'));
            });
        }

        render(resetToFirst) {
            if (!this.tbody) return;
            if (resetToFirst) this.currentPage = 1;

            const allRows = this.getAllRows();
            const matching = allRows.filter(tr => tr.getAttribute('data-filtered') !== '0');
            const total = matching.length;
            const totalPages = Math.max(1, Math.ceil(total / this.pageSize));
            if (this.currentPage > totalPages) this.currentPage = totalPages;

            const startIdx = (this.currentPage - 1) * this.pageSize;
            const endIdx = Math.min(startIdx + this.pageSize, total);

            allRows.forEach(tr => { tr.style.display = 'none'; });
            for (let i = startIdx; i < endIdx; i++) {
                matching[i].style.display = '';
            }

            const infoTxt = total === 0
                ? 'Showing 0 to 0 of 0 entries'
                : `Showing ${startIdx + 1} to ${endIdx} of ${total} entries`;
            this.footerBar.querySelector('.tp-info').textContent = infoTxt;
            this.topBar.querySelector('.tp-top-info').textContent = total > 0 ? `Page ${this.currentPage} of ${totalPages}` : '';

            const pager = this.footerBar.querySelector('.tp-pager');
            pager.innerHTML = '';

            const mkBtn = (label, page, cls, disabled) => {
                const b = document.createElement('button');
                b.type = 'button';
                b.className = 'tp-btn' + (cls ? ' ' + cls : '');
                b.textContent = label;
                if (disabled) b.disabled = true;
                else if (page !== null) {
                    b.addEventListener('click', () => {
                        this.currentPage = page;
                        this.render();
                        this.topBar.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
                    });
                }
                pager.appendChild(b);
            };

            mkBtn('Prev', this.currentPage - 1, '', this.currentPage <= 1);

            const pages = [];
            if (totalPages <= 7) {
                for (let p = 1; p <= totalPages; p++) pages.push(p);
            } else {
                pages.push(1);
                let left = Math.max(2, this.currentPage - 1);
                let right = Math.min(totalPages - 1, this.currentPage + 1);
                if (this.currentPage <= 4) { left = 2; right = 5; }
                else if (this.currentPage >= totalPages - 3) { left = totalPages - 4; right = totalPages - 1; }
                if (left > 2) pages.push('...');
                for (let p = left; p <= right; p++) pages.push(p);
                if (right < totalPages - 1) pages.push('...');
                pages.push(totalPages);
            }

            pages.forEach(p => {
                if (p === '...') mkBtn('...', null, 'ellipsis', false);
                else mkBtn(String(p), p, p === this.currentPage ? 'active' : '', false);
            });

            mkBtn('Next', this.currentPage + 1, '', this.currentPage >= totalPages);
        }
    }

    window.TerasTablePaginator = TerasTablePaginator;
})();
