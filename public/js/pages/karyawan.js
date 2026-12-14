// Halaman Karyawan: daftar dengan paging dari server + form gabungan Karyawan & Detail.

const pageSize = 10;
let page = 1;
let totalRows = 0;
let editingId = null; // null = tambah
let lastRequest = 0;

const tbody = document.getElementById('table-body');
const form = document.getElementById('data-form');
const btnSave = document.getElementById('btn-save');
const modalEl = document.getElementById('form-modal');
const modal = new bootstrap.Modal(modalEl);
const searchInput = document.getElementById('search');
const filterBranch = document.getElementById('filter-branch');
const filterActive = document.getElementById('filter-active');

// field wajib + panjang maksimal (sama dengan aturan di server)
const rules = {
    KaryawanID: { label: 'ID karyawan', required: true, max: 10 },
    BranchID: { label: 'Cabang', required: true },
    Dept_ID: { label: 'Departemen', required: true },
    OfficeID: { label: 'Kantor', required: true },
    PositionID: { label: 'Posisi', required: true },
    FirstName: { label: 'Nama depan', required: true, max: 50 },
    MiddleName: { label: 'Nama tengah', max: 50 },
    LastName: { label: 'Nama belakang', max: 50 },
    EmailAddress: { label: 'Email', max: 50, email: true },
    Phone: { label: 'Telepon', max: 50 },
    HP: { label: 'HP', max: 100 },
    BirthDate: { label: 'Tanggal lahir', date: true },
    BirthPlace: { label: 'Tempat lahir', max: 200 },
    MaritalStatus: { label: 'Status pernikahan', required: true },
    Gender: { label: 'Jenis kelamin', required: true },
    Other: { label: 'Lainnya', max: 60 },
};

// ---------- dropdown ----------

function fillSelect(select, rows, valueKey, labelFn, emptyText) {
    select.innerHTML = '';
    const empty = document.createElement('option');
    empty.value = '';
    empty.textContent = emptyText;
    select.append(empty);
    rows.forEach((row) => {
        const opt = document.createElement('option');
        opt.value = row[valueKey];
        opt.textContent = labelFn(row);
        select.append(opt);
    });
}

async function loadDropdowns() {
    const [branch, dept, office, position, marital, gender] = await Promise.all([
        api('GET', '/api/branch'),
        api('GET', '/api/departments'),
        api('GET', '/api/office'),
        api('GET', '/api/position'),
        api('GET', '/api/marital-status'),
        api('GET', '/api/gender-type'),
    ]);

    fillSelect(filterBranch, branch.data, 'BranchID', (r) => r.BranchFullName, 'Semua cabang');
    fillSelect(form.elements.BranchID, branch.data, 'BranchID', (r) => r.BranchFullName, '- Pilih -');
    fillSelect(form.elements.Dept_ID, dept.data, 'dept_id', (r) => `${r.dept_id} - ${r.dept_name}`, '- Pilih -');
    fillSelect(form.elements.OfficeID, office.data, 'OfficeID', (r) => r.OfficeDescription, '- Pilih -');
    fillSelect(form.elements.PositionID, position.data, 'PositionID', (r) => r.PositionDescription, '- Pilih -');
    fillSelect(form.elements.MaritalStatus, marital.data, 'MaritalStatusID', (r) => r.MaritalStatusDescription, '- Pilih -');
    fillSelect(form.elements.Gender, gender.data, 'GenderTypeID', (r) => r.GenderTypeDescription, '- Pilih -');
}

// ---------- daftar ----------

async function loadData() {
    const requestId = ++lastRequest;
    const params = new URLSearchParams({ page: page, pageSize: pageSize });
    if (searchInput.value.trim() !== '') params.set('search', searchInput.value.trim());
    if (filterBranch.value !== '') params.set('branch', filterBranch.value);
    if (filterActive.value !== '') params.set('active', filterActive.value);

    try {
        const res = await api('GET', '/api/karyawan?' + params.toString());
        if (requestId !== lastRequest) return;
        totalRows = res.data.total;
        renderTable(res.data.rows);
    } catch (e) {
        emptyRow(tbody, 8, 'Gagal memuat data.');
        notify(e.message, 'danger');
    }
}

