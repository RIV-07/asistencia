<form method="post" class="card fields">
    <?= field() ?>
    <label>Nombre
    <input name="nombre" required maxlength="160" value="<?= e($event['nombre']) ?>"></label>
    <label>Fecha y hora de Lima
    <input name="fecha" type="datetime-local" value="<?= e(str_replace(' ', 'T', substr($event['fecha'] ?? '', 0, 16))) ?>"></label>
    <label>Lugar
    <input name="lugar" maxlength="160" value="<?= e($event['lugar']) ?>"></label>
    <label>Aforo máximo
    <input name="aforo" type="number" min="1" max="1000000" value="<?= e($event['aforo_maximo']) ?>"></label>
    <label>Cupos reservados para personal
    <input name="reservados" type="number" min="0" required value="<?= e($event['cupos_reservados_personal']) ?>"></label>
    <label>Invitados por graduando
    <input name="invitados" type="number" min="0" max="4" required value="<?= e($event['limite_invitados']) ?>"></label>
    <label>Estado<select name="estado"><?php options(['cerrado' => 'Cerrado', 'activo' => 'Activo'], $event['estado']); ?></select></label>
    <div class="actions">
        <button>Guardar configuración</button>
    </div>
</form>
