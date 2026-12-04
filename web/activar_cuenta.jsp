<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Activar Banca en Línea - Banco Académico UDB</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css">
</head>
<body>
    <div class="login-wrapper">
        <div class="login-card" style="max-width: 460px;">
            <h1>Activar Banca en Línea</h1>
            <p class="subtitle">Valida tu identidad de cliente y crea tus credenciales de acceso</p>

            <% if (request.getAttribute("error") != null) { %>
                <div class="alert alert-error"><%= request.getAttribute("error") %></div>
            <% } %>

            <form action="${pageContext.request.contextPath}/LoginServlet" method="POST">
                <input type="hidden" name="accion" value="activar">

                <div class="form-group">
                    <label for="dui">Número de DUI Registrado (########-#)</label>
                    <input type="text" id="dui" name="dui" required placeholder="12345678-9"
                           value="<%= request.getAttribute("duiPrevio") != null ? request.getAttribute("duiPrevio") : "" %>">
                </div>

                <div class="form-group">
                    <label for="correo">Correo Electrónico Registrado en el Banco</label>
                    <input type="email" id="correo" name="correo" required placeholder="cliente@correo.com"
                           value="<%= request.getAttribute("correoPrevio") != null ? request.getAttribute("correoPrevio") : "" %>">
                </div>

                <div class="form-group">
                    <label for="username">Nuevo Nombre de Usuario</label>
                    <input type="text" id="username" name="username" required placeholder="ej. carlos.mendez"
                           value="<%= request.getAttribute("usernamePrevio") != null ? request.getAttribute("usernamePrevio") : "" %>">
                </div>

                <div class="form-group">
                    <label for="password">Nueva Contraseña (mínimo 6 caracteres)</label>
                    <input type="password" id="password" name="password" required minlength="6"
                           placeholder="Cree su contraseña">
                </div>

                <div class="form-group">
                    <label for="confirmarPassword">Confirmar Contraseña</label>
                    <input type="password" id="confirmarPassword" name="confirmarPassword" required minlength="6"
                           placeholder="Repita su contraseña">
                </div>

                <button type="submit" class="btn btn-success" style="width: 100%; margin-top: 8px;">
                    Crear Usuario y Activar Acceso
                </button>
            </form>

            <div style="text-align: center; margin-top: 16px;">
                <a href="${pageContext.request.contextPath}/login.jsp" style="color: #2563eb; text-decoration: none; font-size: 0.9rem; font-weight: 600;">
                    ← Volver al Inicio de Sesión
                </a>
            </div>
        </div>
    </div>
</body>
</html>