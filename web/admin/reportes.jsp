<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="java.time.format.DateTimeFormatter"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Locale"%>
<%@page import="modelo.Cliente"%>
<%@page import="modelo.Cuenta"%>
<%@page import="modelo.Movimiento"%>
<%@page import="modelo.TipoMovimiento"%>
<%@page import="modelo.Usuario"%>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");
    String ctx = request.getContextPath();
    String tipoReporte = (String) request.getAttribute("tipoReporte");
    if (tipoReporte == null) tipoReporte = "activas";
    BigDecimal[] totales = (BigDecimal[]) request.getAttribute("totales");
    List<Cuenta> datosCuentas = (List<Cuenta>) request.getAttribute("datosCuentas");
    List<Cliente> datosClientes = (List<Cliente>) request.getAttribute("datosClientes");
    List<Movimiento> datosMovimientos = (List<Movimiento>) request.getAttribute("datosMovimientos");
    String cuentaBuscada = (String) request.getAttribute("cuentaBuscada");
    DateTimeFormatter fmtFechaHora = DateTimeFormatter.ofPattern("dd MMM yyyy, HH:mm", new Locale("es", "ES"));
    DateTimeFormatter fmtFecha = DateTimeFormatter.ofPattern("dd MMM yyyy", new Locale("es", "ES"));
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Reportes Bancarios - Admin</title>
    <link rel="stylesheet" href="<%= ctx %>/css/estilos.css">
