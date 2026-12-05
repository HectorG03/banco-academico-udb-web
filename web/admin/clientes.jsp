<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="modelo.Cliente"%>
<%@page import="modelo.Usuario"%>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");
    String ctx = request.getContextPath();
    List<Cliente> listaClientes = (List<Cliente>) request.getAttribute("listaClientes");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Gestión de Clientes - Admin</title>
    <link rel="stylesheet" href="<%= ctx %>/css/estilos.css">
    <script>
        function cargarEdicion(codigo, dui, nombre, telefono, correo, direccion, estado) {
            document.getElementById("accionForm").value = "actualizarCliente";
            document.getElementById("tituloForm").innerText = "Actualizar Cliente (#" + codigo + ")";
            document.getElementById("codigoCliente").value = codigo;
            document.getElementById("dui").value = dui;
            document.getElementById("nombre").value = nombre;
            document.getElementById("telefono").value = telefono;
            document.getElementById("correo").value = correo;
            document.getElementById("direccion").value = direccion;
            document.getElementById("estado").value = estado;
            document.getElementById("grupoEstado").style.display = "flex";
            document.getElementById("btnSubmit").innerText = "Actualizar Cliente";
            window.scrollTo({ top: 0, behavior: 'smooth' });
        }

        function limpiarForm() {
            document.getElementById("accionForm").value = "registrarCliente";
            document.getElementById("tituloForm").innerText = "Registrar Nuevo Cliente";
            document.getElementById("codigoCliente").value = "";
            document.getElementById("formCliente").reset();
            document.getElementById("grupoEstado").style.display = "none";
            document.getElementById("btnSubmit").innerText = "Registrar Cliente";
        }
    </script>
</head>
<body>
    <nav class="navbar">
        <div class="brand"><span class="brand-dot"></span>Banco Académico UDB</div>
        <div class="nav-links">
            <a href="<%= ctx %>/DashboardServlet" class="nav-item">Inicio</a>
            <a href="<%= ctx %>/AdminServlet?seccion=clientes" class="nav-item active">Clientes</a>
            <a href="<%= ctx %>/AdminServlet?seccion=cuentas" class="nav-item">Cuentas</a>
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
            <h1>Gestión de Clientes</h1>
            <p>Registro, actualización y control de estado de clientes del banco</p>
        </div>

        <% if (request.getAttribute("error") != null) { %>
            <div class="alert alert-error"><%= request.getAttribute("error") %></div>
        <% } %>
        <% if (request.getAttribute("exito") != null) { %>
            <div class="alert alert-success"><%= request.getAttribute("exito") %></div>
        <% } %>

        <div class="card">
            <h2 id="tituloForm">Registrar Nuevo Cliente</h2>
            <form id="formCliente" action="<%= ctx %>/AdminServlet" method="POST">
                <input type="hidden" id="accionForm" name="accion" value="registrarCliente">
                <input type="hidden" id="codigoCliente" name="codigoCliente" value="">

                <div class="form-grid">
                    <div class="form-group">
                        <label>DUI (########-#)</label>
                        <input type="text" id="dui" name="dui" required placeholder="12345678-9">
                    </div>
                    <div class="form-group">
                        <label>Nombre Completo</label>
                        <input type="text" id="nombre" name="nombre" required placeholder="Nombre y apellido">
                    </div>
                    <div class="form-group">
                        <label>Teléfono (####-####)</label>
                        <input type="text" id="telefono" name="telefono" required placeholder="7890-1234">
                    </div>
                    <div class="form-group">
                        <label>Correo Electrónico</label>
                        <input type="email" id="correo" name="correo" required placeholder="cliente@correo.com">
                    </div>
                    <div class="form-group">
                        <label>Dirección</label>
                        <input type="text" id="direccion" name="direccion" required placeholder="Ciudad / Departamento">
                    </div>
                    <div class="form-group" id="grupoEstado" style="display: none;">
                        <label>Estado del Cliente</label>
                        <select id="estado" name="estado">
                            <option value="ACTIVO">Activo</option>
                            <option value="INACTIVO">Inactivo</option>
                            <option value="BLOQUEADO">Bloqueado</option>
                        </select>
                    </div>
                </div>

                <div style="margin-top: 12px; display: flex; gap: 10px;">
                    <button type="submit" id="btnSubmit" class="btn btn-primary">Registrar Cliente</button>
                    <button type="button" onclick="limpiarForm()" class="btn btn-secondary">Limpiar / Nuevo</button>
                </div>
            </form>
        </div>

        <div class="card">
            <h2>Clientes Registrados</h2>
            <div class="table-responsive">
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
                            <th>Acciones</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (listaClientes != null && !listaClientes.isEmpty()) {
                            for (Cliente c : listaClientes) {
                                String badge = "badge-activa";
                                String estTxt = "Activo";
                                if (c.getEstado().name().equals("BLOQUEADO")) { badge = "badge-bloqueada"; estTxt = "Bloqueado"; }
                                else if (c.getEstado().name().equals("INACTIVO")) { badge = "badge-inactiva"; estTxt = "Inactivo"; }
                        %>
                            <tr>
                                <td class="mono">#<%= c.getCodigoCliente() %></td>
                                <td class="mono"><%= c.getDui() %></td>
                                <td><strong><%= c.getNombre() %></strong></td>
                                <td class="mono"><%= c.getTelefono() %></td>
                                <td><%= c.getCorreo() %></td>
                                <td><%= c.getDireccion() %></td>
                                <td><span class="badge <%= badge %>"><%= estTxt %></span></td>
                                <td style="display: flex; gap: 6px;">
                                    <button type="button" class="btn btn-secondary btn-sm"
                                            onclick="cargarEdicion('<%= c.getCodigoCliente() %>', '<%= c.getDui() %>', '<%= c.getNombre().replace("'", "\\'") %>', '<%= c.getTelefono() %>', '<%= c.getCorreo() %>', '<%= c.getDireccion().replace("'", "\\'") %>', '<%= c.getEstado() %>')">
                                        Editar
                                    </button>
                                    <a href="<%= ctx %>/AdminServlet?seccion=cuentas&codigoCliente=<%= c.getCodigoCliente() %>" class="btn btn-primary btn-sm">
                                        Cuentas
                                    </a>
                                </td>
                            </tr>
                        <%  }
                           } else { %>
                            <tr><td colspan="8">No hay clientes registrados.</td></tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</body>
</html>