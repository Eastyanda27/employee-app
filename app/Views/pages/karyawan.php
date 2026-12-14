<div class="d-flex flex-wrap gap-2 mb-3">
    <input type="search" id="search" class="form-control" placeholder="Cari ID, nama, email..." style="max-width: 280px">
    <select id="filter-branch" class="form-select" style="max-width: 220px">
        <option value="">Semua cabang</option>
    </select>
    <select id="filter-active" class="form-select" style="max-width: 160px">
        <option value="">Semua status</option>
        <option value="1">Aktif</option>
        <option value="0">Nonaktif</option>
    </select>
    <button type="button" id="btn-add" class="btn btn-primary ms-auto">+ Tambah Karyawan</button>
</div>

<div class="card">
    <div class="table-responsive">
        <table class="table table-hover mb-0">
            <thead class="table-light">
            <tr>
                <th>ID</th>
                <th>Nama</th>
                <th>Email</th>
                <th>Cabang</th>
                <th>Departemen</th>
                <th>Posisi</th>
                <th>Status</th>
                <th class="text-end">Aksi</th>
            </tr>
            </thead>
            <tbody id="table-body"></tbody>
        </table>
    </div>
    <div class="card-footer d-flex justify-content-between align-items-center">
        <small id="page-info" class="text-muted"></small>
        <div class="btn-group">
            <button type="button" id="btn-prev" class="btn btn-sm btn-outline-secondary">&laquo; Sebelumnya</button>
            <button type="button" id="btn-next" class="btn btn-sm btn-outline-secondary">Berikutnya &raquo;</button>
        </div>
    </div>
</div>

<!-- form gabungan Karyawan + DetailKaryawan -->
<div class="modal fade" id="form-modal" tabindex="-1">
    <div class="modal-dialog modal-lg modal-dialog-scrollable">
        <form id="data-form" class="modal-content" novalidate>
            <div class="modal-header">
                <h5 class="modal-title" id="form-title">Tambah Karyawan</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <h6 class="text-muted">Data karyawan</h6>
                <div class="row g-3 mb-4">
                    <div class="col-md-4">
                        <label class="form-label" for="f-KaryawanID">ID karyawan *</label>
                        <input class="form-control" id="f-KaryawanID" name="KaryawanID" maxlength="10">
                        <div class="invalid-feedback" data-error-for="KaryawanID"></div>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label" for="f-BranchID">Cabang *</label>
                        <select class="form-select" id="f-BranchID" name="BranchID"></select>
                        <div class="invalid-feedback" data-error-for="BranchID"></div>
                    </div>
                    <div class="col-md-4 d-flex align-items-end">
                        <div class="form-check mb-2">
                            <input class="form-check-input" type="checkbox" id="f-Isactive" name="Isactive" checked>
                            <label class="form-check-label" for="f-Isactive">Karyawan aktif</label>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label" for="f-Dept_ID">Departemen *</label>
                        <select class="form-select" id="f-Dept_ID" name="Dept_ID"></select>
                        <div class="invalid-feedback" data-error-for="Dept_ID"></div>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label" for="f-OfficeID">Kantor *</label>
                        <select class="form-select" id="f-OfficeID" name="OfficeID"></select>
                        <div class="invalid-feedback" data-error-for="OfficeID"></div>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label" for="f-PositionID">Posisi *</label>
                        <select class="form-select" id="f-PositionID" name="PositionID"></select>
                        <div class="invalid-feedback" data-error-for="PositionID"></div>
                    </div>
                </div>

                <h6 class="text-muted">Data pribadi</h6>
                <div class="row g-3">
                    <div class="col-md-4">
                        <label class="form-label" for="f-FirstName">Nama depan *</label>
                        <input class="form-control" id="f-FirstName" name="FirstName" maxlength="50">
                        <div class="invalid-feedback" data-error-for="FirstName"></div>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label" for="f-MiddleName">Nama tengah</label>
                        <input class="form-control" id="f-MiddleName" name="MiddleName" maxlength="50">
                        <div class="invalid-feedback" data-error-for="MiddleName"></div>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label" for="f-LastName">Nama belakang</label>
                        <input class="form-control" id="f-LastName" name="LastName" maxlength="50">
                        <div class="invalid-feedback" data-error-for="LastName"></div>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label" for="f-EmailAddress">Email</label>
                        <input class="form-control" type="email" id="f-EmailAddress" name="EmailAddress" maxlength="50">
                        <div class="invalid-feedback" data-error-for="EmailAddress"></div>
                    </div>
                    <div class="col-md-3">
                        <label class="form-label" for="f-HP">HP</label>
                        <input class="form-control" id="f-HP" name="HP" maxlength="100">
                        <div class="invalid-feedback" data-error-for="HP"></div>
                    </div>
                    <div class="col-md-3">
                        <label class="form-label" for="f-Phone">Telepon</label>
                        <input class="form-control" id="f-Phone" name="Phone" maxlength="50">
                        <div class="invalid-feedback" data-error-for="Phone"></div>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label" for="f-BirthPlace">Tempat lahir</label>
                        <input class="form-control" id="f-BirthPlace" name="BirthPlace" maxlength="200">
                        <div class="invalid-feedback" data-error-for="BirthPlace"></div>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label" for="f-BirthDate">Tanggal lahir</label>
                        <input class="form-control" type="date" id="f-BirthDate" name="BirthDate">
                        <div class="invalid-feedback" data-error-for="BirthDate"></div>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label" for="f-MaritalStatus">Status pernikahan *</label>
                        <select class="form-select" id="f-MaritalStatus" name="MaritalStatus"></select>
                        <div class="invalid-feedback" data-error-for="MaritalStatus"></div>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label" for="f-Gender">Jenis kelamin *</label>
                        <select class="form-select" id="f-Gender" name="Gender"></select>
                        <div class="invalid-feedback" data-error-for="Gender"></div>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label" for="f-Other">Lainnya</label>
                        <input class="form-control" id="f-Other" name="Other" maxlength="60">
                        <div class="invalid-feedback" data-error-for="Other"></div>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Batal</button>
                <button type="submit" id="btn-save" class="btn btn-primary">Simpan</button>
            </div>
        </form>
    </div>
</div>