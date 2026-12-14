/* ============================================
   USER MANAGEMENT MODERN JAVASCRIPT
   PT. Teras Teknik Perdana
   Version: 3.0 - Modern UI/UX Glassmorph
   ============================================ */

let dataTable;

$(document).ready(function() {
    initializeDataTable();
    setupEventListeners();
    autoHideAlerts();
});

function initializeDataTable() {
    if ($.fn.DataTable && $('#usersTable').length > 0) {
        if ($.fn.DataTable.isDataTable('#usersTable')) {
            $('#usersTable').DataTable().destroy();
        }
        
        dataTable = $('#usersTable').DataTable({
            responsive: true,
            language: {
                search: "Cari:",
                lengthMenu: "Tampilkan _MENU_ data",
                info: "Menampilkan _START_ sampai _END_ dari _TOTAL_ data",
                infoEmpty: "Tidak ada data",
                infoFiltered: "(difilter dari _MAX_ total data)",
                zeroRecords: "Tidak ditemukan data yang cocok",
                emptyTable: "Tidak ada data",
                paginate: {
                    first: "Pertama",
                    previous: "Sebelumnya",
                    next: "Selanjutnya",
                    last: "Terakhir"
                }
            },
            columnDefs: [
                { orderable: false, targets: [8] },
                { searchable: false, targets: [0] }
            ],
            order: [[1, 'asc']],
            pageLength: 10,
            lengthMenu: [[10, 25, 50, 100, -1], [10, 25, 50, 100, "Semua"]]
        });

        // Fixed Row Numbering (Standard DataTables way)
        dataTable.on('order.dt search.dt', function () {
            let i = 1;
            dataTable.cells(null, 0, { search: 'applied', order: 'applied' }).every(function (cell) {
                this.data(i++);
            });
        }).draw();
    }
}

function setupEventListeners() {
    // Search input
    let searchTimeout;
    $('#searchInput').on('input', function() {
        clearTimeout(searchTimeout);
        searchTimeout = setTimeout(() => {
            if (dataTable) {
                dataTable.search($(this).val()).draw();
            }
        }, 300);
    });
    
    // Role filter
    $('#roleFilter').on('change', function() {
        if (dataTable) {
            dataTable.column(4).search($(this).val()).draw();
        }
        $('.stat-card-modern').removeClass('active');
    });
    
    // Status filter
    $('#statusFilter').on('change', function() {
        if (dataTable) {
            dataTable.column(5).search($(this).val()).draw();
        }
        $('.stat-card-modern').removeClass('active');
    });
    
    // Reset filters
    $('#resetFiltersBtn').on('click', function() {
        resetFilters();
    });
    
    // Stat cards
    $('.stat-card-modern').on('click', function() {
        const filter = $(this).data('filter');
        applyStatFilter(filter);
        $('.stat-card-modern').removeClass('active');
        $(this).addClass('active');
    });
}

function applyStatFilter(filter) {
    if (!filter || !dataTable) return;
    
    if (filter === 'all') {
        dataTable.search('').columns().search('').draw();
        $('#roleFilter').val('');
        $('#statusFilter').val('');
        $('#searchInput').val('');
    } else if (filter.startsWith('role:')) {
        const role = filter.replace('role:', '').split(',')[0];
        dataTable.column(4).search(role).draw();
        $('#roleFilter').val(role);
        $('#statusFilter').val('');
    } else if (filter.startsWith('status:')) {
        const status = filter.replace('status:', '');
        dataTable.column(5).search(status).draw();
        $('#statusFilter').val(status);
        $('#roleFilter').val('');
    } else if (filter === 'verified:false') {
        dataTable.column(6).search('Pending').draw();
        $('#roleFilter').val('');
        $('#statusFilter').val('');
    }
}

/**
 * Show User Detail Modal
 * This function was requested to be fixed
 */