function renderTable(rows) {
    if (rows.length === 0) {
        emptyRow(tbody, 8, 'Data tidak ditemukan.');
    } else {
        tbody.innerHTML = '';
        rows.forEach((row) => {
            const tr = addRow(tbody, [
                row.KaryawanID, row.NamaLengkap, row.EmailAddress, row.NamaCabang,
                row.NamaDepartemen, row.NamaPosisi, row.StatusKaryawan,
            ]);
            if (row.Isactive == 0) tr.classList.add('text-muted');

            const td = document.createElement('td');
            td.className = 'text-end text-nowrap';
            const btnEdit = document.createElement('button');
            btnEdit.className = 'btn btn-sm btn-outline-primary me-1';
            btnEdit.textContent = 'Ubah';
            btnEdit.addEventListener('click', () => openForm(row.KaryawanID));
            const btnDelete = document.createElement('button');
            btnDelete.className = 'btn btn-sm btn-outline-danger';
            btnDelete.textContent = 'Hapus';
            btnDelete.addEventListener('click', () => deleteRow(row));
            td.append(btnEdit, btnDelete);
            tr.append(td);
        });
    }

    const totalPages = Math.max(1, Math.ceil(totalRows / pageSize));
    const from = totalRows === 0 ? 0 : (page - 1) * pageSize + 1;
    const to = Math.min(page * pageSize, totalRows);
    document.getElementById('page-info').textContent =
        `${from}-${to} dari ${totalRows.toLocaleString('id-ID')} karyawan, halaman ${page} dari ${totalPages}`;
    document.getElementById('btn-prev').disabled = page <= 1;
    document.getElementById('btn-next').disabled = page >= totalPages;
}

function reload() {
    page = 1;
    loadData();
}

searchInput.addEventListener('input', debounce(reload, 300));
filterBranch.addEventListener('change', reload);
filterActive.addEventListener('change', reload);
document.getElementById('btn-prev').addEventListener('click', () => { page--; loadData(); });
document.getElementById('btn-next').addEventListener('click', () => { page++; loadData(); });

// ---------- form ----------

let modalHiding = false;
modalEl.addEventListener('hide.bs.modal', () => { modalHiding = true; });
modalEl.addEventListener('hidden.bs.modal', () => { modalHiding = false; });

async function openForm(id) {
    form.reset();
    clearErrors();
    editingId = id;
    document.getElementById('form-title').textContent = id ? 'Ubah Karyawan' : 'Tambah Karyawan';

    if (id) {
        try {
            const res = await api('GET', '/api/karyawan/' + encodeURIComponent(id));
            fillForm(res.data);
        } catch (e) {
            notify(e.message, 'danger');
            return;
        }
    }

    form.elements.KaryawanID.readOnly = id !== null; // ID tidak boleh diubah saat edit
    if (modalHiding) {
        await new Promise((resolve) => modalEl.addEventListener('hidden.bs.modal', resolve, { once: true }));
    }
    modal.show();
}

function fillForm(data) {
    Object.keys(rules).forEach((name) => {
        const value = data[name];
        if (name === 'BirthDate') {
            form.elements[name].value = value ? String(value).substring(0, 10) : '';
        } else {
            form.elements[name].value = value ?? '';
        }
    });
    form.elements.Isactive.checked = data.Isactive == 1;
}

function getFormData() {
    const data = {};
    Object.keys(rules).forEach((name) => {
        data[name] = form.elements[name].value.trim();
    });
    data.Isactive = form.elements.Isactive.checked;
    return data;
}

function validate(data) {
    const errors = {};
    const today = new Date().toISOString().substring(0, 10);

    Object.entries(rules).forEach(([name, rule]) => {
        const value = data[name];
        if (value === '') {
            if (rule.required) errors[name] = `${rule.label} wajib diisi.`;
            return;
        }
        if (rule.max && value.length > rule.max) {
            errors[name] = `${rule.label} maksimal ${rule.max} karakter.`;
        } else if (rule.email && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value)) {
            errors[name] = `${rule.label} bukan email yang valid.`;
        } else if (rule.date && value > today) {
            errors[name] = `${rule.label} tidak boleh di masa depan.`;
        }
    });
    return errors;
}

function showErrors(errors) {
    Object.entries(errors).forEach(([name, message]) => {
        const feedback = form.querySelector(`[data-error-for="${name}"]`);
        if (!form.elements[name] || !feedback) return;
        form.elements[name].classList.add('is-invalid');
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
        ? '/api/karyawan/add'
        : '/api/karyawan/update/' + encodeURIComponent(editingId);

    btnSave.disabled = true;
    try {
        const res = await api('POST', url, data);
        modal.hide();
        notify(res.message);
        loadData();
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

document.getElementById('btn-add').addEventListener('click', () => openForm(null));

// ---------- hapus ----------

async function deleteRow(row) {
    if (!confirm(`Yakin hapus karyawan "${row.KaryawanID} - ${row.NamaLengkap}"?`)) return;

    try {
        const res = await api('POST', '/api/karyawan/delete/' + encodeURIComponent(row.KaryawanID));
        notify(res.message);
        loadData();
    } catch (e) {
        notify(e.message, 'danger'); // mis. masih terdaftar sebagai anggota
    }
}

// ---------- mulai ----------

loadDropdowns()
    .catch((e) => notify('Gagal memuat pilihan: ' + e.message, 'danger'))
    .finally(loadData);