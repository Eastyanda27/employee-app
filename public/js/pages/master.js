// Konfigurasi halaman master. Kolom tabel + field form untuk tiap resource.

function fullName(row) {
    return [row.FirstName, row.MiddleName, row.LastName].filter(Boolean).join(' ');
}

const MASTER_PAGES = {
    'marital-status': {
        title: 'Status Pernikahan',
        idField: 'MaritalStatusID',
        columns: [
            { key: 'MaritalStatusID', label: 'Kode' },
            { key: 'MaritalStatusDescription', label: 'Deskripsi' },
        ],
        fields: [
            { name: 'MaritalStatusID', label: 'Kode', required: true, max: 10 },
            { name: 'MaritalStatusDescription', label: 'Deskripsi', required: true, max: 50 },
        ],
    },

    'gender-type': {
        title: 'Jenis Kelamin',
        idField: 'GenderTypeID',
        columns: [
            { key: 'GenderTypeID', label: 'Kode' },
            { key: 'GenderTypeDescription', label: 'Deskripsi' },
        ],
        fields: [
            { name: 'GenderTypeID', label: 'Kode', required: true, max: 10 },
            { name: 'GenderTypeDescription', label: 'Deskripsi', required: true, max: 50 },
        ],
    },

    position: {
        title: 'Posisi',
        idField: 'PositionID',
        columns: [
            { key: 'PositionID', label: 'Kode' },
            { key: 'PositionDescription', label: 'Nama posisi' },
        ],
        fields: [
            { name: 'PositionID', label: 'Kode', required: true, max: 16 },
            { name: 'PositionDescription', label: 'Nama posisi', required: true, max: 100 },
        ],
    },

    office: {
        title: 'Kantor',
        idField: 'OfficeID',
        columns: [
            { key: 'OfficeID', label: 'Kode' },
            { key: 'OfficeDescription', label: 'Nama kantor' },
        ],
        fields: [
            { name: 'OfficeID', label: 'Kode', required: true, max: 8 },
            { name: 'OfficeDescription', label: 'Nama kantor', required: true, max: 120 },
        ],
    },

    departments: {
        title: 'Departemen',
        idField: 'dept_id',
        columns: [
            { key: 'dept_id', label: 'Kode' },
            { key: 'dept_name', label: 'Nama departemen' },
            { key: 'parent_name', label: 'Induk' },
        ],
        fields: [
            { name: 'dept_id', label: 'Kode', required: true, max: 16 },
            { name: 'dept_name', label: 'Nama departemen', required: true, max: 100 },
            {
                name: 'dept_parentid', label: 'Departemen induk', type: 'select',
                options: { url: '/api/departments', value: 'dept_id', label: (r) => `${r.dept_id} - ${r.dept_name}` },
            },
        ],
    },

    plafond: {
        title: 'Plafond',
        idField: 'PlafondID',
        columns: [
            { key: 'PlafondID', label: 'Kode' },
            { key: 'PlafondDescription', label: 'Deskripsi' },
            { key: 'Amount', label: 'Nominal', format: (r) => formatRupiah(r.Amount) },
        ],
        fields: [
            { name: 'PlafondID', label: 'Kode', required: true, max: 16 },
            { name: 'PlafondDescription', label: 'Deskripsi', required: true, max: 100 },
            { name: 'Amount', label: 'Nominal', type: 'number', required: true, min: 0 },
        ],
    },

    branch: {
        title: 'Cabang',
        idField: 'BranchID',
        columns: [
            { key: 'BranchID', label: 'Kode' },
            { key: 'BranchFullName', label: 'Nama cabang' },
            { key: 'BranchAddress', label: 'Alamat' },
        ],
        fields: [
            { name: 'BranchID', label: 'Kode', required: true, max: 10 },
            { name: 'BranchFullName', label: 'Nama cabang', required: true, max: 100 },
            { name: 'BranchAddress', label: 'Alamat', type: 'textarea', max: 200 },
        ],
    },

    'detail-karyawan': {
        title: 'Detail Karyawan',
        idField: 'KaryawanID',
        columns: [
            { key: 'KaryawanID', label: 'ID' },
            { key: 'nama', label: 'Nama', format: fullName },
            { key: 'EmailAddress', label: 'Email' },
            { key: 'HP', label: 'HP' },
            { key: 'MaritalStatusDescription', label: 'Status' },
            { key: 'GenderTypeDescription', label: 'Jenis kelamin' },
        ],
        fields: [
            { name: 'KaryawanID', label: 'ID karyawan', required: true, max: 10 },
            { name: 'FirstName', label: 'Nama depan', required: true, max: 50 },
            { name: 'MiddleName', label: 'Nama tengah', max: 50 },
            { name: 'LastName', label: 'Nama belakang', max: 50 },
            { name: 'EmailAddress', label: 'Email', type: 'email', max: 50 },
            { name: 'Phone', label: 'Telepon', max: 50 },
            { name: 'HP', label: 'HP', max: 100 },
            { name: 'BirthDate', label: 'Tanggal lahir', type: 'date' },
            { name: 'BirthPlace', label: 'Tempat lahir', max: 200 },
            {
                name: 'MaritalStatus', label: 'Status pernikahan', type: 'select', required: true,
                options: { url: '/api/marital-status', value: 'MaritalStatusID', label: (r) => r.MaritalStatusDescription },
            },
            {
                name: 'Gender', label: 'Jenis kelamin', type: 'select', required: true,
                options: { url: '/api/gender-type', value: 'GenderTypeID', label: (r) => r.GenderTypeDescription },
            },
            { name: 'Other', label: 'Lainnya', max: 60 },
        ],
    },

    anggota: {
        title: 'Anggota',
        idField: 'AnggotaID',
        columns: [
            { key: 'AnggotaID', label: 'ID anggota' },
            { key: 'KaryawanID', label: 'ID karyawan' },
            { key: 'NamaKaryawan', label: 'Nama' },
            { key: 'NamaCabang', label: 'Cabang' },
            { key: 'PlafondDescription', label: 'Plafond' },
            { key: 'Amount', label: 'Nominal', format: (r) => formatRupiah(r.Amount) },
            { key: 'isValid', label: 'Valid', format: (r) => (r.isValid == 1 ? 'Ya' : 'Tidak') },
        ],
        fields: [
            { name: 'AnggotaID', label: 'ID anggota', required: true, max: 20 },
            {
                // pilihan karyawan diambil dari karyawan yang sudah punya data detail (punya nama)
                name: 'KaryawanID', label: 'Karyawan', type: 'select', required: true,
                options: { url: '/api/detail-karyawan', value: 'KaryawanID', label: (r) => `${r.KaryawanID} - ${fullName(r)}` },
            },
            {
                name: 'BranchID', label: 'Cabang', type: 'select', required: true,
                options: { url: '/api/branch', value: 'BranchID', label: (r) => r.BranchFullName },
            },
            {
                name: 'Plafond', label: 'Plafond', type: 'select', required: true,
                options: { url: '/api/plafond', value: 'PlafondID', label: (r) => `${r.PlafondDescription} (${formatRupiah(r.Amount)})` },
            },
            { name: 'isValid', label: 'Anggota valid', type: 'checkbox' },
        ],
    },
};

const masterPage = document.getElementById('master-page');
const pageConfig = MASTER_PAGES[masterPage.dataset.resource];

if (pageConfig) {
    initCrudPage({ resource: masterPage.dataset.resource, ...pageConfig });
} else {
    masterPage.textContent = 'Halaman ini belum tersedia.';
}
