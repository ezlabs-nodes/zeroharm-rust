// ============================================
// JAVASCRIPT FUNCTIONS
// ============================================

// Confirm delete with SweetAlert
function confirmDelete(id) {
    Swal.fire({
        title: 'Hapus Data?',
        text: "Data insiden akan dihapus permanen!",
        icon: 'warning',
        showCancelButton: true,
        confirmButtonColor: '#dc2626',
        cancelButtonColor: '#64748b',
        confirmButtonText: 'Ya, Hapus!',
        cancelButtonText: 'Batal'
    }).then((result) => {
        if (result.isConfirmed) {
            window.location.href = 'delete.php?id=' + id;
        }
    });
}

// Toggle marker settings panel
function toggleMarkerSettings() {
    var panel = document.getElementById('markerSettingsPanel');
    if (panel) {
        panel.style.display = panel.style.display === 'none' || panel.style.display === '' ? 'block' : 'none';
    }
}

// Update marker preview
function updateMarkerPreview(part, axis, value) {
    var marker = document.getElementById('marker-' + part);
    if (marker) {
        marker.style[axis] = value + '%';
    }
}

// Update marker position
function updateMarker(part, axis, value) {
    var hiddenInput = document.getElementById(part + '_' + axis);
    if (hiddenInput) {
        hiddenInput.value = value;
    }
    var marker = document.getElementById('marker-' + part);
    if (marker) {
        marker.style[axis] = value + '%';
    }
    setTimeout(drawGuideLines, 100);
}

// Draw guide lines for diagram
function drawGuideLines() {
    var canvas = document.getElementById('guideCanvas');
    var wrapper = document.getElementById('diagramWrapper');
    
    if (!canvas || !wrapper) return;
    
    var ctx = canvas.getContext('2d');
    var wrapperRect = wrapper.getBoundingClientRect();
    
    canvas.width = wrapperRect.width;
    canvas.height = wrapperRect.height;
    canvas.style.width = wrapperRect.width + 'px';
    canvas.style.height = wrapperRect.height + 'px';
    
    ctx.clearRect(0, 0, canvas.width, canvas.height);
    
    var connections = [
        { marker: '#marker-head', legend: '#legend-head' },
        { marker: '#marker-eye', legend: '#legend-eye' },
        { marker: '#marker-shoulder', legend: '#legend-shoulder' },
        { marker: '#marker-arm', legend: '#legend-arm' },
        { marker: '#marker-torso', legend: '#legend-torso' },
        { marker: '#marker-waist', legend: '#legend-waist' },
        { marker: '#marker-back', legend: '#legend-back' },
        { marker: '#marker-hand', legend: '#legend-hand' },
        { marker: '#marker-leg', legend: '#legend-leg' },
        { marker: '#marker-foot', legend: '#legend-foot' }
    ];
    
    connections.forEach(function(conn) {
        var marker = document.querySelector(conn.marker);
        var legend = document.querySelector(conn.legend);
        
        if (marker && legend) {
            var markerRect = marker.getBoundingClientRect();
            var legendRect = legend.getBoundingClientRect();
            var currentWrapperRect = wrapper.getBoundingClientRect();
            
            var startX = markerRect.right - currentWrapperRect.left;
            var startY = markerRect.top + markerRect.height/2 - currentWrapperRect.top;
            var endX = legendRect.left - currentWrapperRect.left - 5;
            var endY = legendRect.top + legendRect.height/2 - currentWrapperRect.top;
            
            if (startX > 0 && startX < canvas.width && startY > 0 && startY < canvas.height &&
                endX > 0 && endX < canvas.width && endY > 0 && endY < canvas.height) {
                
                ctx.beginPath();
                ctx.moveTo(startX, startY);
                ctx.lineTo(endX, endY);
                ctx.strokeStyle = '#f59e0b';
                ctx.lineWidth = 2;
                ctx.setLineDash([6, 4]);
                ctx.stroke();
                
                var angle = Math.atan2(endY - startY, endX - startX);
                var arrowSize = 8;
                
                ctx.beginPath();
                ctx.moveTo(endX, endY);
                ctx.lineTo(endX - arrowSize * Math.cos(angle - 0.3), endY - arrowSize * Math.sin(angle - 0.3));
                ctx.lineTo(endX - arrowSize * Math.cos(angle + 0.3), endY - arrowSize * Math.sin(angle + 0.3));
                ctx.closePath();
                ctx.fillStyle = '#f59e0b';
                ctx.setLineDash([]);
                ctx.fill();
            }
        }
    });
}

