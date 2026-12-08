<?php
require __DIR__ . '/includes/conexion.php';

$id = filter_var($_GET['id'] ?? $_POST['id'] ?? null, FILTER_VALIDATE_INT);
if (!$id) {
    header('Location: productos.php');
    exit;
}

$stmt = $pdo->prepare('SELECT id_producto, nombre, marca, procesador, descripcion, precio, stock, activo FROM productos WHERE id_producto = :id');
$stmt->execute([':id' => $id]);
$producto = $stmt->fetch();

if (!$producto) {
    header('Location: productos.php?msg=error_no_existe');
    exit;
}

$stmtImg = $pdo->prepare('SELECT url FROM imagenes_producto WHERE id_producto = :id ORDER BY orden, id_imagen LIMIT 3');
$stmtImg->execute([':id' => $id]);
$imagenes = $stmtImg->fetchAll(PDO::FETCH_COLUMN);
while (count($imagenes) < 3) {
    $imagenes[] = '';
}

$errores = [];
$datos = [
    'nombre' => $producto['nombre'],
    'procesador' => $producto['procesador'] ?? '',
    'descripcion' => $producto['descripcion'] ?? '',
    'precio' => (string) $producto['precio'],
    'stock' => (string) $producto['stock'],
    'activo' => (int) $producto['activo'],
    'imagen1' => $imagenes[0],
    'imagen2' => $imagenes[1],
    'imagen3' => $imagenes[2],
];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $datos['nombre'] = trim($_POST['nombre'] ?? '');
    $datos['procesador'] = trim($_POST['procesador'] ?? '');
    $datos['descripcion'] = trim($_POST['descripcion'] ?? '');
    $datos['precio'] = $_POST['precio'] ?? '';
    $datos['stock'] = $_POST['stock'] ?? '';
    $datos['activo'] = isset($_POST['activo']) ? 1 : 0;
    $datos['imagen1'] = trim($_POST['imagen1'] ?? '');
    $datos['imagen2'] = trim($_POST['imagen2'] ?? '');
    $datos['imagen3'] = trim($_POST['imagen3'] ?? '');

    $precio = filter_var($datos['precio'], FILTER_VALIDATE_FLOAT);
    $stock = filter_var($datos['stock'], FILTER_VALIDATE_INT);

    if ($datos['nombre'] === '') $errores[] = 'El nombre es obligatorio.';
    if (strlen($datos['nombre']) > 120) $errores[] = 'El nombre es demasiado largo.';
    if ($precio === false || $precio < 0) $errores[] = 'Precio no válido.';
    if ($stock === false || $stock < 0) $errores[] = 'Stock no válido.';
    if (strlen($datos['procesador']) > 80 || strlen($datos['descripcion']) > 500) $errores[] = 'Texto demasiado largo.';
    if (strlen($datos['imagen1']) > 255 || strlen($datos['imagen2']) > 255 || strlen($datos['imagen3']) > 255) $errores[] = 'Ruta de imagen demasiado larga.';

    if (empty($errores)) {
        try {
            $pdo->beginTransaction();
            $stmt = $pdo->prepare(
                'UPDATE productos
                 SET nombre = :nombre, procesador = :procesador, descripcion = :descripcion, precio = :precio, stock = :stock, activo = :activo
                 WHERE id_producto = :id'
            );
            $stmt->execute([
                ':nombre' => $datos['nombre'],
                ':procesador' => $datos['procesador'],
                ':descripcion' => $datos['descripcion'],
                ':precio' => $precio,
                ':stock' => (int) $stock,
                ':activo' => $datos['activo'],
                ':id' => $id,
            ]);

            $stmt = $pdo->prepare('DELETE FROM imagenes_producto WHERE id_producto = :id');
            $stmt->execute([':id' => $id]);

            $stmtImg = $pdo->prepare('INSERT INTO imagenes_producto (id_producto, url, orden) VALUES (:id, :url, :orden)');
            $orden = 1;
            foreach ([$datos['imagen1'], $datos['imagen2'], $datos['imagen3']] as $url) {
                if ($url !== '') {
                    $stmtImg->execute([':id' => $id, ':url' => $url, ':orden' => $orden]);
                    $orden++;
                }
            }
            $pdo->commit();
            header('Location: productos.php?msg=actualizado');
            exit;
        } catch (PDOException $e) {
            if ($pdo->inTransaction()) $pdo->rollBack();
            $errores[] = 'Error al actualizar: ' . $e->getMessage();
        }
    }

    $datos['precio'] = (string) $datos['precio'];
    $datos['stock'] = (string) $datos['stock'];
}

$tituloPagina = 'Editar producto';
require __DIR__ . '/includes/header.php';
?>

<div class="barra">
    <h2>Editar producto</h2>
    <a class="btn btn-claro" href="productos.php">Volver al listado</a>
</div>

<?php if ($errores): ?>
    <div class="errores">
        <ul>
            <?php foreach ($errores as $e): ?>
                <li><?= htmlspecialchars($e) ?></li>
            <?php endforeach; ?>
        </ul>
    </div>
<?php endif; ?>

<form class="formulario" method="post" action="editar_producto.php">
    <input type="hidden" name="id" value="<?= (int) $id ?>">

    <div class="campo">
        <label for="nombre">Nombre</label>
        <input type="text" id="nombre" name="nombre" maxlength="120" required value="<?= htmlspecialchars($datos['nombre']) ?>">
    </div>

    <div class="campo">
        <label for="precio">Precio</label>
        <input type="number" id="precio" name="precio" step="0.01" min="0" required value="<?= htmlspecialchars($datos['precio']) ?>">
    </div>

    <div class="campo">
        <label for="stock">Stock</label>
        <input type="number" id="stock" name="stock" step="1" min="0" required value="<?= htmlspecialchars($datos['stock']) ?>">
    </div>

    <div class="campo">
        <label for="procesador">Procesador</label>
        <input type="text" id="procesador" name="procesador" maxlength="80" value="<?= htmlspecialchars($datos['procesador']) ?>">
    </div>

    <div class="campo">
        <label for="descripcion">Descripción</label>
        <textarea id="descripcion" name="descripcion" maxlength="500"><?= htmlspecialchars($datos['descripcion']) ?></textarea>
    </div>

    <div class="campo">
        <label for="imagen1">Imagen 1 (ruta o URL)</label>
        <input type="text" id="imagen1" name="imagen1" maxlength="255" value="<?= htmlspecialchars($datos['imagen1']) ?>">
    </div>

    <div class="campo">
        <label for="imagen2">Imagen 2 (ruta o URL)</label>
        <input type="text" id="imagen2" name="imagen2" maxlength="255" value="<?= htmlspecialchars($datos['imagen2']) ?>">
    </div>

    <div class="campo">
        <label for="imagen3">Imagen 3 (ruta o URL)</label>
        <input type="text" id="imagen3" name="imagen3" maxlength="255" value="<?= htmlspecialchars($datos['imagen3']) ?>">
    </div>

    <div class="campo">
        <label>
            <input type="checkbox" name="activo" value="1" <?= $datos['activo'] ? 'checked' : '' ?>>
            Producto activo
        </label>
    </div>

    <div class="botones">
        <button class="btn" type="submit">Guardar cambios</button>
        <a class="btn btn-claro" href="productos.php">Cancelar</a>
    </div>
</form>

<?php require __DIR__ . '/includes/footer.php'; ?>
