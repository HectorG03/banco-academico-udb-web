<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Acceso al Sistema Bancario Web</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css">
</head>
<body>
    <div class="login-wrapper">
        <div class="login-card">
            <h1>Banco Académico UDB</h1>
            <p class="subtitle">Portal Web de Gestión Financiera</p>

            <%
                String error = (String) request.getAttribute("error");
                String paramError = request.getParameter("error");
                String paramMsg = request.getParameter("msg");
                String usernamePrevio = (String) request.getAttribute("usernamePrevio");

                if (error != null) {
            %>
                <div class="alert alert-error"><%= error %></div>
            <% } else if ("sesion".equals(paramError)) { %>
                <div class="alert alert-error">Debe iniciar sesión para acceder al sistema.</div>
            <% } else if ("logout".equals(paramMsg)) { %>
                <div class="alert alert-info">Sesión cerrada correctamente.</div>
            <% } else if ("activado".equals(paramMsg)) { %>
                <div class="alert alert-success">¡Banca en Línea activada con éxito! Ya puede iniciar sesión con su usuario y contraseña.</div>
            <% } %>

            <form action="${pageContext.request.contextPath}/LoginServlet" method="POST">
                <div class="form-group">
                    <label for="username">Usuario</label>
                    <input type="text" id="username" name="username" required
                           value="<%= usernamePrevio != null ? usernamePrevio : "" %>"
                           placeholder="Ingrese su usuario">
                </div>

                <div class="form-group">
                    <label for="password">Contraseña</label>
                    <input type="password" id="password" name="password" required
                           placeholder="Ingrese su contraseña">
                </div>

                <button type="submit" class="btn btn-primary" style="width: 100%; margin-top: 8px;">
                    Iniciar Sesión
                </button>
            </form>

            <div style="text-align: center; margin-top: 14px;">
                <a href="${pageContext.request.contextPath}/activar_cuenta.jsp"
                   style="color: #2563eb; text-decoration: none; font-size: 0.9rem; font-weight: 600;">
                    ¿Eres cliente del banco y aún no tienes usuario? Activa tu Banca en Línea
                </a>
            </div>

            <div class="demo-box">
                <strong>Credenciales de prueba (Roles):</strong><br>
                • <strong>Admin:</strong> admin / admin123<br>
                • <strong>Cajero:</strong> cajero / cajero123<br>
                • <strong>Cliente 1:</strong> juan.perez / cliente123<br>
                • <strong>Cliente 2:</strong> maria.lopez / cliente123
            </div>
        </div>
    </div>
</body>
</html>