// Show detail function
function showDetail(id) {
    var modalContent = document.getElementById('detailInsidenContent');
    if (!modalContent) return;
    
    modalContent.innerHTML = `
        <div class="text-center py-5">
            <div class="spinner-border text-primary" style="width: 50px; height: 50px;">
                <span class="visually-hidden">Loading...</span>
            </div>
            <p class="mt-3 text-muted">Memuat data insiden...</p>
        </div>
    `;
    
    var modalElement = document.getElementById('detailInsidenModal');
    if (!modalElement) return;
    
    var modal = new bootstrap.Modal(modalElement);
    modal.show();
    
    fetch('api_detail.php?id=' + id)
        .then(response => response.json())
        .then(result => {
            if (result.success && result.data) {
                displayDetailInModal(result.data);
            } else {
                modalContent.innerHTML = `
                    <div class="alert alert-danger m-3">
                        <i class="fas fa-exclamation-triangle me-2"></i>
                        ${result.message || 'Gagal memuat data insiden'}
                    </div>
                `;
            }
        })
        .catch(error => {
            console.error('Error:', error);
            modalContent.innerHTML = `
                <div class="alert alert-danger m-3">
                    <i class="fas fa-exclamation-triangle me-2"></i>
                    Terjadi kesalahan: ${error.message}
                </div>
            `;
        });
}

