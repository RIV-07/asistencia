import { api, byId } from './browser.js';

if (byId('stats')) {
    const stats = Array.from(document.querySelectorAll('[data-stat]'));
    const charts = Array.from(document.querySelectorAll('[data-progress]'));
    const refresh = async () => {
        if (document.hidden) return;
        try {
            const { estadisticas } = await api('estadisticas');
            for (const node of stats) {
                const value = estadisticas[node.dataset.stat];
                node.textContent = value == null ? 'Sin configurar' : (
                    node.dataset.stat === 'Porcentaje de capacidad' ? value + ' %' : value
                );
            }
            byId('capacity').value = estadisticas['Porcentaje de capacidad'] ?? 0;
            for (const bar of charts) {
                const group = bar.dataset.progress;
                const count = estadisticas[group + ' registrados'];
                bar.max = Math.max(1, count, estadisticas[group + ' autorizados']);
                bar.value = count;
            }
            byId('stats-status').textContent = '';
        } catch {
            byId('stats-status').textContent = 'No se pudieron actualizar las cifras. Se muestran los últimos datos recibidos.';
        }
    };
    setInterval(refresh, 10000);
}
