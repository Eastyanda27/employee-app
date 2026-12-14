// Satu fungsi untuk semua request ke backend.
//   api('GET', '/api/position')
//   api('POST', '/api/position/add', { PositionID: 'X', PositionDescription: 'Y' })
// Kalau berhasil mengembalikan { status, message, data }.
// Kalau gagal melempar Error dengan .status (HTTP) dan .errors (error per field untuk 422).
async function api(method, url, body = null) {
    const options = {
        method: method,
        headers: { Accept: 'application/json' },
    };
    if (body !== null) {
        options.headers['Content-Type'] = 'application/json';
        options.body = JSON.stringify(body);
    }

    setLoading(true);
    try {
        let response;
        try {
            response = await fetch(url, options);
        } catch (e) {
            throw new Error('Tidak bisa terhubung ke server.');
        }

        let json;
        try {
            json = await response.json();
        } catch (e) {
            json = { status: false, message: 'Response server tidak valid.', data: null };
        }

        if (!response.ok || !json.status) {
            const error = new Error(json.message || 'Terjadi kesalahan.');
            error.status = response.status;
            error.errors = response.status === 422 ? json.data : null;
            throw error;
        }

        return json;
    } finally {
        setLoading(false);
    }
}