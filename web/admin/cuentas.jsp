<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.time.format.DateTimeFormatter"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Locale"%>
<%@page import="modelo.Cliente"%>
<%@page import="modelo.Cuenta"%>
<%@page import="modelo.Usuario"%>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");
    String ctx = request.getContextPath();
    List<Cliente> listaClientes = (List<Cliente>) request.getAttribute("listaClientes");
    Cliente seleccionado = (Cliente) request.getAttribute("clienteSeleccionado");
    List<Cuenta> cuentasCliente = (List<Cuenta>) request.getAttribute("cuentasCliente");
    String numeroGenerado = (String) request.getAttribute("numeroGenerado");
    DateTimeFormatter fmtFecha = DateTimeFormatter.ofPattern("dd MMM yyyy", new Locale("es", "ES"));
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Gestión de Cuentas - Admin</title>
    <link rel="stylesheet" href="<%= ctx %>/css/estilos.css">
</head>
<body>
    <nav class="navbar">
        <div class="brand"><span class="brand-dot"></span>Banco Académico UDB</div>
        <div class="nav-links">
            <a href="<%= ctx %>/DashboardServlet" class="nav-item">Inicio</a>
            <a href="<%= ctx %>/AdminServlet?seccion=clientes" class="nav-item">Clientes</a>
            <a href="<%= ctx %>/AdminServlet?seccion=cuentas" class="nav-item active">Cuentas</a>
            <a href="<%= ctx %>/AdminServlet?seccion=reportes" class="nav-item">Reportes</a>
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
            <h1>Gestión de Cuentas Bancarias</h1>
            <p>Apertura de cuentas y control de estados operativos</p>
        </div>

        <% if (request.getAttribute("error") != null) { %>
            <div class="alert alert-error"><%= request.getAttribute("error") %></div>
        <% } %>
        <% if (request.getAttribute("exito") != null) { %>
            <div class="alert alert-success"><%= request.getAttribute("exito") %></div>
        <% } %>

        <div class="card">
            <h2>1. Seleccionar Cliente Titular</h2>
            <form action="<%= ctx %>/AdminServlet" method="GET" style="display: flex; gap: 12px; align-items: end; flex-wrap: wrap;">
                <input type="hidden" name="seccion" value="cuentas">
                <div class="form-group" style="flex: 1; min-width: 260px; margin-bottom: 0;">
                    <label>Cliente</label>
                    <select name="codigoCliente" required>
                        <option value="">-- Seleccione un cliente --</option>
                        <% if (listaClientes != null) {
                            for (Cliente c : listaClientes) {
                                boolean isSel = (seleccionado != null && seleccionado.getCodigoCliente() == c.getCodigoCliente());
                        %>
                            <option value="<%= c.getCodigoCliente() %>" <%= isSel ? "selected" : "" %>>
                                <%= c.getNombre() %> (DUI: <%= c.getDui() %>) - <%= c.getEstado() %>
                            </option>
                        <%  }
                           } %>
                    </select>
                </div>
                <button type="submit" class="btn btn-primary">Consultar Cuentas</button>
            </form>
        </div>

        <% if (seleccionado != null) { %>
            <div class="card">
                <h2>2. Abrir Nueva Cuenta para <%= seleccionado.getNombre() %></h2>
                <form action="<%= ctx %>/AdminServlet" method="POST">
                    <input type="hidden" name="accion" value="crearCuenta">
                    <input type="hidden" name="codigoCliente" value="<%= seleccionado.getCodigoCliente() %>">

                    <div class="form-grid">
                        <div class="form-group">
                            <label>Número de Cuenta (Automático 12 dígitos)</label>
                            <input type="text" class="mono" name="numeroCuenta" readonly value="<%= numeroGenerado != null ? numeroGenerado : "" %>">
                        </div>
                        <div class="form-group">
                            <label>Tipo de Cuenta</label>
                            <select name="tipoCuenta" required>
                                <option value="AHORRO">Ahorro</option>
                                <option value="CORRIENTE">Corriente</option>
                                <option value="PLAZO_FIJO">Plazo Fijo</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label>Saldo Inicial ($)</label>
                            <input type="text" name="saldoInicial" required placeholder="100.00">
                        </div>
                    </div>

                    <button type="submit" class="btn btn-success" style="margin-top: 8px;">Crear Cuenta Bancaria</button>
                </form>
            </div>

            <div class="card">
                <h2>Cuentas Asociadas al Cliente</h2>
                <div class="table-responsive">
                    <table>
                        <thead>
                            <tr>
                                <th>Número de Cuenta</th>
                                <th>Tipo</th>
                                <th class="text-right">Saldo</th>
                                <th>Estado</th>
                                <th>Fecha Apertura</th>
                                <th>Cambiar Estado</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (cuentasCliente != null && !cuentasCliente.isEmpty()) {
                                for (Cuenta cta : cuentasCliente) {
                                    String badge = "badge-activa";
                                    String estTxt = "Activa";
                                    if (cta.getEstado().name().equals("BLOQUEADA")) { badge = "badge-bloqueada"; estTxt = "Bloqueada"; }
                                    else if (cta.getEstado().name().equals("INACTIVA")) { badge = "badge-inactiva"; estTxt = "Inactiva"; }
                            %>
                                <tr>
                                    <td class="mono"><strong><%= cta.getNumeroCuenta() %></strong></td>
                                    <td><%= cta.getTipoCuenta().name().replace("_", " ") %></td>
                                    <td class="text-right mono"><strong>$<%= cta.getSaldo() %></strong></td>
                                    <td><span class="badge <%= badge %>"><%= estTxt %></span></td>
                                    <td class="text-muted"><%= cta.getFechaApertura().format(fmtFecha) %></td>
                                    <td>
                                        <form action="<%= ctx %>/AdminServlet" method="POST" style="display: flex; gap: 6px;">
                                            <input type="hidden" name="accion" value="cambiarEstadoCuenta">
                                            <input type="hidden" name="codigoCliente" value="<%= seleccionado.getCodigoCliente() %>">
                                            <input type="hidden" name="numeroCuenta" value="<%= cta.getNumeroCuenta() %>">
                                            <select name="nuevoEstado" style="padding: 4px 8px; border-radius: 6px; border: 1px solid #cbd5e1; font-size: 0.84rem;">
                                                <option value="ACTIVA" <%= cta.getEstado().name().equals("ACTIVA") ? "selected" : "" %>>Activa</option>
                                                <option value="INACTIVA" <%= cta.getEstado().name().equals("INACTIVA") ? "selected" : "" %>>Inactiva</option>
                                                <option value="BLOQUEADA" <%= cta.getEstado().name().equals("BLOQUEADA") ? "selected" : "" %>>Bloqueada</option>
                                            </select>
                                            <button type="submit" class="btn btn-secondary btn-sm">Aplicar</button>
                                        </form>
                                    </td>
                                </tr>
                            <%  }
                               } else { %>
                                <tr><td colspan="6">Este cliente aún no tiene cuentas registradas.</td></tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        <% } %>
    </div>
</body>
</html>