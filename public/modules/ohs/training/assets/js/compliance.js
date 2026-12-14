// ================================================
// Training Compliance - JavaScript (TERAS360 V1)
// ================================================

$(document).ready(function() {

    // ---- Initialize DataTables ----
    if ($('#employeeTable').length && $('#employeeTable tbody tr').length > 0) {
        var tEmp = $('#employeeTable').DataTable({
            pageLength: 10,
            lengthMenu: [[10, 25, 50, -1], [10, 25, 50, "All"]],
            order: [[7, 'asc']],
            responsive: true,
            autoWidth: false,
            columnDefs: [{ targets: [0], orderable: false }],
            language: {
                search: "_INPUT_",
                searchPlaceholder: "Cari karyawan...",
                lengthMenu: "_MENU_ per halaman",
                info: "Menampilkan _START_ - _END_ dari _TOTAL_ data",
                infoEmpty: "Tidak ada data",
                zeroRecords: "Data tidak ditemukan",
                paginate: {
                    next: '<i class="fas fa-chevron-right"></i>',
                    previous: '<i class="fas fa-chevron-left"></i>'
                }
            }
        });
        tEmp.on('order.dt search.dt', function () {
            let i = 1;
            tEmp.cells(null, 0, { search: 'applied', order: 'applied' }).every(function (cell) {
                this.data(i++);
            });
        }).draw();
    }

    if ($('#trainingStatsTable').length && $('#trainingStatsTable tbody tr').length > 0) {
        var tStats = $('#trainingStatsTable').DataTable({
            pageLength: 5,
            lengthMenu: [[5, 10, 25, 50, -1], [5, 10, 25, 50, "All"]],
            order: [[7, 'asc']],
            responsive: true,
            autoWidth: false,
            columnDefs: [{ targets: [0], orderable: false }],
            language: {
                search: "_INPUT_",
                searchPlaceholder: "Cari training...",
                lengthMenu: "_MENU_ per halaman",
                info: "Menampilkan _START_ - _END_ dari _TOTAL_ data",
                paginate: {
                    next: '<i class="fas fa-chevron-right"></i>',
                    previous: '<i class="fas fa-chevron-left"></i>'
                }
            }
        });
        tStats.on('order.dt search.dt', function () {
            let i = 1;
            tStats.cells(null, 0, { search: 'applied', order: 'applied' }).every(function (cell) {
                this.data(i++);
            });
        }).draw();
    }

    if ($('#positionTable').length && $('#positionTable tbody tr').length > 0) {
        var tPos = $('#positionTable').DataTable({
            pageLength: 5,
            lengthMenu: [[5, 10, 25, 50, -1], [5, 10, 25, 50, "All"]],
            order: [[4, 'asc']],
            responsive: true,
            autoWidth: false,
            columnDefs: [{ targets: [0], orderable: false }],
            language: {
                search: "_INPUT_",
                searchPlaceholder: "Cari posisi...",
                lengthMenu: "_MENU_ per halaman",
                info: "Menampilkan _START_ - _END_ dari _TOTAL_ data",
                paginate: {
                    next: '<i class="fas fa-chevron-right"></i>',
                    previous: '<i class="fas fa-chevron-left"></i>'
                }
            }
        });
        tPos.on('order.dt search.dt', function () {
            let i = 1;
            tPos.cells(null, 0, { search: 'applied', order: 'applied' }).every(function (cell) {
                this.data(i++);
            });
        }).draw();
    }

    // ---- Modal: Employee Detail ----
    $('#detailModal').on('show.bs.modal', function (event) {
        var button = $(event.relatedTarget);
        var employee = button.data('employee');
        var modal = $(this);

        var complianceColor = employee.compliance >= 80 ? '#28a745' : (employee.compliance >= 60 ? '#ffc107' : '#dc3545');
        var statusText = employee.compliance >= 80 ? 'GOOD' : (employee.compliance >= 60 ? 'WARNING' : 'CRITICAL');
        var statusBg = employee.compliance >= 80 ? '#d1fae5' : (employee.compliance >= 60 ? '#fef3c7' : '#fee2e2');
        var statusFg = employee.compliance >= 80 ? '#047857' : (employee.compliance >= 60 ? '#b45309' : '#be123c');

        var html = '<div style="padding:4px;">';

        // Header info
        html += '<div style="background:#f8fafc;border-radius:12px;padding:16px;margin-bottom:16px;border:1px solid #e2e8f0;text-align:center;">';
        html += '<div style="display:flex;flex-direction:column;align-items:center;gap:10px;">';
        html += '<div>';
        html += '<h5 style="margin:0;color:#1e293b;font-weight:700;">' + (employee.name || 'Unknown') + '</h5>';
        html += '<span style="color:#64748b;font-size:13px;">ID: ' + (employee.id || 'N/A') + ' &nbsp;|&nbsp; ' + (employee.position || 'Unknown') + '</span>';
        html += '</div>';
        html += '<div>';
        html += '<div style="font-size:28px;font-weight:800;color:' + complianceColor + ';line-height:1;">' + (employee.compliance || 0) + '%</div>';
        html += '<span style="background:' + statusBg + ';color:' + statusFg + ';padding:3px 12px;border-radius:50px;font-size:11px;font-weight:700;display:inline-block;margin-top:6px;">' + statusText + '</span>';
        html += '</div></div>';

        // Progress bar
        html += '<div style="margin-top:12px;">';
        html += '<div style="display:flex;justify-content:space-between;font-size:12px;color:#64748b;margin-bottom:4px;">';
        html += '<span>Progress Training</span><span>' + (employee.completed || 0) + ' / ' + (employee.required || 0) + ' Training</span>';
        html += '</div>';
        html += '<div style="height:8px;background:#e2e8f0;border-radius:50px;overflow:hidden;">';
        html += '<div style="height:100%;width:' + (employee.compliance || 0) + '%;background:' + complianceColor + ';border-radius:50px;transition:width 0.6s;"></div>';
        html += '</div></div>';
        html += '</div>';

        // Training Table
        html += '<h6 style="font-weight:700;color:#1e293b;margin-bottom:10px;text-align:center;"><i class="fas fa-list-check" style="color:#f59e0b;margin-right:8px;"></i>Detail Training Wajib</h6>';

        if (employee.details && Object.keys(employee.details).length > 0) {
            html += '<div style="overflow-x:auto;">';
            html += '<table style="width:100%;border-collapse:collapse;font-size:13px;">';
            html += '<thead><tr style="background:#f8fafc;">';
            html += '<th style="padding:10px 12px;text-align:left;color:#64748b;font-weight:700;font-size:11px;text-transform:uppercase;border-bottom:2px solid #e2e8f0;">Training</th>';
            html += '<th style="padding:10px 12px;text-align:center;color:#64748b;font-weight:700;font-size:11px;text-transform:uppercase;border-bottom:2px solid #e2e8f0;">Status</th>';
            html += '<th style="padding:10px 12px;text-align:center;color:#64748b;font-weight:700;font-size:11px;text-transform:uppercase;border-bottom:2px solid #e2e8f0;">Tanggal</th>';
            html += '</tr></thead><tbody>';

            $.each(employee.details, function(training, info) {
                var isCompleted = info.status === 'Completed';
                var rowBg = isCompleted ? '#f0fdf4' : '#fff7ed';
                var statusStyle = isCompleted
                    ? 'background:#d1fae5;color:#047857;padding:3px 10px;border-radius:50px;font-size:11px;font-weight:700;'
                    : 'background:#fee2e2;color:#be123c;padding:3px 10px;border-radius:50px;font-size:11px;font-weight:700;';
                var icon = isCompleted ? '✓' : '⏳';
                html += '<tr style="background:' + rowBg + ';border-bottom:1px solid #e2e8f0;">';
                html += '<td style="padding:10px 12px;">' + icon + ' ' + training + '</td>';
                html += '<td style="padding:10px 12px;text-align:center;"><span style="' + statusStyle + '">' + info.status + '</span></td>';
                html += '<td style="padding:10px 12px;text-align:center;color:#64748b;">' + (info.date || '-') + '</td>';
                html += '</tr>';
            });

            html += '</tbody></table></div>';
        } else {
            html += '<div style="text-align:center;padding:20px;color:#94a3b8;"><i class="fas fa-inbox fa-2x" style="margin-bottom:8px;display:block;"></i>Tidak ada data training wajib</div>';
        }

        html += '</div>';

        modal.find('#modalBody').html(html);
    });

    // ---- Modal: Training Detail ----
    $('#trainingDetailModal').on('show.bs.modal', function (event) {
        var button = $(event.relatedTarget);
        var training = button.data('training');
        var modal = $(this);

        var catColors = {
            'Safety':    {bg:'#d1fae5', fg:'#047857'},
            'Technical': {bg:'#dbeafe', fg:'#1d4ed8'},
            'OJT':       {bg:'#fef3c7', fg:'#b45309'},
            'Induction': {bg:'#f3e8ff', fg:'#7e22ce'},
            'Other':     {bg:'#f1f5f9', fg:'#475569'}
        };
        var cat = training.category || 'Other';
        var cc = catColors[cat] || catColors['Other'];
        var rate = training.completion_rate || 0;
        var rateColor = rate >= 80 ? '#10b981' : (rate >= 60 ? '#f59e0b' : '#ef4444');

        var html = '<div style="padding:4px;">';

        // Header
        html += '<div style="background:#f8fafc;border-radius:12px;padding:16px;margin-bottom:16px;border:1px solid #e2e8f0;text-align:center;">';
        html += '<div style="display:flex;flex-direction:column;align-items:center;gap:8px;">';
        html += '<div><h5 style="margin:0 0 6px;color:#1e293b;font-weight:700;">' + (training.training_name || 'Unknown') + '</h5>';
        html += '<span style="background:' + cc.bg + ';color:' + cc.fg + ';padding:3px 12px;border-radius:6px;font-size:12px;font-weight:700;display:inline-block;">' + cat + '</span></div>';
        html += '<div style="margin-top:6px;"><div style="font-size:32px;font-weight:800;color:' + rateColor + ';line-height:1;">' + rate + '%</div>';
        html += '<div style="font-size:12px;color:#64748b;margin-top:4px;">Completion Rate</div></div>';
        html += '</div>';
        // Progress
        html += '<div style="margin-top:10px;height:8px;background:#e2e8f0;border-radius:50px;overflow:hidden;">';
        html += '<div style="height:100%;width:' + rate + '%;background:' + rateColor + ';border-radius:50px;"></div>';
        html += '</div></div>';

        // Stats grid
        html += '<div style="display:grid;grid-template-columns:repeat(3,1fr);gap:10px;margin-bottom:16px;">';
        var stats = [
            {label:'Wajib', val: training.required_count || 0, bg:'#f1f5f9', fg:'#1e293b'},
            {label:'Completed', val: training.completed_count || 0, bg:'#d1fae5', fg:'#047857'},
            {label:'Pending', val: training.pending_count || 0, bg:'#fee2e2', fg:'#be123c'}
        ];
        $.each(stats, function(i, s) {
            html += '<div style="background:' + s.bg + ';border-radius:10px;padding:14px;text-align:center;">';
            html += '<div style="font-size:24px;font-weight:800;color:' + s.fg + ';">' + s.val + '</div>';
            html += '<div style="font-size:11px;color:#64748b;font-weight:600;text-transform:uppercase;margin-top:2px;">' + s.label + '</div>';
            html += '</div>';
        });
        html += '</div>';

        // Completed employees
        if (training.employees_completed && training.employees_completed.length > 0) {
            html += '<h6 style="font-weight:700;color:#047857;margin-bottom:8px;text-align:center;"><i class="fas fa-check-circle" style="margin-right:6px;"></i>Sudah Training (' + training.employees_completed.length + ')</h6>';
            html += '<div style="max-height:150px;overflow-y:auto;border-radius:8px;border:1px solid #d1fae5;margin-bottom:14px;">';
            $.each(training.employees_completed.slice(0, 20), function(i, emp) {
                html += '<div style="padding:8px 12px;border-bottom:1px solid #f0fdf4;display:flex;justify-content:space-between;font-size:13px;">';
                html += '<span>' + (emp.name || 'Unknown') + ' <small style="color:#94a3b8;">(' + (emp.id || '-') + ')</small></span>';
                html += '<span style="color:#64748b;">' + (emp.date || '-') + '</span>';
                html += '</div>';
            });
            if (training.employees_completed.length > 20) {
                html += '<div style="padding:8px 12px;text-align:center;color:#94a3b8;font-size:12px;">... dan ' + (training.employees_completed.length - 20) + ' lainnya</div>';
            }
            html += '</div>';
        }

        // Pending employees
        if (training.employees_pending && training.employees_pending.length > 0) {
            html += '<h6 style="font-weight:700;color:#be123c;margin-bottom:8px;text-align:center;"><i class="fas fa-clock" style="margin-right:6px;"></i>Belum Training (' + training.employees_pending.length + ')</h6>';
            html += '<div style="max-height:150px;overflow-y:auto;border-radius:8px;border:1px solid #fee2e2;">';
            $.each(training.employees_pending.slice(0, 20), function(i, emp) {
                html += '<div style="padding:8px 12px;border-bottom:1px solid #fff5f5;display:flex;justify-content:space-between;font-size:13px;">';
                html += '<span>' + (emp.name || 'Unknown') + ' <small style="color:#94a3b8;">(' + (emp.id || '-') + ')</small></span>';
                html += '<span style="color:#64748b;font-size:12px;">' + (emp.position || '-') + '</span>';
                html += '</div>';
            });
            if (training.employees_pending.length > 20) {
                html += '<div style="padding:8px 12px;text-align:center;color:#94a3b8;font-size:12px;">... dan ' + (training.employees_pending.length - 20) + ' lainnya</div>';
            }
            html += '</div>';
        }

        html += '</div>';
        modal.find('#trainingDetailBody').html(html);
    });

    // ---- Modal: Recommendation Detail ----
    $('#recommendationModal').on('show.bs.modal', function (event) {
        var button = $(event.relatedTarget);
        var recommendation = button.data('recommendation');
        var modal = $(this);

        var count = recommendation.employees ? recommendation.employees.length : 0;
        var html = '<div style="padding:4px;">';
        html += '<div style="background:#fff7ed;border-radius:12px;padding:16px;margin-bottom:16px;border:1px solid #fed7aa;text-align:center;">';
        html += '<h5 style="margin:0 0 8px;font-weight:700;color:#1e293b;">' + (recommendation.training || 'Unknown') + '</h5>';
        html += '<div style="display:flex;justify-content:center;align-items:center;gap:8px;">';
        html += '<span style="background:#fef3c7;color:#b45309;padding:4px 14px;border-radius:50px;font-size:12px;font-weight:700;"><i class="fas fa-exclamation-triangle" style="margin-right:4px;"></i>' + count + ' karyawan membutuhkan</span>';
        html += '</div></div>';

        if (recommendation.employees && count > 0) {
            html += '<h6 style="font-weight:700;color:#1e293b;margin-bottom:8px;"><i class="fas fa-users" style="color:#f59e0b;margin-right:6px;"></i>Daftar Karyawan</h6>';
            html += '<div style="max-height:300px;overflow-y:auto;border-radius:8px;border:1px solid #e2e8f0;">';
            $.each(recommendation.employees, function(i, emp) {
                html += '<div style="padding:10px 14px;border-bottom:1px solid #f1f5f9;display:flex;justify-content:space-between;align-items:center;font-size:13px;">';
                html += '<div><span style="font-weight:600;color:#1e293b;">' + (emp.name || 'Unknown') + '</span>';
                html += ' <span style="color:#94a3b8;font-size:11px;">(' + (emp.id || '-') + ')</span></div>';
                html += '<span style="background:#f1f5f9;color:#475569;padding:3px 10px;border-radius:6px;font-size:11px;font-weight:600;">' + (emp.position || 'Unknown') + '</span>';
                html += '</div>';
            });
            html += '</div>';
        } else {
            html += '<p style="text-align:center;color:#94a3b8;padding:20px;">Tidak ada data karyawan</p>';
        }

        html += '</div>';
        modal.find('#recommendationBody').html(html);
    });

}); // end document.ready

// Global helper functions (called from onclick)
function showEmployeeDetails(employee) { /* handled via data-employee */ }
function showTrainingDetails(training) { /* handled via data-training */ }
function showRecommendationDetails(recommendation) { /* handled via data-recommendation */ }
