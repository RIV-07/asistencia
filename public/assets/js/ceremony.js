import { byId, reducedMotion } from './browser.js';

const shareQr = document.querySelector('[data-qr-share]');
if (shareQr) {
    const qr = document.querySelector('.pass-code .qr');
    const feedback = byId('download-feedback');
    let shareFile;

    function prepareQr() {
        if (!qr.naturalWidth) return;
        const canvas = document.createElement('canvas');
        canvas.width = qr.naturalWidth;
        canvas.height = qr.naturalHeight;
        const context = canvas.getContext('2d');
        if (!context) return;
        context.drawImage(qr, 0, 0);
        canvas.toBlob(blob => {
            if (blob) shareFile = new File([blob], 'pase-upeu.png', { type: 'image/png' });
        }, 'image/png');
    }

    if (qr.complete) prepareQr();
    else qr.addEventListener('load', prepareQr, { once: true });

    shareQr.addEventListener('click', async () => {
        if (shareQr.disabled) return;
        if (!shareFile) {
            feedback.dataset.state = 'loading';
            feedback.textContent = 'Espera a que cargue el QR.';
            return;
        }

        const files = [shareFile];
        shareQr.disabled = true;
        try {
            if (navigator.canShare?.({ files }) && navigator.share) {
                await navigator.share({ files });
                feedback.dataset.state = 'success';
                feedback.textContent = 'QR enviado al menú de compartir.';
            } else if (navigator.clipboard?.write && typeof ClipboardItem !== 'undefined') {
                await navigator.clipboard.write([new ClipboardItem({ 'image/png': shareFile })]);
                feedback.dataset.state = 'success';
                feedback.textContent = 'QR copiado. Puedes pegarlo en un mensaje.';
            } else {
                feedback.dataset.state = 'error';
                feedback.textContent = 'Este navegador no permite compartir archivos. Puedes usar Descargar.';
            }
        } catch (error) {
            if (error.name !== 'AbortError') {
                feedback.dataset.state = 'error';
                feedback.textContent = 'No se pudo compartir el QR. Puedes usar Descargar.';
            }
        } finally {
            shareQr.disabled = false;
        }
    });
}

const passAnimationKey = 'upeu-celebrate-pass';
const passForm = document.querySelector('[data-pass-form]');

if (passForm) {
    const code = byId('graduate-code');
    const error = byId('graduate-code-error');
    const button = passForm.querySelector('button');
    const original = button.textContent;
    const reset = () => {
        passForm.removeAttribute('aria-busy');
        button.disabled = false;
        button.textContent = original;
        try { sessionStorage.removeItem(passAnimationKey); } catch { /* Storage can be disabled. */ }
    };
    reset();
    window.addEventListener('pageshow', event => { if (event.persisted) reset(); });
    code.setAttribute('aria-describedby', error.id);
    code.addEventListener('invalid', () => {
        code.setAttribute('aria-invalid', 'true');
        error.textContent = code.validity.valueMissing ? 'Ingresa tu código universitario.' : 'Usa únicamente letras y números.';
        error.hidden = false;
    });
    code.addEventListener('input', () => {
        code.removeAttribute('aria-invalid');
        error.hidden = true;
    });
    passForm.addEventListener('submit', event => {
        if (passForm.getAttribute('aria-busy') === 'true') { event.preventDefault(); return; }
        passForm.setAttribute('aria-busy', 'true');
        button.disabled = true;
        button.textContent = 'Preparando tu pase...';
        try { sessionStorage.setItem(passAnimationKey, '1'); } catch { /* The query can still continue. */ }
    });
}

function celebratePass() {
    const canvas = byId('pass-confetti');
    if (!canvas) return;
    try {
        if (!sessionStorage.getItem(passAnimationKey)) return;
        sessionStorage.removeItem(passAnimationKey);
    } catch { return; }
    if (reducedMotion.matches || document.hidden) return;
    const ctx = canvas.getContext('2d');
    if (!ctx) return;
    canvas.width = innerWidth;
    canvas.height = Math.min(innerHeight, 840);
    canvas.hidden = false;
    const colors = ['#b88727', '#f7d882', '#fff8e9', '#242124'];
    const particles = Array.from({ length: 48 }, (_, i) => ({
        x: Math.random() * canvas.width,
        y: -25 - Math.random() * 140,
        drift: (Math.random() - .5) * 130,
        speed: 100 + Math.random() * 215,
        size: 4 + Math.random() * 5,
        color: colors[i % colors.length],
    }));
    const started = performance.now();
    function frame(now) {
        const elapsed = (now - started) / 1000;
        if (elapsed >= 2 || document.hidden || reducedMotion.matches) { canvas.hidden = true; return; }
        ctx.clearRect(0, 0, canvas.width, canvas.height);
        ctx.globalAlpha = Math.min(1, (2 - elapsed) * 3);
        for (const particle of particles) {
            ctx.save();
            ctx.translate(particle.x + particle.drift * elapsed, particle.y + particle.speed * elapsed);
            ctx.rotate(elapsed * 4 + particle.x);
            ctx.fillStyle = particle.color;
            ctx.fillRect(0, 0, particle.size, particle.size * .64);
            ctx.restore();
        }
        requestAnimationFrame(frame);
    }
    requestAnimationFrame(frame);
}
celebratePass();

const downloadQr = document.querySelector('[data-qr-download]');
downloadQr?.addEventListener('click', async event => {
    if (event.button !== 0 || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
    event.preventDefault();
    if (downloadQr.getAttribute('aria-busy') === 'true') return;
    const feedback = byId('download-feedback');
    downloadQr.setAttribute('aria-busy', 'true');
    feedback.dataset.state = 'loading';
    feedback.textContent = 'Preparando la descarga…';
    try {
        const response = await fetch(downloadQr.href, { cache: 'no-store', redirect: 'error' });
        if (!response.ok || response.headers.get('Content-Type')?.split(';')[0] !== 'image/png') throw new Error();
        const image = await response.blob();
        if (!image.size) throw new Error();
        const objectUrl = URL.createObjectURL(image);
        const file = document.createElement('a');
        const filename = response.headers.get('Content-Disposition')?.match(/filename="([^"]+)"/i)?.[1];
        file.href = objectUrl;
        file.download = filename || 'pase-upeu.png';
        document.body.append(file);
        file.click();
        file.remove();
        setTimeout(() => URL.revokeObjectURL(objectUrl), 30000);
        feedback.dataset.state = 'success';
        feedback.textContent = 'Descarga del QR iniciada.';
    } catch {
        feedback.dataset.state = 'error';
        feedback.textContent = 'No se pudo descargar el QR. Intenta de nuevo.';
    } finally {
        downloadQr.removeAttribute('aria-busy');
    }
});
