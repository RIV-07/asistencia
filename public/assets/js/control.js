import { api, ApiError, base, byId, reducedMotion } from './browser.js';

export function setupControl() {
    const key = 'upeu-operacion:' + base + byId('control').dataset.actor;
    const scan = byId('scan');
    const record = byId('record');
    const recovery = byId('recovery');
    const video = byId('video');
    const camera = byId('camera');
    const choice = byId('camera-choice');
    const search = byId('search-value');
    const manualResults = byId('manual-results');
    const canvas = document.createElement('canvas');
    const ctx = canvas.getContext('2d', { willReadFrequently: true });
    let stream = null;
    let cameraGeneration = 0;
    let lastFrame = 0;
    let mode = 'codigo';
    let pass = null;
    let type = '';
    let pending = null;
    let busy = false;
    let searchTimer;
    let searchVersion = 0;
    const counters = [...document.querySelectorAll('[data-control-stat]')];
    const statFrames = new Map();
    function changeCounter(node, value, from = Number(node.textContent)) {
        if (node.dataset.target === String(value)) return;
        node.dataset.target = String(value);
        cancelAnimationFrame(statFrames.get(node));
        if (reducedMotion.matches || document.hidden || from === value) { node.textContent = value; return; }
        const start = performance.now();
        function update(now) {
            const fraction = Math.min(1, Math.max(0, (now - start) / 420));
            node.textContent = Math.round(from + (value - from) * (1 - (1 - fraction) ** 3));
            if (fraction < 1) statFrames.set(node, requestAnimationFrame(update));
            else statFrames.delete(node);
        }
        statFrames.set(node, requestAnimationFrame(update));
    }
    counters.forEach(node => changeCounter(node, Number(node.textContent), 0));
    try { pending = JSON.parse(localStorage.getItem(key)); } catch { /* Storage may be unavailable. */ }

    function notice(message, error = false, state = '') {
        const node = byId('control-notice');
        node.textContent = message;
        node.dataset.error = String(error);
        node.dataset.state = state;
        node.hidden = !message;
    }
    function connection() {
        const node = byId('conexion');
        node.dataset.online = String(navigator.onLine);
        node.textContent = navigator.onLine ? 'En línea' : 'Sin conexión';
    }
    function stopCamera() {
        cameraGeneration++;
        stream?.getTracks().forEach(track => track.stop());
        stream = null;
        video.srcObject = null;
        camera.removeAttribute('data-active');
        camera.hidden = true;
    }
    async function startCamera() {
        stopCamera();
        const generation = cameraGeneration;
        if (!navigator.mediaDevices?.getUserMedia) {
            notice('La cámara requiere HTTPS o localhost. Puedes usar la búsqueda manual o un lector de teclado.', true);
            return;
        }
        if (typeof window.jsQR !== 'function') {
            notice('El lector de cámara no está disponible. Usa la búsqueda manual o un lector de teclado.', true);
            return;
        }
        try {
            const current = await navigator.mediaDevices.getUserMedia({
                video: choice.value ? { deviceId: { exact: choice.value } } : { facingMode: { ideal: 'environment' } },
                audio: false
            });
            if (generation !== cameraGeneration) {
                current.getTracks().forEach(track => track.stop());
                return;
            }
            stream = current;
            video.srcObject = stream;
            camera.hidden = false;
            await video.play();
            if (generation !== cameraGeneration) return;
            camera.dataset.active = 'true';
            requestAnimationFrame(time => readCamera(generation, time));
            const devices = await navigator.mediaDevices.enumerateDevices();
            if (generation !== cameraGeneration) return;
            const selected = choice.value;
            choice.length = 1;
            devices.filter(d => d.kind === 'videoinput' && d.deviceId).forEach((d, index) => {
                choice.add(new Option(d.label || 'Cámara ' + (index + 1), d.deviceId));
            });
            choice.value = Array.from(choice.options).some(o => o.value === selected) ? selected : '';
        } catch {
            if (generation !== cameraGeneration) return;
            stopCamera();
            notice('No se pudo abrir la cámara. Verifica los permisos o usa la búsqueda manual.', true);
        }
    }
    function readCamera(generation, time) {
        if (generation !== cameraGeneration || !stream) return;
        if (!busy && !pass && !pending && video.readyState >= 2 && time - lastFrame > 125) {
            lastFrame = time;
            const scale = Math.min(1, 850 / video.videoWidth);
            canvas.width = Math.floor(video.videoWidth * scale);
            canvas.height = Math.floor(video.videoHeight * scale);
            if (canvas.width > 0 && canvas.height > 0) {
                ctx.drawImage(video, 0, 0, canvas.width, canvas.height);
                const pixels = ctx.getImageData(0, 0, canvas.width, canvas.height);
                const decoded = window.jsQR(pixels.data, pixels.width, pixels.height, { inversionAttempts: 'dontInvert' });
                if (decoded) {
                    stopCamera();
                    void lookup('qr', decoded.data);
                    return;
                }
            }
        }
        requestAnimationFrame(next => readCamera(generation, next));
    }
    function render(data) {
        pass = data;
        scan.hidden = false;
        record.hidden = false;
        byId('record-ready').textContent = pass.estado === 'activo' ? '✓ Registro listo' : 'Ficha para consulta';
        byId('record-ready').dataset.ready = String(pass.estado === 'activo');
        record.dataset.exhausted = String(pass.estado === 'activo' && !pass.disponibles);
        byId('record-name').textContent = pass.nombre;
        byId('record-school').textContent = pass.escuela_profesional;
        byId('record-code').textContent = pass.codigo_universitario;
        byId('record-personal').textContent = pass.personal ? 'Registrado' : 'Pendiente';
        byId('record-limit').textContent = pass.limite_invitados;
        byId('record-guests').textContent = pass.invitados;
        byId('record-left').textContent = pass.disponibles;
        byId('select-person').disabled = !!pass.personal || pass.estado !== 'activo';
        byId('select-guest').disabled = !pass.disponibles || pass.estado !== 'activo';
        byId('select-group').disabled = !!pass.personal || !pass.disponibles || pass.estado !== 'activo';
        document.querySelectorAll('[data-guest-quick]').forEach(button => {
            button.disabled = pass.estado !== 'activo' || Number(button.dataset.guestQuick) > pass.disponibles;
        });
        const slots = byId('guest-slots');
        slots.replaceChildren();
        for (let i = 0; i < pass.limite_invitados; i++) {
            const slot = document.createElement('span');
            const used = i < pass.invitados;
            slot.className = 'slot' + (used ? ' used' : '') + (pass.disponibles ? '' : ' exhausted');
            slot.setAttribute('role', 'img');
            slot.setAttribute('aria-label', 'Invitación ' + (i + 1) + (used ? ' utilizada' : ' disponible'));
            const icon = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
            icon.setAttribute('viewBox', '0 0 24 24');
            icon.setAttribute('aria-hidden', 'true');
            const shape = document.createElementNS('http://www.w3.org/2000/svg', 'path');
            shape.setAttribute('d', 'M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8Zm0 2c-4.4 0-8 2.1-8 5v1h16v-1c0-2.9-3.6-5-8-5Z');
            icon.append(shape);
            slot.append(icon);
            slots.append(slot);
        }
        byId('confirm-form').hidden = true;
    }
    async function refreshControlSummary() {
        try {
            const { resumen, actividad } = await api('resumen-control');
            counters.forEach(node => changeCounter(node, resumen[node.dataset.controlStat]));
            const list = byId('control-activity');
            list.replaceChildren();
            for (const item of actividad) {
                const row = document.createElement('li');
                const time = document.createElement('time');
                const label = document.createElement('span');
                label.textContent = item.tipo_ingreso === 'graduando' ? 'Graduando registrado' : 'Acompañantes registrados · ' + item.cantidad;
                time.textContent = item.hora;
                row.append(label, time);
                list.append(row);
            }
            if (!actividad.length) {
                const empty = document.createElement('li');
                empty.textContent = 'Sin ingresos registrados.';
                list.append(empty);
            }
        } catch {
            // La confirmación del ingreso conserva su propio resultado.
        }
    }
    async function lookup(searchMode, value) {
        if (busy || pending) return;
        busy = true;
        clearTimeout(searchTimer);
        searchVersion++;
        stopCamera();
        notice('Consultando pase…', false, 'busy');
        try {
            const { pase } = await api('buscar', { modo: searchMode, valor: value.trim() });
            render(pase);
            notice(pase.estado !== 'activo' ? 'La ficha está disponible para consulta. El ingreso está deshabilitado.' :
                (pase.disponibles ? (searchMode==='qr'?'QR leído correctamente.':'') : 'Invitaciones agotadas'),
                pase.estado==='activo' && !pase.disponibles);
            byId('record-name').setAttribute('tabindex', '-1');
            byId('record-name').focus();
        } catch (error) { notice(error instanceof ApiError ? error.message : 'No se pudo consultar el pase.', true); }
        finally { busy = false; }
    }
    async function searchByName() {
        if (mode !== 'codigo' || busy || pending) return;
        const version = ++searchVersion;
        const term = search.value.trim();
        const list = byId('manual-list');
        const status = byId('manual-status');
        manualResults.hidden = false;
        list.replaceChildren();
        if (term.length < 2) {
            status.textContent = 'Escribe al menos dos caracteres.';
            return;
        }
        status.textContent = 'Buscando graduandos…';
        try {
            const { resultados } = await api('graduandos', { consulta: term });
            if (version !== searchVersion || mode !== 'codigo' || busy || pending) return;
            status.textContent = !resultados.length ? 'Sin resultados.' : resultados.length === 20 ?
                'Se muestran hasta 20 resultados. Escribe más caracteres para acotar la búsqueda.' :
                resultados.length + (resultados.length === 1 ? ' resultado' : ' resultados');
            for (const person of resultados) {
                const item = document.createElement('li');
                const button = document.createElement('button');
                const details = document.createElement('span');
                button.type = 'button';
                button.className = 'secondary';
                button.textContent = person.nombre;
                details.textContent = person.codigo_universitario + ' · ' + person.escuela_profesional;
                button.append(details);
                button.addEventListener('click', () => void lookup('codigo', person.codigo_universitario));
                item.append(button);
                list.append(item);
            }
        } catch (error) {
            if (version === searchVersion) status.textContent = error instanceof ApiError ? error.message : 'No se pudo realizar la búsqueda.';
        }
    }
    function select(kind, selected) {
        if (busy || pending) return;
        type = kind;
        const group = type === 'grupo';
        const multiple = type !== 'graduando';
        byId('confirm-label').textContent = group ? 'El grupo incluye al graduando y sus acompañantes.' :
            multiple ? 'Confirma cuántos acompañantes ingresarán.' : 'Confirma el ingreso personal del graduando.';
        byId('count-caption').textContent = group ? 'Personas en total' : 'Cantidad de acompañantes';
        byId('guest-count-label').hidden = !multiple;
        const count = byId('guest-count');
        count.replaceChildren();
        for (let n = group ? 2 : 1; n <= pass.disponibles + Number(group); n++) count.add(new Option(n, n));
        if (selected) count.value = selected;
        else if (group) count.value = String(pass.disponibles + 1);
        byId('confirm-form').hidden = false;
        (multiple && !selected ? count : byId('confirm-button')).focus();
    }
    function persist(value) {
        if (value) localStorage.setItem(key, JSON.stringify(value));
        else localStorage.removeItem(key);
        pending = value;
    }
    function showRecovery() {
        recovery.hidden = false;
        record.hidden = true;
        scan.hidden = true;
        byId('operation-retry').hidden = true;
    }
    function clearRecovery() {
        persist(null);
        recovery.hidden = true;
        record.hidden = !pass;
        scan.hidden = false;
    }
    async function submitAdmission() {
        if (busy || !pending) return;
        busy = true;
        byId('confirm-button').disabled = true;
        byId('operation-retry').disabled = true;
        notice('Confirmando ingreso…', false, 'busy');
        try {
            const result = await api('ingresar', pending);
            render(result.pase);
            void refreshControlSummary();
            clearRecovery();
            if (result.operacion.estado === 'confirmado') notice('Registro exitoso.', false, 'success');
            else notice('La operación figura como anulada.');
        } catch (error) {
            if (error instanceof ApiError && [404,409,422].includes(error.status)) {
                clearRecovery();
                if (error.data.pase) render(error.data.pase);
                notice(error.message, true);
            } else {
                showRecovery();
                notice('Resultado pendiente de verificar. Consulta la operación.', true);
            }
        } finally {
            busy = false;
            byId('confirm-button').disabled = false;
            byId('operation-retry').disabled = false;
        }
    }
    async function checkOperation() {
        if (busy || !pending) return;
        busy = true;
        byId('operation-check').disabled = true;
        try {
            const result = await api('operacion', { operacion: pending.operacion });
            if (result.operacion) {
                pass = null;
                clearRecovery();
                search.value = '';
                if (result.operacion.estado === 'confirmado') {
                    void refreshControlSummary();
                    notice('Registro exitoso. Puedes consultar el pase para ver el saldo actualizado.', false, 'success');
                } else notice('La operación figura como anulada.');
                search.focus();
            } else {
                byId('operation-retry').hidden = false;
                notice('Aún no hay un resultado confirmado. Puedes reintentar con el mismo identificador.');
            }
        } catch { notice('No se pudo verificar el resultado. Vuelve a consultar cuando haya conexión.', true); }
        finally { busy = false; byId('operation-check').disabled = false; }
    }
    byId('start-camera').addEventListener('click', () => {
        if (busy || pending) return;
        pass = null;
        type = '';
        record.hidden = true;
        notice('');
        void startCamera();
    });
    choice.addEventListener('change', startCamera);
    byId('stop-camera').addEventListener('click', stopCamera);
    byId('manual-button').addEventListener('click', () => {
        stopCamera();
        const manual = mode !== 'codigo';
        mode = manual ? 'codigo' : 'qr';
        clearTimeout(searchTimer);
        searchVersion++;
        manualResults.hidden = !manual;
        byId('search-label').textContent = manual ? 'Nombres, apellidos o código universitario' : 'Lector QR de teclado';
        byId('search-submit').textContent = manual ? 'Buscar graduando' : 'Consultar QR';
        byId('manual-button').textContent = manual ? 'Usar lector QR de teclado' : 'Búsqueda manual';
        search.value = '';
        if (manual) void searchByName();
        search.focus();
    });
    search.addEventListener('input', () => {
        if (mode !== 'codigo') return;
        clearTimeout(searchTimer);
        searchVersion++;
        byId('manual-list').replaceChildren();
        byId('manual-status').textContent = '';
        searchTimer = setTimeout(searchByName, 250);
    });
    byId('search-form').addEventListener('submit', event => {
        event.preventDefault();
        clearTimeout(searchTimer);
        if (mode === 'codigo') void searchByName();
        else void lookup('qr', search.value);
    });
    byId('select-person').addEventListener('click', () => select('graduando'));
    byId('select-guest').addEventListener('click', () => select('invitado'));
    byId('select-group').addEventListener('click', () => select('grupo'));
    document.querySelectorAll('[data-guest-quick]').forEach(button => {
        button.addEventListener('click', () => select('invitado', button.dataset.guestQuick));
    });
    byId('next-qr').addEventListener('click', () => {
        if (busy || pending) return;
        pass = null; type = '';
        record.hidden = true; scan.hidden = false;
        notice('');
        search.value = '';
        if (mode === 'codigo') byId('manual-button').click();
        search.focus();
    });
    byId('confirm-form').addEventListener('submit', event => {
        event.preventDefault();
        if (busy || pending || !pass || !type) return;
        const operacion = Array.from(crypto.getRandomValues(new Uint8Array(16)), value => value.toString(16).padStart(2, '0')).join('');
        try {
            persist({ operacion, pase: pass.id, tipo: type, cantidad: type === 'graduando' ? 1 : Number(byId('guest-count').value) });
        } catch { notice('El navegador no pudo guardar la referencia de recuperación. Habilita el almacenamiento local.', true); return; }
        void submitAdmission();
    });
    byId('operation-check').addEventListener('click', checkOperation);
    byId('operation-retry').addEventListener('click', submitAdmission);
    window.addEventListener('online', connection);
    window.addEventListener('offline', connection);
    window.addEventListener('pagehide', stopCamera);
    connection();
    if (pending) showRecovery();
    else search.focus();
}