</head>
<body>
    <nav class="navbar">
        <div class="brand"><span class="brand-dot"></span>Banco Académico UDB</div>
        <div class="nav-links">
            <a href="<%= ctx %>/DashboardServlet" class="nav-item">Inicio</a>
            <a href="<%= ctx %>/AdminServlet?seccion=clientes" class="nav-item">Clientes</a>
            <a href="<%= ctx %>/AdminServlet?seccion=cuentas" class="nav-item">Cuentas</a>
            <a href="<%= ctx %>/AdminServlet?seccion=reportes" class="nav-item active">Reportes</a>
            <a href="<%= ctx %>/CajeroServlet" class="nav-item">Ventanilla</a>
            <span class="nav-divider"></span>
            <div class="user-profile">
                <span class="user-name"><%= usuario.getNombreMostrar() %></span>
                <span class="user-role">Administrador</span>
            </div>
            <a href="<%= ctx %>/LoginServlet?accion=logout" class="btn-logout">Salir</a>
        </div>
    </nav>

    <div class="container">
        <div class="page-header">
            <h1>Reportes Operativos y Financieros</h1>
            <p>Consolidado de totales generales y reportes detallados del sistema</p>
        </div>

        <% if (request.getAttribute("error") != null) { %>
            <div class="alert alert-error"><%= request.getAttribute("error") %></div>
        <% } %>

        <div class="kpi-grid">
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
            <h2>Seleccionar Reporte Detallado</h2>
            <form action="<%= ctx %>/AdminServlet" method="GET" style="display: flex; gap: 12px; align-items: end; flex-wrap: wrap;">
                <input type="hidden" name="seccion" value="reportes">
                <div class="form-group" style="min-width: 260px; margin-bottom: 0;">
                    <label>Tipo de Reporte</label>
                    <select name="tipoReporte" onchange="this.form.submit()">
                        <option value="activas" <%= "activas".equals(tipoReporte) ? "selected" : "" %>>1. Cuentas Activas</option>
                        <option value="bloqueadas" <%= "bloqueadas".equals(tipoReporte) ? "selected" : "" %>>2. Cuentas Bloqueadas</option>
                        <option value="clientes" <%= "clientes".equals(tipoReporte) ? "selected" : "" %>>3. Clientes Registrados</option>
                        <option value="historial" <%= "historial".equals(tipoReporte) ? "selected" : "" %>>4. Historial General de Transacciones</option>
                        <option value="porCuenta" <%= "porCuenta".equals(tipoReporte) ? "selected" : "" %>>5. Transacciones por Cuenta</option>
                    </select>
                </div>

                <% if ("porCuenta".equals(tipoReporte)) { %>
                    <div class="form-group" style="min-width: 220px; margin-bottom: 0;">
                        <label>Número de Cuenta (12 dígitos)</label>
                        <input type="text" class="mono" name="numeroCuenta" required maxlength="12"
                               value="<%= cuentaBuscada != null ? cuentaBuscada : "" %>"
                               placeholder="100000000001">
                    </div>
                <% } %>

                <button type="submit" class="btn btn-primary">Generar Reporte</button>
            </form>
        </div>

        <div class="card">
            <h2>Resultado del Reporte</h2>
            <div class="table-responsive">
                <% if ("activas".equals(tipoReporte) || "bloqueadas".equals(tipoReporte)) { %>
                    <table>
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Número de Cuenta</th>
                                <th>Tipo</th>
                                <th class="text-right">Saldo</th>
                                <th>Estado</th>
                                <th>Fecha Apertura</th>
                                <th>Código Cliente</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (datosCuentas != null && !datosCuentas.isEmpty()) {
                                for (Cuenta c : datosCuentas) {
                                    String badge = c.getEstado().name().equals("ACTIVA") ? "badge-activa" : "badge-bloqueada";
                                    String estTxt = c.getEstado().name().equals("ACTIVA") ? "Activa" : "Bloqueada";
                            %>
                                <tr>
                                    <td class="mono">#<%= c.getIdCuenta() %></td>
                                    <td class="mono"><strong><%= c.getNumeroCuenta() %></strong></td>
                                    <td><%= c.getTipoCuenta().name().replace("_", " ") %></td>
                                    <td class="text-right mono"><strong>$<%= c.getSaldo() %></strong></td>
                                    <td><span class="badge <%= badge %>"><%= estTxt %></span></td>
                                    <td class="text-muted"><%= c.getFechaApertura().format(fmtFecha) %></td>
                                    <td class="mono">#<%= c.getCodigoCliente() %></td>
                                </tr>
                            <%  }
                               } else { %>
                                <tr><td colspan="7">No se encontraron cuentas para este reporte.</td></tr>
                            <% } %>
                        </tbody>
                    </table>

                <% } else if ("clientes".equals(tipoReporte)) { %>
                    <table>
                        <thead>
                            <tr>
                                <th>Código</th>
                                <th>DUI</th>
                                <th>Nombre</th>
                                <th>Teléfono</th>
                                <th>Correo</th>
                                <th>Dirección</th>
                                <th>Estado</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (datosClientes != null && !datosClientes.isEmpty()) {
                                for (Cliente cl : datosClientes) {
                                    String badge = "badge-activa";
                                    String estTxt = "Activo";
                                    if (cl.getEstado().name().equals("BLOQUEADO")) { badge = "badge-bloqueada"; estTxt = "Bloqueado"; }
                                    else if (cl.getEstado().name().equals("INACTIVO")) { badge = "badge-inactiva"; estTxt = "Inactivo"; }
                            %>
                                <tr>
                                    <td class="mono">#<%= cl.getCodigoCliente() %></td>
                                    <td class="mono"><%= cl.getDui() %></td>
                                    <td><strong><%= cl.getNombre() %></strong></td>
                                    <td class="mono"><%= cl.getTelefono() %></td>
                                    <td><%= cl.getCorreo() %></td>
                                    <td><%= cl.getDireccion() %></td>
                                    <td><span class="badge <%= badge %>"><%= estTxt %></span></td>
                                </tr>
                            <%  }
                               } else { %>
                                <tr><td colspan="7">No hay clientes registrados.</td></tr>
                            <% } %>
                        </tbody>
                    </table>

                <% } else { %>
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
                            <% if (datosMovimientos != null && !datosMovimientos.isEmpty()) {
                                for (Movimiento m : datosMovimientos) {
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
                                <tr><td colspan="7">No hay transacciones para mostrar.</td></tr>
                            <% } %>
                        </tbody>
                    </table>
                <% } %>
            </div>
        </div>
    </div>
</body>
</html>