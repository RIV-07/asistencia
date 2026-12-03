<?php
$indicators = [
    'padron' => 'Total de graduandos en el padrón',
    'graduandos' => 'Graduandos asistentes',
    'invitados' => 'Invitados registrados',
    'total' => 'Total de ingresos',
];
$indicatorIcons = [
    'padron' => 'M5 3h14v18H5z M8 8h8 M8 12h8 M8 16h5',
    'graduandos' => 'm2 9 10-5 10 5-10 5-10-5z M6 11v6c3 3 9 3 12 0v-6',
    'invitados' => 'M9 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8z M2 21v-2a7 7 0 0 1 14 0v2 M18 5a3 3 0 0 1 0 6 M18 15a5 5 0 0 1 4 5',
    'total' => 'M4 21V3h11v18 M9 12h1 M16 12h6 M19 9l3 3-3 3',
];
?>
<section id="control" data-actor="<?= e($user['id']) ?>" class="control">
    <div class="control-connection">
        <span id="conexion" class="badge" role="status"></span>
    </div>
    <div class="stats" aria-label="Resumen de asistencia">
        <?php foreach ($indicators as $key => $label): ?>
            <article class="card stat">
                <svg class="stat-icon" viewBox="0 0 24 24" aria-hidden="true">
                    <path d="<?= e($indicatorIcons[$key]) ?>"/>
                </svg>
                <h2><?= e($label) ?></h2>
                <strong data-control-stat="<?= e($key) ?>"><?= e($summary[$key]) ?></strong>
            </article>
        <?php endforeach; ?>
    </div>
    <?php if ($event['estado'] !== 'activo'): ?>
        <p class="notice event-closed"><strong>El evento está cerrado.</strong> Puedes consultar fichas. El registro de ingresos está deshabilitado.</p>
    <?php endif; ?>
    <p id="control-notice" class="notice" role="status" hidden></p>
    <div class="control-desk">
        <section class="card stack scanner-card" id="scan">
            <h2>Escanear QR</h2>
            <div class="scanner-ready" aria-hidden="true">
                <svg viewBox="0 0 52 52"><path d="M4 4h16v16H4zM32 4h16v16H32zM4 32h16v16H4zM9 9h6v6H9zM37 9h6v6h-6zM9 37h6v6H9zM25 4v7m0 6v9h-9m9 9v13m7-22h7m9 0v7m-16 0h9v8h7m-16 0v7m9-1h7"/></svg>
            </div>
            <div class="actions">
                <button type="button" id="start-camera">Escanear QR</button>
                <button type="button" id="manual-button" class="secondary">Usar lector QR de teclado</button>
            </div>
            <div id="camera" hidden class="stack">
                <label>Cámara<select id="camera-choice"><option value="">Preferir cámara trasera</option></select></label>
                <div class="scan-frame">
                    <video id="video" autoplay playsinline muted aria-label="Vista de la cámara"></video>
                    <div class="scan-guide" aria-hidden="true">
                    </div>
                </div>
                <button type="button" class="secondary" id="stop-camera">Detener cámara</button>
            </div>
        </section>
        <div class="control-side">
            <section class="card stack">
                <h2>Búsqueda manual</h2>
                <form id="search-form" class="stack">
                    <label id="search-label" for="search-value">Nombres, apellidos o código universitario</label>
                    <input id="search-value" required maxlength="80" autocomplete="off" autocapitalize="off" spellcheck="false">
                    <button type="submit" class="secondary" id="search-submit">Buscar graduando</button>
                </form>
                <div id="manual-results" class="stack" hidden>
                    <p id="manual-status" role="status"></p>
                    <ul id="manual-list" class="stack">
                    </ul>
                </div>
            </section>
            <section class="card stack">
                <h2>Actividad reciente</h2>
                <ul class="activity-list" id="control-activity">
                    <?php foreach ($activity as $item): ?>
                        <li><span><?= $item['tipo_ingreso'] === 'graduando'?'Graduando registrado':'Acompañantes registrados · ' . $item['cantidad'] ?></span><time><?= e($item['hora']) ?></time></li>
                    <?php endforeach; ?>
                    <?php if (!$activity): ?>
                        <li>Sin ingresos registrados.</li>
                    <?php endif; ?>
                </ul>
            </section>
        </div>
        <section class="card record-shell">
            <p class="record-placeholder">Escanea un QR o busca a un graduando para cargar su ficha.</p>
            <div class="stack" id="record" hidden>
                <p class="record-ready" id="record-ready"></p>
                <div>
                    <p class="eyebrow" id="record-school"></p>
                    <h2 id="record-name"></h2>
                    <p id="record-code"></p>
                </div>
                <dl>
                    <dt>Ingreso personal</dt>
                    <dd id="record-personal"></dd>
                    <dt>Invitados autorizados</dt>
                    <dd id="record-limit"></dd>
                    <dt>Invitados registrados</dt>
                    <dd id="record-guests"></dd>
                    <dt>Invitaciones disponibles</dt>
                    <dd id="record-left"></dd>
                </dl>
                <div id="guest-slots" class="slots" aria-label="Estado de las invitaciones">
                </div>
                <div class="actions">
                    <button id="select-person" type="button">Registrar graduando</button>
                    <button id="select-guest" type="button" class="secondary">Registrar acompañantes</button>
                    <button id="select-group" type="button" class="secondary">Registrar grupo</button>
                </div>
                <div class="group-quick actions" aria-label="Selección rápida de acompañantes">
                    <?php for ($number = 1;$number <= (int)$event['limite_invitados'];$number++): ?>
                        <button type="button" class="secondary" data-guest-quick="<?= $number ?>" aria-label="Registrar <?= $number ?> acompañantes">+<?= $number ?></button>
                    <?php endfor; ?>
                </div>
                <form id="confirm-form" class="stack" hidden>
                    <p id="confirm-label"></p>
                    <label id="guest-count-label"><span id="count-caption">Cantidad de acompañantes</span><select id="guest-count"></select></label>
                    <button type="submit" id="confirm-button">Confirmar ingreso</button>
                </form>
                <button id="next-qr" type="button" class="secondary">Escanear siguiente QR</button>
            </div>
        </section>
    </div>
    <section id="recovery" class="card stack" hidden>
        <p>Hay una confirmación pendiente. Consulta su resultado para recuperar el estado.</p>
        <button id="operation-check" type="button">Consultar operación</button>
        <button id="operation-retry" class="secondary" type="button" hidden>Reintentar la misma operación</button>
    </section>
</section>
