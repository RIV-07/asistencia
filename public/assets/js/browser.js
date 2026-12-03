export const byId = id => document.getElementById(id);
export const base = document.body.dataset.base;
const csrf = document.querySelector('meta[name="csrf-token"]').content;

export class ApiError extends Error {
    constructor(status, data) {
        super(data.mensaje || 'No se pudo completar la solicitud.');
        this.status = status;
        this.data = data;
    }
}

export async function api(path, data) {
    const request = { cache: 'no-store', signal: AbortSignal.timeout(12000) };
    if (data) {
        request.method = 'POST';
        request.headers = { 'Content-Type': 'application/json', 'X-CSRF-Token': csrf };
        request.body = JSON.stringify(data);
    }
    const response = await fetch(base + 'api/' + path, request);
    const result = await response.json();
    if (!response.ok) throw new ApiError(response.status, result);
    return result;
}

export const reducedMotion = matchMedia('(prefers-reduced-motion: reduce)');
