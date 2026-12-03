<?php
$guests = (int) $pass['limite_invitados'];
$used = (int) $pass['invitados'];
?>
<header class="vip-heading">
    <p class="ceremony-kicker">Graduación 2026 <span>Campus Tarapoto</span></p>
    <h1>Hannah <em>More</em> <i>2026</i></h1>
</header>

<article class="card pass vip-pass" aria-labelledby="graduate-name">
    <?php if (!empty($demo)): ?>
        <p class="notice demo-pass-notice">Pase de prueba local. Este QR no permite registrar ingresos.</p>
    <?php endif; ?>

    <div class="pass-identity">
        <h2 class="vip-ready"><span aria-hidden="true">❧</span> ¡Tu pase está listo! <span aria-hidden="true">❧</span></h2>
        <div class="vip-student">
            <div class="vip-cap" aria-hidden="true">
                <svg viewBox="0 0 48 48"><path d="m3 19 21-10 21 10-21 10-21-10Zm8 7v8l13 7 13-7v-8m8-7v14"/></svg>
            </div>
            <div>
                <h3 id="graduate-name"><?= e($pass['nombre']) ?></h3>
                <p><?= e($pass['escuela_profesional']) ?></p>
                <p class="vip-code">Código universitario: <strong><?= e($pass['codigo_universitario']) ?></strong></p>
            </div>
        </div>
        <p class="vip-entry"><span aria-hidden="true">✓</span> Tu ingreso como graduando está incluido en este pase.</p>
    </div>

    <div class="pass-code">
        <img class="qr" src="<?= e(url('pase/qr')) ?>" alt="Código QR del pase">
    </div>

    <div class="vip-guests">
        <strong><?= $guests ?> <?= $guests === 1 ? 'acompañante autorizado' : 'acompañantes autorizados' ?></strong>
        <ul class="pass-seats" aria-label="Estado de las invitaciones">
            <?php for ($seat = 1; $seat <= $guests; $seat++): ?>
                <li class="<?= $seat <= $used ? 'seat-used' : '' ?>" title="<?= $seat <= $used ? 'Invitación utilizada' : 'Invitación disponible' ?>">
                    <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="7" r="4"/><path d="M4 22v-2a8 8 0 0 1 16 0v2Z"/></svg>
                    <span class="vip-sr-only">Invitación <?= $seat ?> <?= $seat <= $used ? 'utilizada' : 'disponible' ?></span>
                </li>
            <?php endfor; ?>
        </ul>
    </div>

    <div class="actions pass-actions">
        <a class="button" data-qr-download href="<?= e(url('pase/qr?descargar=1')) ?>">
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3v12m-4-4 4 4 4-4M4 16v4h16v-4"/></svg>Descargar
        </a>
        <button type="button" data-qr-share class="secondary">
            <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="5" cy="12" r="3"/><circle cx="18" cy="5" r="3"/><circle cx="18" cy="19" r="3"/><path d="m8 10 7-4M8 14l7 4"/></svg>Compartir
        </button>
        <form method="post" action="<?= e(url('pase/cerrar')) ?>">
            <?= field() ?>
            <button class="secondary"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="m10 5-7 7 7 7m-7-7h10a7 7 0 0 1 7 7"/></svg>Volver</button>
        </form>
    </div>
    <p class="download-feedback" id="download-feedback" role="status"></p>
</article>
<canvas id="pass-confetti" aria-hidden="true" hidden></canvas>