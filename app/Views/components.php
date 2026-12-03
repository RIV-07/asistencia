<?php

declare(strict_types = 1);

function options(array $items, string $selected = ''): void {
    foreach ($items as $key => $label) {
        echo '<option value="' . e($key) . '"' . ((string)$key === $selected?' selected':'') . '>' . e($label) . '</option>';
    }
}
function table(array $headers, array $rows): void {
    ?>
<div class="scroll">
    <table>
        <thead>
            <tr>
                <?php foreach ($headers as $header): ?>
                    <th scope="col"><?= e($header) ?></th>
                <?php endforeach; ?>
            </tr>
        </thead>
        <tbody>
            <?php foreach ($rows as $row): ?>
                <tr>
                    <?php foreach ($row as $cell): ?>
                        <td><?= e($cell) ?></td>
                    <?php endforeach; ?>
                </tr>
            <?php endforeach; ?>
            <?php if (!$rows): ?>
                <tr>
                    <td colspan="<?= count($headers) ?>">Sin registros.</td>
                </tr>
            <?php endif; ?>
        </tbody>
    </table>
</div>
<?php
}
function pages(string $path, int $page, array $rows, array $filters = []): void {
    ?>
<nav class="actions pagination" aria-label="Paginación">
    <?php if ($page>1): ?>
        <a class="button secondary" href="<?= e(url($path . '?' . http_build_query($filters+['pagina' => $page-1]))) ?>">Anterior</a>
    <?php endif; ?>
    <span>Página <?= $page ?></span>
    <?php if (count($rows)>25): ?>
        <a class="button secondary" href="<?= e(url($path . '?' . http_build_query($filters+['pagina' => $page+1]))) ?>">Siguiente</a>
    <?php endif; ?>
</nav>
<?php
}
function personFields(array $person): void {
    foreach (FIELDS as $key => $label): ?>
<label><?= e($label) ?>
<input name="<?= e($key) ?>" value="<?= e($person[$key] ?? '') ?>" <?= $key === 'apellido_materno'?'':'required' ?> maxlength="<?= ['codigo_universitario' => 32, 'apellido_paterno' => 100, 'apellido_materno' => 100][$key] ?? 160 ?>"></label>
<?php endforeach;
}
