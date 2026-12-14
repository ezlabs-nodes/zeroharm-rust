/**
 * NOTIFICATIONS JS - PT. Teras Teknik Perdana
 * HANDLES AJAX MARK READ, FILTERING, AND UI UPDATES
 */

$(document).ready(function() {
    // CSRF Token from meta
    const csrfToken = $('meta[name="csrf-token"]').length ? $('meta[name="csrf-token"]').attr('content') : '';

    /**
     * Mark a single notification as read
     */
    window.markAsRead = function(id) {
        if (!id) return;

        $.ajax({
            url: '/modules/notifications/api/mark_read.php',
            method: 'POST',
            data: {
                id: id,
                csrf_token: csrfToken
            },
            success: function(response) {
                if (response.success) {
                    const card = $(`.notif-card[data-id="${id}"]`);
                    card.removeClass('unread').addClass('read');
                    card.find('.btn-mark-read').fadeOut();
                    
                    // Update unread count badges if they exist
                    updateBadges(-1);
                } else {
                    console.error('Failed to mark as read:', response.message);
                }
            },
            error: function() {
                Swal.fire({
                    icon: 'error',
                    title: 'Oops...',
                    text: 'Gagal menghubungi server.',
                    toast: true,
                    position: 'top-end',
                    showConfirmButton: false,
                    timer: 3000
                });
            }
        });
    };

    /**
     * Mark all notifications as read
     */
    window.markAllAsRead = function() {
        Swal.fire({
            title: 'Tandai semua?',
            text: "Semua notifikasi akan ditandai sebagai sudah dibaca.",
            icon: 'question',
            showCancelButton: true,
            confirmButtonColor: '#3b82f6',
            cancelButtonColor: '#64748b',
            confirmButtonText: 'Ya, Tandai Semua',
            cancelButtonText: 'Batal'
        }).then((result) => {
            if (result.isConfirmed) {
                $.ajax({
                    url: '/modules/notifications/api/mark_all_read.php',
                    method: 'POST',
                    data: {
                        csrf_token: csrfToken
                    },
                    success: function(response) {
                        if (response.success) {
                            $('.notif-card.unread').removeClass('unread').addClass('read');
                            $('.btn-mark-read').fadeOut();
                            updateBadges(0, true);
                            
                            Swal.fire({
                                icon: 'success',
                                title: 'Berhasil',
                                text: 'Semua notifikasi telah ditandai dibaca.',
                                toast: true,
                                position: 'top-end',
                                showConfirmButton: false,
                                timer: 3000
                            });
                        }
                    }
                });
            }
        });
    };

    /**
     * Handle card click (Redirect to link)
     */
    $('.notif-card').on('click', function(e) {
        // Don't trigger if clicking the button
        if ($(e.target).closest('.btn-mark-read').length) return;

        const id = $(this).data('id');
        const link = $(this).data('link');
        const isUnread = $(this).hasClass('unread');

        if (isUnread) {
            // Mark as read first
            markAsRead(id);
        }

        if (link && link !== '#') {
            window.location.href = link;
        }
    });

    /**
     * Helper to update UI badges
     */
    function updateBadges(diff, reset = false) {
        const badges = $('.badge.bg-warning, .notification-badge');
        
        badges.each(function() {
            let current = parseInt($(this).text().replace(/[^0-9]/g, '')) || 0;
            let newVal = reset ? 0 : Math.max(0, current + diff);
            
            if (newVal === 0) {
                $(this).fadeOut();
            } else {
                $(this).text(newVal + (reset ? '' : ' baru'));
            }
        });
    }

    // Auto-submit search after typing stops
    let searchTimer;
    $('input[name="search"]').on('keyup', function() {
        clearTimeout(searchTimer);
        searchTimer = setTimeout(() => {
            $('#searchForm').submit();
        }, 800);
    });
});
