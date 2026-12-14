<?php /** @var string $active */ ?>
<div id="master-page" data-resource="<?= htmlspecialchars($active, ENT_QUOTES, 'UTF-8') ?>">
    <div class="d-flex flex-wrap gap-2 mb-3">
        <input type="search" id="search" class="form-control" placeholder="Cari..." style="max-width: 320px">
        <button type="button" id="btn-add" class="btn btn-primary ms-auto">+ Tambah</button>
    </div>

    <div class="card">
        <div class="table-responsive">
            <table class="table table-hover mb-0">
                <thead class="table-light">
                <tr id="table-head"></tr>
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
</div>

<!-- modal tambah / ubah -->
<div class="modal fade" id="form-modal" tabindex="-1">
    <div class="modal-dialog modal-dialog-scrollable">
        <form id="data-form" class="modal-content" novalidate>
            <div class="modal-header">
                <h5 class="modal-title" id="form-title">Tambah</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body" id="form-fields"></div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Batal</button>
                <button type="submit" id="btn-save" class="btn btn-primary">Simpan</button>
            </div>
        </form>
    </div>
</div>
