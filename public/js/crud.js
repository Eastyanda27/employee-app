// Halaman CRUD generik: daftar, cari, paging, modal tambah/ubah, hapus.
// Dipakai halaman master, konfigurasi tiap tabel ada di pages/master.js.
//
// config = {
//   resource: 'position',            nama resource API (/api/position)
//   title: 'Posisi',
//   idField: 'PositionID',
//   columns: [{ key, label, format(row) }],
//   fields:  [{ name, label, type, required, max, min, options: { url, value, label(row) } }]
// }
function initCrudPage(config) {
    const pageSize = 10;
    let allRows = [];
    let page = 1;
    let editingId = null; // null = mode tambah
    let lastRequest = 0;
    const optionCache = {};

    const tbody = document.getElementById('table-body');
    const searchInput = document.getElementById('search');
    const pageInfo = document.getElementById('page-info');
    const btnPrev = document.getElementById('btn-prev');
    const btnNext = document.getElementById('btn-next');
    const form = document.getElementById('data-form');
    const btnSave = document.getElementById('btn-save');
    const modal = new bootstrap.Modal(document.getElementById('form-modal'));
    const colCount = config.columns.length + 1;

    buildTableHead();
    buildForm();

    // ---------- daftar ----------

    function buildTableHead() {
        const head = document.getElementById('table-head');
        config.columns.forEach((col) => {
            const th = document.createElement('th');
            th.textContent = col.label;
            head.append(th);
        });
        const th = document.createElement('th');
        th.className = 'text-end';
        th.textContent = 'Aksi';
        head.append(th);
    }

    async function loadData(keepPage = false) {
        const requestId = ++lastRequest;
        const search = searchInput.value.trim();
        let url = `/api/${config.resource}`;
        if (search !== '') url += '?search=' + encodeURIComponent(search);

        try {
            const res = await api('GET', url);
            if (requestId !== lastRequest) return; // sudah ada pencarian yang lebih baru
            allRows = res.data;
            if (!keepPage) page = 1;
            renderTable();
        } catch (e) {
            emptyRow(tbody, colCount, 'Gagal memuat data.');
            notify(e.message, 'danger');
        }
    }

    function renderTable() {
        const totalPages = Math.max(1, Math.ceil(allRows.length / pageSize));
        if (page > totalPages) page = totalPages;
        const rows = allRows.slice((page - 1) * pageSize, page * pageSize);

        if (rows.length === 0) {
            emptyRow(tbody, colCount, 'Data tidak ditemukan.');
        } else {
            tbody.innerHTML = '';
            rows.forEach((row) => {
                const tr = addRow(tbody, config.columns.map((col) => (col.format ? col.format(row) : row[col.key])));

                const td = document.createElement('td');
                td.className = 'text-end text-nowrap';
                const btnEdit = document.createElement('button');
                btnEdit.className = 'btn btn-sm btn-outline-primary me-1';
                btnEdit.textContent = 'Ubah';
                btnEdit.addEventListener('click', () => openForm(row));
                const btnDelete = document.createElement('button');
                btnDelete.className = 'btn btn-sm btn-outline-danger';
                btnDelete.textContent = 'Hapus';
                btnDelete.addEventListener('click', () => deleteRow(row));
                td.append(btnEdit, btnDelete);
                tr.append(td);
            });
        }

        pageInfo.textContent = `${allRows.length} data, halaman ${page} dari ${totalPages}`;
        btnPrev.disabled = page <= 1;
        btnNext.disabled = page >= totalPages;
    }

    btnPrev.addEventListener('click', () => { page--; renderTable(); });
    btnNext.addEventListener('click', () => { page++; renderTable(); });
    searchInput.addEventListener('input', debounce(() => loadData(), 300));
    document.getElementById('btn-add').addEventListener('click', () => openForm(null));

    // ---------- form ----------

    function buildForm() {
        const container = document.getElementById('form-fields');
        config.fields.forEach((field) => {
            const wrap = document.createElement('div');
            wrap.className = 'mb-3';
            let input;

            if (field.type === 'checkbox') {
                wrap.className = 'form-check mb-3';
                input = document.createElement('input');
                input.type = 'checkbox';
                input.className = 'form-check-input';
                const label = document.createElement('label');
                label.className = 'form-check-label';
                label.htmlFor = 'f-' + field.name;
                label.textContent = field.label;
                input.id = 'f-' + field.name;
                input.name = field.name;
                wrap.append(input, label);
                container.append(wrap);
                return;
            }

            const label = document.createElement('label');
            label.className = 'form-label';
            label.htmlFor = 'f-' + field.name;
            label.textContent = field.label + (field.required ? ' *' : '');

            if (field.type === 'select') {
                input = document.createElement('select');
                input.className = 'form-select';
            } else if (field.type === 'textarea') {
                input = document.createElement('textarea');
                input.className = 'form-control';
                input.rows = 2;
            } else {
                input = document.createElement('input');
                input.type = field.type || 'text';
                input.className = 'form-control';
                if (field.type === 'number') input.step = 'any';
            }
            input.id = 'f-' + field.name;
            input.name = field.name;
            if (field.max) input.maxLength = field.max;

            const feedback = document.createElement('div');
            feedback.className = 'invalid-feedback';
            feedback.dataset.errorFor = field.name;

            wrap.append(label, input, feedback);
            container.append(wrap);
        });
    }

    // isi dropdown relasi dari API (sekali saja, lalu disimpan)
    async function loadOptions() {
        for (const field of config.fields) {
            if (field.type !== 'select' || optionCache[field.name]) continue;

            const res = await api('GET', field.options.url);
            optionCache[field.name] = res.data;

            const select = form.elements[field.name];
            select.innerHTML = '';
            const empty = document.createElement('option');
            empty.value = '';
            empty.textContent = field.required ? '- Pilih -' : '- Tidak ada -';
            select.append(empty);
            res.data.forEach((row) => {
                const opt = document.createElement('option');
                opt.value = row[field.options.value];
                opt.textContent = field.options.label(row);
                select.append(opt);
            });
        }
    }

    async function openForm(row) {
        form.reset();
        clearErrors();
        editingId = row ? row[config.idField] : null;
        document.getElementById('form-title').textContent = (row ? 'Ubah ' : 'Tambah ') + config.title;

        try {
            await loadOptions();
            if (row) {
                // ambil data terbaru dari server
                const res = await api('GET', `/api/${config.resource}/${encodeURIComponent(editingId)}`);
                fillForm(res.data);
            }
        } catch (e) {
            notify(e.message, 'danger');
            return;
        }

        // ID tidak boleh diubah saat edit
        form.elements[config.idField].readOnly = row !== null;
        if (form.elements[config.idField].tagName === 'SELECT') {
            form.elements[config.idField].disabled = row !== null;
        }

        // kalau modal masih dalam animasi menutup, tunggu dulu (show() diabaikan Bootstrap)
        if (modalHiding) {
            await new Promise((resolve) => modalEl.addEventListener('hidden.bs.modal', resolve, { once: true }));
        }
        modal.show();
    }

    const modalEl = document.getElementById('form-modal');
    let modalHiding = false;
    modalEl.addEventListener('hide.bs.modal', () => { modalHiding = true; });
    modalEl.addEventListener('hidden.bs.modal', () => { modalHiding = false; });

    function fillForm(data) {
        config.fields.forEach((field) => {
            const input = form.elements[field.name];
            const value = data[field.name];

            if (field.type === 'checkbox') {
                input.checked = value === true || value === 1 || value === '1';
            } else if (field.type === 'date') {
                input.value = value ? String(value).substring(0, 10) : '';
            } else if (field.type === 'select') {
                // kalau nilainya belum ada di pilihan, tambahkan supaya tetap tampil
                if (value && ![...input.options].some((o) => o.value === value)) {
                    const opt = document.createElement('option');
                    opt.value = value;
                    opt.textContent = value;
                    input.append(opt);
                }
                input.value = value ?? '';
            } else {
                input.value = value ?? '';
            }
        });
    }

    function getFormData() {
        const data = {};
        config.fields.forEach((field) => {
            const input = form.elements[field.name];
            data[field.name] = field.type === 'checkbox' ? input.checked : input.value.trim();
        });
        return data;
    }

    // validasi di browser sebelum dikirim (server tetap memvalidasi ulang)
    function validate(data) {
        const errors = {};
        config.fields.forEach((field) => {
            const value = data[field.name];
            if (field.type === 'checkbox') return;

            if (value === '') {
                if (field.required) errors[field.name] = `${field.label} wajib diisi.`;
                return;
            }
            if (field.max && value.length > field.max) {
                errors[field.name] = `${field.label} maksimal ${field.max} karakter.`;
            } else if (field.type === 'email' && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value)) {
                errors[field.name] = `${field.label} bukan email yang valid.`;
            } else if (field.type === 'number' && isNaN(Number(value))) {
                errors[field.name] = `${field.label} harus angka.`;
            } else if (field.type === 'number' && field.min !== undefined && Number(value) < field.min) {
                errors[field.name] = `${field.label} minimal ${field.min}.`;
            }
        });
        return errors;
    }

    function showErrors(errors) {
        Object.entries(errors).forEach(([name, message]) => {
            const input = form.elements[name];
            const feedback = form.querySelector(`[data-error-for="${name}"]`);
            if (!input || !feedback) return;
            input.classList.add('is-invalid');
            feedback.textContent = Array.isArray(message) ? message.join(' ') : message;
        });
    }

    function clearErrors() {
        form.querySelectorAll('.is-invalid').forEach((input) => input.classList.remove('is-invalid'));
    }

    form.addEventListener('submit', async (event) => {
        event.preventDefault();
        clearErrors();

        const data = getFormData();
        const errors = validate(data);
        if (Object.keys(errors).length > 0) {
            showErrors(errors);
            return;
        }

        const url = editingId === null
            ? `/api/${config.resource}/add`
            : `/api/${config.resource}/update/${encodeURIComponent(editingId)}`;

        btnSave.disabled = true;
        try {
            const res = await api('POST', url, data);
            modal.hide();
            notify(res.message);
            // data berubah, dropdown (misal induk departemen) dimuat ulang saat form dibuka lagi
            Object.keys(optionCache).forEach((key) => delete optionCache[key]);
            loadData(true);
        } catch (e) {
            if (e.status === 422 && e.errors) {
                showErrors(e.errors);
            } else {
                notify(e.message, 'danger');
            }
        } finally {
            btnSave.disabled = false;
        }
    });

    // ---------- hapus ----------

    async function deleteRow(row) {
        const id = row[config.idField];
        if (!confirm(`Yakin hapus ${config.title.toLowerCase()} "${id}"?`)) return;

        try {
            const res = await api('POST', `/api/${config.resource}/delete/${encodeURIComponent(id)}`);
            notify(res.message);
            Object.keys(optionCache).forEach((key) => delete optionCache[key]);
            loadData(true);
        } catch (e) {
            notify(e.message, 'danger');
        }
    }

    loadData();
}
