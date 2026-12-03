<section class="card narrow">
    <h1>Confirmar acceso</h1>
    <form method="post" class="stack" action="<?= e(url('control/pin')) ?>">
        <?= field() ?>
        <label>PIN privado
        <input type="password" name="pin" inputmode="numeric" pattern="[0-9]{8,20}" maxlength="20" required></label>
        <button>Continuar</button>
    </form>
</section>