function showUserDetail(userId) {
    const user = USER_DATA.find(u => u.id_user == userId);
    if (!user) {
        showToast('error', 'Data pengguna tidak ditemukan');
        return;
    }

    const modal = new bootstrap.Modal(document.getElementById('detailUserModal'));
    const content = document.getElementById('detailUserContent');
    const editBtn = document.getElementById('editUserBtn');

    // Populate Modal Content
    const initials = user.nama_lengkap.split(' ').map(n => n[0]).join('').substring(0, 2).toUpperCase();
    const avatarHtml = user.foto_url 
        ? `<img src="${user.foto_url}" alt="${user.nama_lengkap}" style="width:100%; height:100%; object-fit:cover;">`
        : `<span>${initials}</span>`;

    content.innerHTML = `
        <div class="user-detail-header-modern">
            <div class="user-detail-avatar-modern">${avatarHtml}</div>
            <div class="user-detail-info-modern">
                <h3>${escapeHtml(user.nama_lengkap)}</h3>
                <p>@${escapeHtml(user.username)}</p>
                <div class="mt-2">
                    <span class="role-badge-modern role-${user.role.toLowerCase().replace(/ /g, '-')}">${user.role}</span>
                    <span class="status-badge-modern status-${user.status.toLowerCase()} ml-2">${user.status}</span>
                </div>
            </div>
        </div>
        <div class="detail-grid-modern">
            <div class="detail-item-modern">
                <label><i class="fas fa-envelope me-1"></i> Email</label>
                <span>${escapeHtml(user.email) || '-'}</span>
            </div>
            <div class="detail-item-modern">
                <label><i class="fas fa-id-card me-1"></i> NIK / ID</label>
                <span>${escapeHtml(user.nik) || '-'}</span>
            </div>
            <div class="detail-item-modern">
                <label><i class="fas fa-briefcase me-1"></i> Jabatan</label>
                <span>${escapeHtml(user.jabatan) || '-'}</span>
            </div>
            <div class="detail-item-modern">
                <label><i class="fas fa-phone me-1"></i> Handphone</label>
                <span>${escapeHtml(user.handphone) || '-'}</span>
            </div>
            <div class="detail-item-modern">
                <label><i class="fas fa-calendar-alt me-1"></i> Terdaftar</label>
                <span>${user.created_at || '-'}</span>
            </div>
            <div class="detail-item-modern">
                <label><i class="fas fa-clock me-1"></i> Login Terakhir</label>
                <span>${user.last_login || '-'}</span>
            </div>
        </div>
    `;

    if (editBtn) {
        editBtn.href = `/modules/user/edit.php?id=${userId}`;
        editBtn.style.display = 'inline-block';
    }

    modal.show();
}

/**
 * Confirm user deletion
 */
function confirmDeleteUser(userId, username, csrfToken) {
    Swal.fire({
        title: 'Hapus User?',
        text: `Anda akan menghapus user "@${username}". Tindakan ini tidak dapat dibatalkan!`,
        icon: 'warning',
        showCancelButton: true,
        confirmButtonColor: '#ef4444',
        cancelButtonColor: '#64748b',
        confirmButtonText: 'Ya, Hapus!',
        cancelButtonText: 'Batal',
        reverseButtons: true
    }).then((result) => {
        if (result.isConfirmed) {
            window.location.href = `/modules/user/delete.php?id=${userId}&csrf_token=${csrfToken}`;
        }
    });
}

function resetFilters() {
    if (dataTable) {
        dataTable.search('').columns().search('').draw();
    }
    $('#searchInput').val('');
    $('#roleFilter').val('');
    $('#statusFilter').val('');
    $('.stat-card-modern').removeClass('active');
    $('.stat-total').addClass('active');
    showToast('success', 'Semua filter telah direset');
}

function autoHideAlerts() {
    setTimeout(function() {
        $('.alert').fadeOut(500, function() {
            $(this).remove();
        });
    }, 5000);
}

function showToast(type, message) {
    Swal.fire({
        icon: type,
        title: message,
        toast: true,
        position: 'top-end',
        showConfirmButton: false,
        timer: 3000,
        timerProgressBar: true
    });
}

function escapeHtml(text) {
    if (!text) return '';
    const div = document.createElement('div');
    div.textContent = text;
    return div.innerHTML;
}

function toggleTheme() {
    const html = document.documentElement;
    const currentTheme = html.getAttribute('data-theme');
    const newTheme = currentTheme === 'dark' ? 'light' : 'dark';
    
    html.setAttribute('data-theme', newTheme);
    document.cookie = `dark_mode=${newTheme === 'dark' ? 'enabled' : 'disabled'}; path=/; max-age=${30*24*60*60}`;
    
    const themeToggle = document.querySelector('.theme-toggle');
    if (themeToggle) {
        const icon = themeToggle.querySelector('i');
        const text = themeToggle.querySelector('span');
        if (newTheme === 'dark') {
            icon.className = 'fas fa-sun';
            text.textContent = 'Light Mode';
        } else {
            icon.className = 'fas fa-moon';
            text.textContent = 'Dark Mode';
        }
    }
}