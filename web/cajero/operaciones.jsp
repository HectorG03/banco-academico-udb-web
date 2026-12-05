<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.time.format.DateTimeFormatter"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Locale"%>
<%@page import="modelo.Movimiento"%>
<%@page import="modelo.TipoMovimiento"%>
<%@page import="modelo.Usuario"%>
<%@page import="modelo.RolUsuario"%>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");
    String ctx = request.getContextPath();
    List<Movimiento> historial = (List<Movimiento>) request.getAttribute("historial");
    Movimiento puntual = (Movimiento) request.getAttribute("movimientoPuntual");
    String cuentaFiltro = (String) request.getAttribute("cuentaFiltro");
    String rolLegible = (usuario.getRol() == RolUsuario.ADMINISTRADOR) ? "Administrador" : "Cajero";
    DateTimeFormatter fmtFechaHora = DateTimeFormatter.ofPattern("dd MMM yyyy, HH:mm", new Locale("es", "ES"));
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Ventanilla y Transacciones - Cajero</title>
    <link rel="stylesheet" href="<%= ctx %>/css/estilos.css">
    <script>
        function actualizarCampos() {
            var tipo = document.getElementById("tipoOperacion").value;
            var grpOrigen = document.getElementById("grpOrigen");
            var grpDestino = document.getElementById("grpDestino");

            if (tipo === "DEPOSITO") {
                grpOrigen.style.display = "none";
                grpDestino.style.display = "flex";
            } else if (tipo === "RETIRO") {
                grpOrigen.style.display = "flex";
                grpDestino.style.display = "none";
            } else {
                grpOrigen.style.display = "flex";
                grpDestino.style.display = "flex";
            }
        }
    </script>
</head>
<body onload="actualizarCampos()">
    <nav class="navbar">
        <div class="brand"><span class="brand-dot"></span>Banco Académico UDB</div>
        <div class="nav-links">
            <a href="<%= ctx %>/DashboardServlet" class="nav-item">Inicio</a>
            <% if (usuario.getRol() == RolUsuario.ADMINISTRADOR) { %>
                <a href="<%= ctx %>/AdminServlet?seccion=clientes" class="nav-item">Clientes</a>
                <a href="<%= ctx %>/AdminServlet?seccion=cuentas" class="nav-item">Cuentas</a>
                <a href="<%= ctx %>/AdminServlet?seccion=reportes" class="nav-item">Reportes</a>
            <% } %>
            <a href="<%= ctx %>/CajeroServlet" class="nav-item active">Ventanilla</a>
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
            <h1>Operaciones en Ventanilla</h1>
            <p>Depósitos, retiros, transferencias y consulta de comprobantes</p>
        </div>

        <% if (request.getAttribute("error") != null) { %>
            <div class="alert alert-error"><%= request.getAttribute("error") %></div>
        <% } %>
        <% if (request.getAttribute("exito") != null) { %>
            <div class="alert alert-success"><%= request.getAttribute("exito") %></div>
        <% } %>

        <div class="card">
            <h2>Ejecutar Transacción</h2>
            <form action="<%= ctx %>/CajeroServlet" method="POST">
                <div class="form-grid">
                    <div class="form-group">
                        <label>Tipo de Operación</label>
                        <select id="tipoOperacion" name="tipoOperacion" onchange="actualizarCampos()">
                            <option value="DEPOSITO">Depósito</option>
                            <option value="RETIRO">Retiro</option>
                            <option value="TRANSFERENCIA">Transferencia</option>
                        </select>
                    </div>
                    <div class="form-group" id="grpOrigen">
                        <label>Cuenta Origen (12 dígitos)</label>
                        <input type="text" class="mono" name="cuentaOrigen" maxlength="12" placeholder="100000000001">
                    </div>
                    <div class="form-group" id="grpDestino">
                        <label>Cuenta Destino (12 dígitos)</label>
                        <input type="text" class="mono" name="cuentaDestino" maxlength="12" placeholder="100000000002">
                    </div>
                    <div class="form-group">
                        <label>Monto ($ - Máx. 2 decimales)</label>
                        <input type="text" name="monto" required placeholder="100.00">
                    </div>
                    <div class="form-group">
                        <label>Descripción / Concepto</label>
                        <input type="text" name="descripcion" placeholder="Opcional">
                    </div>
                </div>
                <button type="submit" class="btn btn-success" style="margin-top: 8px;">Procesar Operación</button>
            </form>
        </div>

        <div class="card">
            <h2>Consultas Rápidas de Auditoría</h2>
            <div class="form-grid">
                <form action="<%= ctx %>/CajeroServlet" method="GET" style="display: flex; gap: 8px; align-items: end;">
                    <div class="form-group" style="flex: 1; margin-bottom: 0;">
                        <label>Buscar Comprobante por ID</label>
                        <input type="number" name="idBuscar" min="1" required placeholder="Ej. 1">
                    </div>
                    <button type="submit" class="btn btn-primary">Buscar ID</button>
                </form>

                <form action="<%= ctx %>/CajeroServlet" method="GET" style="display: flex; gap: 8px; align-items: end;">
                    <div class="form-group" style="flex: 1; margin-bottom: 0;">
                        <label>Filtrar Historial por Cuenta</label>
                        <input type="text" class="mono" name="cuentaFiltro" maxlength="12"
                               value="<%= cuentaFiltro != null ? cuentaFiltro : "" %>"
                               placeholder="100000000001">
                    </div>
                    <button type="submit" class="btn btn-primary">Filtrar</button>
                    <a href="<%= ctx %>/CajeroServlet" class="btn btn-secondary">Ver Todo</a>
                </form>
            </div>

            <% if (puntual != null) { %>
                <div class="alert alert-info" style="margin-top: 16px; margin-bottom: 0;">
                    <strong>Comprobante #<%= puntual.getIdMovimiento() %></strong> &nbsp;·&nbsp;
                    Tipo: <%= puntual.getTipoMovimiento() %> &nbsp;·&nbsp;
                    Monto: <span class="mono">$<%= puntual.getMonto() %></span> &nbsp;·&nbsp;
                    Origen: <span class="mono"><%= puntual.getNumeroCuentaOrigen() != null ? puntual.getNumeroCuentaOrigen() : "N/A" %></span> &nbsp;·&nbsp;
                    Destino: <span class="mono"><%= puntual.getNumeroCuentaDestino() != null ? puntual.getNumeroCuentaDestino() : "N/A" %></span> &nbsp;·&nbsp;
                    Fecha: <%= puntual.getFechaHora().format(fmtFechaHora) %>
                </div>
            <% } %>
        </div>

        <div class="card">
            <h2>Historial de Movimientos</h2>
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
                        <% if (historial != null && !historial.isEmpty()) {
                            for (Movimiento m : historial) {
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
                            <tr><td colspan="7">No se encontraron movimientos.</td></tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</body>
</html>