// Display detail in modal
function displayDetailInModal(data) {
    // Format tanggal
    const tglInsiden = data.tanggal_insiden_formatted || 
        (data.tanggal_insiden ? new Date(data.tanggal_insiden).toLocaleDateString('id-ID', {
            day: '2-digit', month: 'long', year: 'numeric'
        }) : '-');
    
    const waktuInsiden = data.waktu_insiden_formatted || 
        (data.waktu_insiden ? data.waktu_insiden.substring(0,5) + ' WIB' : '-');
    
    // Tentukan class badge untuk status
    let statusClass = 'badge-status';
    if (data.status_investigasi === 'Belum') statusClass += ' badge-belum';
    else if (data.status_investigasi === 'Dalam Proses') statusClass += ' badge-proses';
    else if (data.status_investigasi === 'Selesai') statusClass += ' badge-selesai';
    
    // Tentukan class badge untuk jenis insiden
    let jenisClass = 'badge-jenis';
    if (data.jenis_insiden === 'Near Miss') jenisClass += ' badge-near-miss';
    else if (data.jenis_insiden === 'First Aid') jenisClass += ' badge-first-aid';
    else if (data.jenis_insiden === 'Medical Treatment') jenisClass += ' badge-medical';
    else if (data.jenis_insiden === 'Lost Time Injury') jenisClass += ' badge-lti';
    else if (data.jenis_insiden === 'Medical Treatment Case') jenisClass += ' badge-mtc';
    else jenisClass += ' badge-default';
    
    // Format hari hilang
    const hariHilang = (data.hari_hilang && data.hari_hilang > 0) ? data.hari_hilang + ' hari' : '-';
    
    // Format created_at
    const createdAt = data.created_at_formatted || 
        (data.created_at ? new Date(data.created_at).toLocaleString('id-ID') : '-');
    
    // Cek apakah ada foto
    const hasFoto = data.has_foto === true || (data.foto_url && data.foto_url !== '');
    const fotoUrl = data.foto_url || '';
    
    // Build HTML untuk foto
    let fotoHtml = '';
    if (hasFoto && data.foto_urls && data.foto_urls.length > 0) {
        let imgsHtml = data.foto_urls.map(url => {
            let ext = url.split('.').pop().toLowerCase();
            let isPdf = ext === 'pdf';
            let isDoc = ['doc', 'docx'].includes(ext);
            
            if (isPdf || isDoc) {
                let iconClass = isPdf ? 'fa-file-pdf text-danger' : 'fa-file-word text-primary';
                let fileName = url.split('/').pop();
                return `
                    <div class="m-1 d-inline-flex flex-column align-items-center justify-content-center p-2" style="width: 120px; height: 120px; background: #fff; border: 1px solid #cbd5e1; border-radius: 8px; cursor: pointer;" onclick="window.open('${url}', '_blank')">
                        <i class="fas ${iconClass} fa-3x mb-2"></i>
                        <small class="text-truncate w-100 text-center" style="font-size: 10px;" title="${fileName}">${fileName}</small>
                    </div>
                `;
            } else {
                return `
                    <img src="${url}" alt="Foto Insiden" class="img-fluid rounded m-1" style="max-width: 100%; max-height: 200px; object-fit: contain; cursor: pointer; display: inline-block;" onclick="window.open('${url}', '_blank')">
                `;
            }
        }).join('');
        
        fotoHtml = `
            <div class="detail-group mb-4">
                <label><i class="fas fa-paperclip me-1"></i> Lampiran & Dokumentasi</label>
                <div class="text-center p-3 bg-light rounded" style="border: 1px solid #e2e8f0; display: flex; flex-wrap: wrap; justify-content: center; gap: 10px;">
                    ${imgsHtml}
                    <div class="w-100 mt-2">
                        <small class="text-muted">Klik gambar untuk memperbesar</small>
                    </div>
                </div>
            </div>
        `;
    } else if (hasFoto && fotoUrl) {
        fotoHtml = `
            <div class="detail-group mb-4">
                <label><i class="fas fa-image me-1"></i> Dokumentasi Foto</label>
                <div class="text-center p-3 bg-light rounded" style="border: 1px solid #e2e8f0;">
                    <img src="${fotoUrl}" alt="Foto Insiden" class="img-fluid rounded" style="max-width: 100%; max-height: 300px; object-fit: contain; cursor: pointer;" onclick="window.open('${fotoUrl}', '_blank')">
                    <div class="mt-2">
                        <small class="text-muted">Klik gambar untuk memperbesar</small>
                    </div>
                </div>
            </div>
        `;
    } else {
        fotoHtml = `
            <div class="detail-group mb-4">
                <label><i class="fas fa-image me-1"></i> Dokumentasi Foto</label>
                <div class="text-center p-3 bg-light rounded text-muted" style="border: 1px dashed #cbd5e1;">
                    <i class="fas fa-camera fa-3x mb-2" style="color: #94a3b8;"></i>
                    <p class="mb-0">Belum ada foto</p>
                </div>
            </div>
        `;
    }
    
    // Build HTML lengkap
    const html = `
        <div class="container-fluid">
            <!-- Header dengan status -->
            <div class="d-flex justify-content-between align-items-center mb-4 pb-3 border-bottom">
                <h5 class="mb-0" style="color: #0f172a;">
                    <i class="fas fa-file-alt me-2" style="color: #f59e0b;"></i>
                    ${escapeHtml(data.nomor_laporan || '-')}
                </h5>
                <span class="${statusClass}">${escapeHtml(data.status_investigasi || '-')}</span>
            </div>
            
            <!-- Informasi Dasar -->
            <div class="row g-3 mb-4">
                <div class="col-md-4">
                    <div class="detail-group">
                        <label><i class="fas fa-calendar me-1"></i> Tanggal Kejadian</label>
                        <div class="fw-bold">${escapeHtml(tglInsiden)}</div>
                        <small class="text-muted">${escapeHtml(waktuInsiden)}</small>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="detail-group">
                        <label><i class="fas fa-tag me-1"></i> Jenis Insiden</label>
                        <div><span class="${jenisClass}">${escapeHtml(data.jenis_insiden || '-')}</span></div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="detail-group">
                        <label><i class="fas fa-calendar-week me-1"></i> Hari Hilang</label>
                        <div class="fw-bold">${escapeHtml(hariHilang)}</div>
                    </div>
                </div>
            </div>
            
            <!-- Lokasi & Proyek -->
            <div class="row g-3 mb-4">
                <div class="col-md-6">
                    <div class="detail-group">
                        <label><i class="fas fa-building me-1"></i> Proyek</label>
                        <div>${escapeHtml(data.nama_proyek || '-')}</div>
                    </div>
                </div>
                <div class="col-md-6">
                    <div class="detail-group">
                        <label><i class="fas fa-map-marker-alt me-1"></i> Lokasi Kejadian</label>
                        <div>${escapeHtml(data.lokasi_kejadian || data.lokasi_proyek || '-')}</div>
                    </div>
                </div>
            </div>
            
            <!-- Karyawan Terlapor -->
            <div class="detail-group mb-4">
                <label><i class="fas fa-user me-1"></i> Karyawan Terlapor</label>
                <div class="row mt-2">
                    <div class="col-md-5">
                        <div class="fw-bold">${escapeHtml(data.nama_lengkap || '-')}</div>
                    </div>
                    <div class="col-md-3">
                        <span class="text-muted">ID Karyawan:</span> ${escapeHtml(data.id_karyawan || '-')}
                    </div>
                    <div class="col-md-2">
                        <span class="text-muted">Umur:</span> ${escapeHtml(data.umur ? data.umur + ' Thn' : '-')}
                    </div>
                    <div class="col-md-2">
                        <span class="text-muted">Pengalaman:</span> ${escapeHtml(data.pengalaman ? data.pengalaman + ' Thn' : '-')}
                    </div>
                    <div class="col-md-12 mt-2">
                        <span class="text-muted">Divisi:</span> ${escapeHtml(data.divisi || '-')}
                        ${data.jabatan ? ' - ' + escapeHtml(data.jabatan) : ''}
                    </div>
                </div>
            </div>
            
            <!-- Bagian Tubuh -->
            ${data.bagian_tubuh ? `
            <div class="detail-group mb-4">
                <label><i class="fas fa-diagnoses me-1"></i> Bagian Tubuh yang Terluka</label>
                <div><span class="badge bg-info text-dark">${escapeHtml(data.bagian_tubuh)}</span></div>
            </div>
            ` : ''}
            
            <!-- FOTO INSIDEN -->
            ${fotoHtml}
            
            <!-- Deskripsi Kejadian -->
            <div class="detail-group mb-4">
                <label><i class="fas fa-align-left me-1"></i> Deskripsi Kejadian</label>
                <div class="p-3 bg-light rounded" style="white-space: pre-line;">${escapeHtml(data.deskripsi_kejadian || '-')}</div>
            </div>
            
            ${data.penyebab_awal ? `
            <div class="detail-group mb-4">
                <label><i class="fas fa-diagnoses me-1"></i> Analisis Penyebab</label>
                <div class="p-3 bg-light rounded" style="white-space: pre-line;">${escapeHtml(data.penyebab_awal)}</div>
            </div>
            ` : ''}
            
            ${data.tindakan_perbaikan ? `
            <div class="detail-group mb-4">
                <label><i class="fas fa-tools me-1"></i> Tindakan Perbaikan</label>
                <div class="p-3 bg-light rounded" style="white-space: pre-line;">${escapeHtml(data.tindakan_perbaikan)}</div>
            </div>
            ` : ''}
            
            <!-- Footer Meta -->
            <div class="footer-meta mt-3 pt-3 small text-muted border-top">
                <div class="row">
                    <div class="col-md-6">
                        <i class="fas fa-user-edit me-1"></i> Dilaporkan oleh: ${escapeHtml(data.pelapor || 'System')}
                    </div>
                    <div class="col-md-6 text-md-end">
                        <i class="fas fa-clock me-1"></i> Dibuat: ${escapeHtml(createdAt)}
                    </div>
                </div>
            </div>
        </div>
    `;
    
    // Update modal content
    const modalContent = document.getElementById('detailInsidenContent');
    if (modalContent) {
        modalContent.innerHTML = html;
    }
    
    // Update tombol edit
    const editBtn = document.getElementById('editInsidenBtn');
    if (editBtn) {
        if (data.boleh_edit) {
            editBtn.style.display = 'inline-flex';
            editBtn.href = 'edit.php?id=' + data.id_insiden;
        } else {
            editBtn.style.display = 'none';
        }
    }
}

// Helper function untuk escape HTML
function escapeHtml(text) {
    if (!text) return '';
    const div = document.createElement('div');
    div.textContent = text;
    return div.innerHTML;
}

// Auto hide alerts
setTimeout(function() {
    document.querySelectorAll('.alert').forEach(function(alert) {
        alert.style.transition = 'opacity 0.5s';
        alert.style.opacity = '0';
        setTimeout(function() {
            if (alert.parentNode) alert.remove();
        }, 500);
    });
}, 3000);

// Initialize
document.addEventListener('DOMContentLoaded', function() {
    setTimeout(drawGuideLines, 500);
    
    window.addEventListener('resize', function() {
        setTimeout(drawGuideLines, 200);
    });
});
