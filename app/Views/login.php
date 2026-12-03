<section class="card narrow">
    <h1><?= e($title) ?></h1>
    <form class="stack" method="post" action="<?= e(url($route)) ?>">
        <?= field() ?>
        <label>Usuario
        <input name="usuario" autocomplete="username" maxlength="64" required></label>
        <label>Contraseña
        <input type="password" name="password" autocomplete="current-password" required></label>
        <button>Iniciar sesión</button>
    </form>
</section>
