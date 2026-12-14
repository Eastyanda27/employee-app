// Dashboard: ringkasan jumlah data + laporan plafond per cabang

async function loadSummary() {
    try {
        const [aktif, semua, anggota] = await Promise.all([
            api('GET', '/api/karyawan?active=1&pageSize=1'),
            api('GET', '/api/karyawan?pageSize=1'),
            api('GET', '/api/anggota'),
        ]);
        document.getElementById('total-aktif').textContent = aktif.data.total.toLocaleString('id-ID');
        document.getElementById('total-karyawan').textContent = semua.data.total.toLocaleString('id-ID');
        document.getElementById('total-anggota').textContent = anggota.data.length.toLocaleString('id-ID');
    } catch (e) {
        notify(e.message, 'danger');
    }
}

async function loadLaporan() {
    const tbody = document.getElementById('laporan-body');
    try {
        const res = await api('GET', '/api/laporan/plafond-per-cabang');
        if (res.data.length === 0) {
            emptyRow(tbody, 4, 'Belum ada data.');
            return;
        }

        tbody.innerHTML = '';
        res.data.forEach((row) => {
            const tr = addRow(tbody, [row.NamaCabang, row.NamaPosisi, row.JumlahAnggota, formatRupiah(row.TotalPlafond)]);
            tr.children[2].className = 'text-end';
            tr.children[3].className = 'text-end';
        });
    } catch (e) {
        emptyRow(tbody, 4, 'Gagal memuat data.');
        notify(e.message, 'danger');
    }
}

loadSummary();
loadLaporan();