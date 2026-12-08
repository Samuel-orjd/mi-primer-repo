<?php
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}
?>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><?= htmlspecialchars($tituloPagina ?? 'Gestión de usuarios') ?></title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
<header class="encabezado">
    <div class="contenedor barra">
        <h1>PCS <span>Pagina</span></h1>
        <nav class="nav" aria-label="Navegación principal">
            <a href="DASHBOARD.php">Dashboard</a>
            <a href="index.php">Usuarios</a>
            <a href="productos.php">Productos</a>
            <a href="DASHBOARD.php#contacto">Contacto</a>
            <?php if (isset($_SESSION['id_usuario'])): ?>
                <span class="nav-usuario"><?= htmlspecialchars($_SESSION['nombre'] ?? 'Usuario') ?></span>
                <a href="logout.php">Salir</a>
            <?php else: ?>
                <a href="login.php">Ingresar</a>
            <?php endif; ?>
        </nav>
    </div>
</header>
<main class="contenedor">
