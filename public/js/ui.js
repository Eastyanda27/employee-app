// Helper tampilan yang dipakai semua halaman.

// Notifikasi pojok kanan atas. type: success | danger | warning | info
function notify(message, type = 'success') {
    const toast = document.createElement('div');
    toast.className = `toast align-items-center text-bg-${type} border-0`;
    toast.setAttribute('role', 'alert');

    const wrap = document.createElement('div');
    wrap.className = 'd-flex';

    const body = document.createElement('div');
    body.className = 'toast-body';
    body.textContent = message; // textContent, bukan innerHTML (aman dari XSS)

    const close = document.createElement('button');
    close.type = 'button';
    close.className = 'btn-close btn-close-white me-2 m-auto';
    close.setAttribute('data-bs-dismiss', 'toast');

    wrap.append(body, close);
    toast.append(wrap);
    document.getElementById('toast-area').append(toast);

    const bsToast = new bootstrap.Toast(toast, { delay: 4000 });
    toast.addEventListener('hidden.bs.toast', () => toast.remove());
    bsToast.show();
}

// Tampilkan / sembunyikan spinner di navbar. Pakai counter karena request bisa barengan.
let loadingCount = 0;
function setLoading(isLoading) {
    loadingCount += isLoading ? 1 : -1;
    if (loadingCount < 0) loadingCount = 0;
    document.getElementById('loading').classList.toggle('d-none', loadingCount === 0);
}

// Escape teks sebelum dimasukkan ke HTML
function escapeHtml(value) {
    return String(value ?? '')
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#39;');
}

// Jalankan fn setelah user berhenti mengetik selama `wait` ms
function debounce(fn, wait = 300) {
    let timer;
    return (...args) => {
        clearTimeout(timer);
        timer = setTimeout(() => fn(...args), wait);
    };
}

function formatRupiah(value) {
    return 'Rp ' + Number(value || 0).toLocaleString('id-ID', { maximumFractionDigits: 0 });
}

// Isi <tbody> dengan baris. cells = array teks (dirender pakai textContent)
function addRow(tbody, cells) {
    const tr = document.createElement('tr');
    cells.forEach((cell) => {
        const td = document.createElement('td');
        td.textContent = cell ?? '';
        tr.append(td);
    });
    tbody.append(tr);
    return tr;
}

function emptyRow(tbody, colspan, text) {
    tbody.innerHTML = '';
    const tr = document.createElement('tr');
    const td = document.createElement('td');
    td.colSpan = colspan;
    td.className = 'text-muted text-center';
    td.textContent = text;
    tr.append(td);
    tbody.append(tr);
}