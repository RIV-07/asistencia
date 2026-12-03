<section class="portal-start reference-portal" aria-labelledby="promotion-title">
    <picture class="portal-art" aria-hidden="true">
        <source media="(max-width: 600px)" srcset="<?= e(asset('img/majorado.png')) ?>">
        <img src="<?= e(asset('img/pagina.png')) ?>" alt="" fetchpriority="high">
    </picture>
    <div class="portal-copy">
        <p class="ceremony-kicker">Graduación 2026 <span>Campus Tarapoto</span></p>
        <svg class="promotion-mark" viewBox="0 0 64 48" aria-hidden="true"><path d="m3 17 29-13 29 13-29 13-29-13Zm13 6v14l16 7 16-7V23m13-6v19"/><path d="M32 17c8 0 15 2 20 5"/></svg>
        <h1 id="promotion-title"><span>Hannah</span> <em>More</em></h1>
        <p class="promotion-year">Promoción 2026</p>
        <p class="portal-welcome">Tu esfuerzo te ha traído hasta aquí.<br><em>Ahora es momento de celebrar.</em></p>
        <form method="post" action="<?= e(url()) ?>" class="stack code-form" data-pass-form>
            <?= field() ?>
            <label for="graduate-code">Código universitario</label>
            <input id="graduate-code" name="codigo" placeholder="Ingresa tu código universitario" required maxlength="32" pattern="[A-Za-z0-9]{1,32}" autocomplete="off" spellcheck="false">
            <button>Obtener mi código QR</button>
            <p class="field-error" id="graduate-code-error" aria-live="polite" hidden></p>
        </form>
        <div class="invitation-note">
            <svg viewBox="0 0 32 24" aria-hidden="true"><circle cx="16" cy="7" r="4"/><path d="M8 23v-3a8 8 0 0 1 16 0v3M5 10a3 3 0 1 0 0-6 3 3 0 0 0 0 6Zm22 0a3 3 0 1 0 0-6 3 3 0 0 0 0 6ZM1 22v-3a6 6 0 0 1 6-6m24 9v-3a6 6 0 0 0-6-6"/></svg>
            <div>
                <strong>4 acompañantes autorizados</strong><span>Además de tu ingreso como graduando.</span>
            </div>
        </div>
    </div>
</section>
