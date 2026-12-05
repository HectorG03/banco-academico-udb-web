<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.time.format.DateTimeFormatter"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Locale"%>
<%@page import="modelo.Cuenta"%>
<%@page import="modelo.Movimiento"%>
<%@page import="modelo.TipoMovimiento"%>
<%@page import="modelo.Usuario"%>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");
    String ctx = request.getContextPath();
    List<Cuenta> misCuentas = (List<Cuenta>) request.getAttribute("misCuentas");
    String cuentaActual = (String) request.getAttribute("cuentaActual");
    List<Movimiento> movimientos = (List<Movimiento>) request.getAttribute("movimientosCuenta");
    DateTimeFormatter fmtFechaHora = DateTimeFormatter.ofPattern("dd MMM yyyy, HH:mm", new Locale("es", "ES"));
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Banca en Línea - Portal Cliente</title>
    <link rel="stylesheet" href="<%= ctx %>/css/estilos.css">
</head>
<body>
    <nav class="navbar">
        <div class="brand"><span class="brand-dot"></span>Banco Académico UDB</div>
        <div class="nav-links">
            <a href="<%= ctx %>/DashboardServlet" class="nav-item">Inicio</a>
            <a href="<%= ctx %>/ClienteServlet" class="nav-item active">Mis Cuentas y Transferencias</a>
            <span class="nav-divider"></span>
            <div class="user-profile">
                <span class="user-name"><%= usuario.getNombreMostrar() %></span>
                <span class="user-role">Cliente</span>
            </div>
            <a href="<%= ctx %>/LoginServlet?accion=logout" class="btn-logout">Salir</a>
        </div>
    </nav>

    <div class="container">
        <div class="page-header">
            <h1>Banca en Línea Personal</h1>
            <p>Consulta de saldos, estado de cuenta y transferencias electrónicas</p>
        </div>

        <% if (request.getAttribute("error") != null) { %>
            <div class="alert alert-error"><%= request.getAttribute("error") %></div>
        <% } %>
        <% if (request.getAttribute("exito") != null) { %>
            <div class="alert alert-success"><%= request.getAttribute("exito") %></div>
        <% } %>

        <div class="card">
            <h2>Realizar Transferencia Bancaria</h2>
            <form action="<%= ctx %>/ClienteServlet" method="POST">
                <div class="form-grid">
                    <div class="form-group">
                        <label>Desde Mi Cuenta (Origen)</label>
                        <select name="cuentaOrigen" required>
                            <% if (misCuentas != null) {
                                for (Cuenta c : misCuentas) { %>
                                <option value="<%= c.getNumeroCuenta() %>"
                                    <%= c.getNumeroCuenta().equals(cuentaActual) ? "selected" : "" %>>
                                    <%= c.getNumeroCuenta() %> (<%= c.getTipoCuenta().name().replace("_", " ") %>) — Saldo: $<%= c.getSaldo() %>
                                </option>
                            <%  }
                               } %>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>Cuenta Destino (12 dígitos)</label>
                        <input type="text" class="mono" name="cuentaDestino" required maxlength="12" placeholder="100000000002">
                    </div>
                    <div class="form-group">
                        <label>Monto a Transferir ($)</label>
                        <input type="text" name="monto" required placeholder="50.00">
                    </div>
                    <div class="form-group">
                        <label>Concepto / Descripción</label>
                        <input type="text" name="descripcion" placeholder="Ej. Pago personal">
                    </div>
                </div>
                <button type="submit" class="btn btn-primary" style="margin-top: 8px;">Transferir Fondos</button>
            </form>
        </div>

        <div class="card">
            <h2>Historial de Movimientos de la Cuenta</h2>
            <form action="<%= ctx %>/ClienteServlet" method="GET" style="display: flex; gap: 10px; align-items: end; margin-bottom: 16px;">
                <div class="form-group" style="min-width: 280px; margin-bottom: 0;">
                    <label>Seleccionar Cuenta a Consultar</label>
                    <select name="cuenta" onchange="this.form.submit()">
                        <% if (misCuentas != null) {
                            for (Cuenta c : misCuentas) { %>
                            <option value="<%= c.getNumeroCuenta() %>"
                                <%= c.getNumeroCuenta().equals(cuentaActual) ? "selected" : "" %>>
                                <%= c.getNumeroCuenta() %> — <%= c.getTipoCuenta().name().replace("_", " ") %> ($<%= c.getSaldo() %>)
                            </option>
                        <%  }
                           } %>
                    </select>
                </div>
                <button type="submit" class="btn btn-secondary">Consultar</button>
            </form>

            <div class="table-responsive">
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Operación</th>
                            <th>Cuenta Origen</th>
                            <th>Cuenta Destino</th>
                            <th class="text-right">Monto</th>
                            <th>Fecha y Hora</th>
                            <th>Descripción</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (movimientos != null && !movimientos.isEmpty()) {
                            for (Movimiento m : movimientos) {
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
                            <tr><td colspan="7">Esta cuenta aún no tiene movimientos registrados.</td></tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</body>
</html>