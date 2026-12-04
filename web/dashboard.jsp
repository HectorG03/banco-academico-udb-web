<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="java.util.List"%>
<%@page import="modelo.Usuario"%>
<%@page import="modelo.RolUsuario"%>
<%@page import="modelo.Cliente"%>
<%@page import="modelo.Cuenta"%>
<%@page import="modelo.Movimiento"%>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");
    RolUsuario rol = usuario.getRol();
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Panel Principal - Banco Académico UDB</title>
    <link rel="stylesheet" href="<%= ctx %>/css/estilos.css">
</head>
<body>
    <nav class="navbar">
        <div class="brand">Banco Académico UDB</div>
        <div class="nav-links">
            <a href="<%= ctx %>/DashboardServlet" class="active">Inicio</a>
            <% if (rol == RolUsuario.ADMINISTRADOR) { %>
                <a href="<%= ctx %>/AdminServlet?seccion=clientes">Clientes</a>
                <a href="<%= ctx %>/AdminServlet?seccion=cuentas">Cuentas</a>
                <a href="<%= ctx %>/AdminServlet?seccion=reportes">Reportes</a>
                <a href="<%= ctx %>/CajeroServlet">Ventanilla</a>
            <% } else if (rol == RolUsuario.CAJERO) { %>
                <a href="<%= ctx %>/CajeroServlet">Ventanilla (Operaciones)</a>
            <% } else if (rol == RolUsuario.CLIENTE) { %>
                <a href="<%= ctx %>/ClienteServlet">Mis Cuentas y Transferencias</a>
            <% } %>
            <span class="user-badge"><%= usuario.getNombreMostrar() %> (<%= rol %>)</span>
            <a href="<%= ctx %>/LoginServlet?accion=logout" class="btn-logout">Salir</a>
        </div>
    </nav>

    <div class="container">
        <div class="page-header">
            <h1>Bienvenido, <%= usuario.getNombreMostrar() %></h1>
            <p>Rol activo: <strong><%= rol %></strong></p>
        </div>

        <% if (request.getAttribute("error") != null) { %>
            <div class="alert alert-error"><%= request.getAttribute("error") %></div>
        <% } %>

        <% if (rol == RolUsuario.ADMINISTRADOR || rol == RolUsuario.CAJERO) {
            BigDecimal[] totales = (BigDecimal[]) request.getAttribute("totales");
            Integer totalClientes = (Integer) request.getAttribute("totalClientes");
            Integer totalActivas = (Integer) request.getAttribute("totalCuentasActivas");
            Integer totalBloqueadas = (Integer) request.getAttribute("totalCuentasBloqueadas");
            List<Movimiento> ultimos = (List<Movimiento>) request.getAttribute("ultimosMovimientos");
        %>
            <div class="kpi-grid">
                <div class="kpi-card">
                    <div class="kpi-title">Clientes Registrados</div>
                    <div class="kpi-value"><%= totalClientes != null ? totalClientes : 0 %></div>
                </div>
                <div class="kpi-card green">
                    <div class="kpi-title">Cuentas Activas</div>
                    <div class="kpi-value"><%= totalActivas != null ? totalActivas : 0 %></div>
                </div>
                <div class="kpi-card red">
                    <div class="kpi-title">Cuentas Bloqueadas</div>
                    <div class="kpi-value"><%= totalBloqueadas != null ? totalBloqueadas : 0 %></div>
                </div>
                <div class="kpi-card green">
                    <div class="kpi-title">Total Depositado</div>
                    <div class="kpi-value">$<%= totales != null ? totales[0] : "0.00" %></div>
                </div>
                <div class="kpi-card amber">
                    <div class="kpi-title">Total Retirado</div>
                    <div class="kpi-value">$<%= totales != null ? totales[1] : "0.00" %></div>
                </div>
                <div class="kpi-card">
                    <div class="kpi-title">Total Transferido</div>
                    <div class="kpi-value">$<%= totales != null ? totales[2] : "0.00" %></div>
                </div>
            </div>

            <div class="card">
                <h2>Últimos Movimientos del Sistema</h2>
                <div class="table-responsive">
                    <table>
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Tipo</th>
                                <th>Cuenta Origen</th>
                                <th>Cuenta Destino</th>
                                <th class="text-right">Monto</th>
                                <th>Fecha y Hora</th>
                                <th>Descripción</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (ultimos != null && !ultimos.isEmpty()) {
                                int limite = Math.min(ultimos.size(), 8);
                                for (int i = 0; i < limite; i++) {
                                    Movimiento m = ultimos.get(i);
                            %>
                                <tr>
                                    <td><%= m.getIdMovimiento() %></td>
                                    <td><strong><%= m.getTipoMovimiento() %></strong></td>
                                    <td><%= m.getNumeroCuentaOrigen() != null ? m.getNumeroCuentaOrigen() : "-" %></td>
                                    <td><%= m.getNumeroCuentaDestino() != null ? m.getNumeroCuentaDestino() : "-" %></td>
                                    <td class="text-right">$<%= m.getMonto() %></td>
                                    <td><%= m.getFechaHora().toString().replace("T", " ") %></td>
                                    <td><%= m.getDescripcion() != null ? m.getDescripcion() : "" %></td>
                                </tr>
                            <%  }
                               } else { %>
                                <tr><td colspan="7">No hay movimientos registrados.</td></tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>

        <% } else if (rol == RolUsuario.CLIENTE) {
            Cliente perfil = (Cliente) request.getAttribute("clientePerfil");
            List<Cuenta> misCuentas = (List<Cuenta>) request.getAttribute("misCuentas");
        %>
            <% if (perfil != null) { %>
                <div class="card">
                    <h2>Información del Titular</h2>
                    <p><strong>Nombre:</strong> <%= perfil.getNombre() %> | <strong>DUI:</strong> <%= perfil.getDui() %> |
                       <strong>Correo:</strong> <%= perfil.getCorreo() %> | <strong>Estado:</strong> <%= perfil.getEstado() %></p>
                </div>
            <% } %>

            <div class="card">
                <h2>Resumen de Mis Cuentas</h2>
                <div class="table-responsive">
                    <table>
                        <thead>
                            <tr>
                                <th>Número de Cuenta</th>
                                <th>Tipo</th>
                                <th class="text-right">Saldo Disponible</th>
                                <th>Estado</th>
                                <th>Fecha Apertura</th>
                                <th>Acción</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (misCuentas != null && !misCuentas.isEmpty()) {
                                for (Cuenta c : misCuentas) {
                                    String badge = "badge-activa";
                                    if (c.getEstado().name().equals("BLOQUEADA")) badge = "badge-bloqueada";
                                    else if (c.getEstado().name().equals("INACTIVA")) badge = "badge-inactiva";
                            %>
                                <tr>
                                    <td><strong><%= c.getNumeroCuenta() %></strong></td>
                                    <td><%= c.getTipoCuenta() %></td>
                                    <td class="text-right"><strong>$<%= c.getSaldo() %></strong></td>
                                    <td><span class="badge <%= badge %>"><%= c.getEstado() %></span></td>
                                    <td><%= c.getFechaApertura() %></td>
                                    <td>
                                        <a href="<%= ctx %>/ClienteServlet?cuenta=<%= c.getNumeroCuenta() %>" class="btn btn-primary btn-sm">
                                            Ver Movimientos / Transferir
                                        </a>
                                    </td>
                                </tr>
                            <%  }
                               } else { %>
                                <tr><td colspan="6">No posee cuentas registradas.</td></tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        <% } %>
    </div>
</body>
</html>