<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="java.time.format.DateTimeFormatter"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Locale"%>
<%@page import="modelo.Usuario"%>
<%@page import="modelo.RolUsuario"%>
<%@page import="modelo.Cliente"%>
<%@page import="modelo.Cuenta"%>
<%@page import="modelo.Movimiento"%>
<%@page import="modelo.TipoMovimiento"%>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");
    RolUsuario rol = usuario.getRol();
    String ctx = request.getContextPath();
    String rolLegible = (rol == RolUsuario.ADMINISTRADOR) ? "Administrador" : (rol == RolUsuario.CAJERO ? "Cajero" : "Cliente");
    DateTimeFormatter fmtFechaHora = DateTimeFormatter.ofPattern("dd MMM yyyy, HH:mm", new Locale("es", "ES"));
    DateTimeFormatter fmtFecha = DateTimeFormatter.ofPattern("dd MMM yyyy", new Locale("es", "ES"));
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
        <div class="brand"><span class="brand-dot"></span>Banco Académico UDB</div>
        <div class="nav-links">
            <a href="<%= ctx %>/DashboardServlet" class="nav-item active">Inicio</a>
            <% if (rol == RolUsuario.ADMINISTRADOR) { %>
                <a href="<%= ctx %>/AdminServlet?seccion=clientes" class="nav-item">Clientes</a>
                <a href="<%= ctx %>/AdminServlet?seccion=cuentas" class="nav-item">Cuentas</a>
                <a href="<%= ctx %>/AdminServlet?seccion=reportes" class="nav-item">Reportes</a>
                <a href="<%= ctx %>/CajeroServlet" class="nav-item">Ventanilla</a>
            <% } else if (rol == RolUsuario.CAJERO) { %>
                <a href="<%= ctx %>/CajeroServlet" class="nav-item">Ventanilla</a>
            <% } else if (rol == RolUsuario.CLIENTE) { %>
                <a href="<%= ctx %>/ClienteServlet" class="nav-item">Mis Cuentas y Transferencias</a>
            <% } %>
            <span class="nav-divider"></span>
            <div class="user-profile">
                <span class="user-name"><%= usuario.getNombreMostrar() %></span>
                <span class="user-role"><%= rolLegible %></span>
            </div>
            <a href="<%= ctx %>/LoginServlet?accion=logout" class="btn-logout">Salir</a>
        </div>
    </nav>

    <div class="container">
        <div class="page-header">
            <h1>Bienvenido, <%= usuario.getNombreMostrar() %></h1>
            <p><%= (rol == RolUsuario.CLIENTE) ? "Resumen de tus cuentas y disponibilidad actual" : "Resumen operativo del día" %></p>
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
                    <div class="kpi-title">Clientes registrados</div>
                    <div class="kpi-value"><%= totalClientes != null ? totalClientes : 0 %></div>
                </div>
                <div class="kpi-card">
                    <div class="kpi-title">Cuentas activas</div>
                    <div class="kpi-value"><%= totalActivas != null ? totalActivas : 0 %></div>
                </div>
                <div class="kpi-card">
                    <div class="kpi-title">Cuentas bloqueadas</div>
                    <div class="kpi-value"><%= totalBloqueadas != null ? totalBloqueadas : 0 %></div>
                </div>
                <div class="kpi-card">
                    <div class="kpi-title">Total depositado</div>
                    <div class="kpi-value">$<%= totales != null ? totales[0] : "0.00" %></div>
                </div>
                <div class="kpi-card">
                    <div class="kpi-title">Total retirado</div>
                    <div class="kpi-value">$<%= totales != null ? totales[1] : "0.00" %></div>
                </div>
                <div class="kpi-card">
                    <div class="kpi-title">Total transferido</div>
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
                                    String tipoBadge = "badge-transferencia";
                                    String tipoLabel = "Transferencia";
                                    if (m.getTipoMovimiento() == TipoMovimiento.DEPOSITO) {
                                        tipoBadge = "badge-deposito";
                                        tipoLabel = "Depósito";
                                    } else if (m.getTipoMovimiento() == TipoMovimiento.RETIRO) {
                                        tipoBadge = "badge-retiro";
                                        tipoLabel = "Retiro";
                                    }
                            %>
                                <tr>
                                    <td class="mono">#<%= m.getIdMovimiento() %></td>
                                    <td><span class="badge <%= tipoBadge %>"><%= tipoLabel %></span></td>
                                    <td class="mono"><%= m.getNumeroCuentaOrigen() != null ? m.getNumeroCuentaOrigen() : "-" %></td>
                                    <td class="mono"><%= m.getNumeroCuentaDestino() != null ? m.getNumeroCuentaDestino() : "-" %></td>
                                    <td class="text-right mono"><strong>$<%= m.getMonto() %></strong></td>
                                    <td class="text-muted"><%= m.getFechaHora().format(fmtFechaHora) %></td>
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
                    <p style="font-size: 0.92rem; color: #334155;">
                        <strong>Nombre:</strong> <%= perfil.getNombre() %> &nbsp;·&nbsp;
                        <strong>DUI:</strong> <span class="mono"><%= perfil.getDui() %></span> &nbsp;·&nbsp;
                        <strong>Correo:</strong> <%= perfil.getCorreo() %>
                    </p>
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
                                    String estadoTxt = "Activa";
                                    if (c.getEstado().name().equals("BLOQUEADA")) { badge = "badge-bloqueada"; estadoTxt = "Bloqueada"; }
                                    else if (c.getEstado().name().equals("INACTIVA")) { badge = "badge-inactiva"; estadoTxt = "Inactiva"; }
                            %>
                                <tr>
                                    <td class="mono"><strong><%= c.getNumeroCuenta() %></strong></td>
                                    <td><%= c.getTipoCuenta().name().replace("_", " ") %></td>
                                    <td class="text-right mono"><strong>$<%= c.getSaldo() %></strong></td>
                                    <td><span class="badge <%= badge %>"><%= estadoTxt %></span></td>
                                    <td class="text-muted"><%= c.getFechaApertura().format(fmtFecha) %></td>
                                    <td>
                                        <a href="<%= ctx %>/ClienteServlet?cuenta=<%= c.getNumeroCuenta() %>" class="btn btn-primary btn-sm">
                                            Movimientos / Transferir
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