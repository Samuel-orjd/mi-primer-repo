<?php
require __DIR__ . '/includes/conexion.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Location: productos.php');
    exit;
}

$msg = 'error_eliminar';
$id = filter_var($_POST['id'] ?? null, FILTER_VALIDATE_INT);

if ($id) {
    try {
        $pdo->beginTransaction();
        $stmt = $pdo->prepare('DELETE FROM imagenes_producto WHERE id_producto = :id');
        $stmt->execute([':id' => $id]);
        $stmt = $pdo->prepare('DELETE FROM productos WHERE id_producto = :id');
        $stmt->execute([':id' => $id]);
        $pdo->commit();
        $msg = $stmt->rowCount() > 0 ? 'eliminado' : 'error_no_existe';
    } catch (PDOException $e) {
        if ($pdo->inTransaction()) $pdo->rollBack();
        $msg = (isset($e->errorInfo[1]) && (int) $e->errorInfo[1] === 1451)
            ? 'error_relaciones'
            : 'error_eliminar';
    }
}

header('Location: productos.php?msg=' . $msg);
exit;
