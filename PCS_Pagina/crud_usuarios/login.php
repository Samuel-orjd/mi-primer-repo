<?php
session_start();
require __DIR__ . '/includes/conexion.php';

if (isset($_SESSION['id_usuario'])) {
    header('Location: DASHBOARD.php');
    exit;
}

$errores = [];
$correo = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $correo = trim($_POST['correo'] ?? '');
    $contrasena = $_POST['contrasena'] ?? '';

    if (!filter_var($correo, FILTER_VALIDATE_EMAIL)) {
        $errores[] = 'El correo no es válido.';
    }
    if ($contrasena === '') {
        $errores[] = 'La contraseña es obligatoria.';
    }

    if (empty($errores)) {
        $stmt = $pdo->prepare('SELECT id_usuario, nombre, apellido, correo, contrasena_hash, rol FROM usuarios WHERE correo = :correo LIMIT 1');
        $stmt->execute([':correo' => $correo]);
        $usuario = $stmt->fetch();

        if ($usuario && password_verify($contrasena, $usuario['contrasena_hash'])) {
            session_regenerate_id(true);
            $_SESSION['id_usuario'] = (int) $usuario['id_usuario'];
            $_SESSION['nombre'] = $usuario['nombre'];
            $_SESSION['apellido'] = $usuario['apellido'];
            $_SESSION['correo'] = $usuario['correo'];
            $_SESSION['rol'] = $usuario['rol'];
            header('Location: DASHBOARD.php');
            exit;
        }

        $errores[] = 'Correo o contraseña incorrectos.';
    }
}

$tituloPagina = 'Iniciar sesión';
require __DIR__ . '/includes/header.php';
?>

<div class="barra">
    <h2>Iniciar sesión</h2>
</div>

<?php if (isset($_GET['msg']) && $_GET['msg'] === 'saliste'): ?>
    <div class="mensaje">Sesión cerrada correctamente.</div>
<?php endif; ?>

<?php if ($errores): ?>
    <div class="errores">
        <ul>
            <?php foreach ($errores as $e): ?>
                <li><?= htmlspecialchars($e) ?></li>
            <?php endforeach; ?>
        </ul>
    </div>
<?php endif; ?>

<form class="formulario" method="post" action="login.php" novalidate>
    <div class="campo">
        <label for="correo">Correo</label>
        <input id="correo" name="correo" type="email" maxlength="120" required value="<?= htmlspecialchars($correo) ?>">
    </div>
    <div class="campo">
        <label for="contrasena">Contraseña</label>
        <input id="contrasena" name="contrasena" type="password" required>
    </div>
    <div class="botones">
        <button class="btn" type="submit">Entrar</button>
        <a class="btn btn-claro" href="index.php">Volver</a>
    </div>
</form>

<?php require __DIR__ . '/includes/footer.php'; ?>
