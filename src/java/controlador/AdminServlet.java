package controlador;

import excepciones.BancoException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import modelo.Cliente;
import modelo.Cuenta;
import modelo.EstadoCliente;
import modelo.EstadoCuenta;
import modelo.TipoCuenta;
import servicio.ClienteServicio;
import servicio.CuentaServicio;
import servicio.ReporteServicio;

@WebServlet("/AdminServlet")
public class AdminServlet extends HttpServlet {

    private final ClienteServicio clienteServicio = new ClienteServicio();
    private final CuentaServicio cuentaServicio = new CuentaServicio();
    private final ReporteServicio reporteServicio = new ReporteServicio();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String seccion = request.getParameter("seccion");
        if (seccion == null || seccion.isEmpty()) {
            seccion = "clientes";
        }

        try {
            switch (seccion) {
                case "clientes":
                    request.setAttribute("listaClientes", clienteServicio.listarClientes());
                    request.getRequestDispatcher("/admin/clientes.jsp").forward(request, response);
                    break;

                case "cuentas":
                    request.setAttribute("listaClientes", clienteServicio.listarClientes());
                    request.setAttribute("numeroGenerado", cuentaServicio.generarNumeroCuenta());
                    String codFiltro = request.getParameter("codigoCliente");
                    if (codFiltro != null && !codFiltro.isEmpty()) {
                        int cod = Integer.parseInt(codFiltro);
                        request.setAttribute("clienteSeleccionado", clienteServicio.buscarPorCodigo(cod));
                        request.setAttribute("cuentasCliente", cuentaServicio.listarCuentasPorCliente(cod));
                    }
                    request.getRequestDispatcher("/admin/cuentas.jsp").forward(request, response);
                    break;

                case "reportes":
                    cargarDatosReportes(request);
                    request.getRequestDispatcher("/admin/reportes.jsp").forward(request, response);
                    break;

                default:
                    response.sendRedirect(request.getContextPath() + "/DashboardServlet");
            }
        } catch (BancoException | NumberFormatException ex) {
            request.setAttribute("error", ex.getMessage());
            request.getRequestDispatcher("/dashboard.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String accion = request.getParameter("accion");

        try {
            if ("registrarCliente".equals(accion)) {
                Cliente c = new Cliente();
                c.setDui(request.getParameter("dui").trim());
                c.setNombre(request.getParameter("nombre").trim());
                c.setTelefono(request.getParameter("telefono").trim());
                c.setCorreo(request.getParameter("correo").trim());
                c.setDireccion(request.getParameter("direccion").trim());
                c.setEstado(EstadoCliente.ACTIVO);

                String err = clienteServicio.registrar(c);
                if (err != null) {
                    request.setAttribute("error", err);
                } else {
                    request.setAttribute("exito", "Cliente registrado correctamente.");
                }
                request.setAttribute("listaClientes", clienteServicio.listarClientes());
                request.getRequestDispatcher("/admin/clientes.jsp").forward(request, response);

            } else if ("actualizarCliente".equals(accion)) {
                Cliente c = new Cliente();
                c.setCodigoCliente(Integer.parseInt(request.getParameter("codigoCliente")));
                c.setDui(request.getParameter("dui").trim());
                c.setNombre(request.getParameter("nombre").trim());
                c.setTelefono(request.getParameter("telefono").trim());
                c.setCorreo(request.getParameter("correo").trim());
                c.setDireccion(request.getParameter("direccion").trim());
                c.setEstado(EstadoCliente.valueOf(request.getParameter("estado")));

                String err = clienteServicio.modificar(c);
                if (err != null) {
                    request.setAttribute("error", err);
                } else {
                    request.setAttribute("exito", "Cliente actualizado exitosamente.");
                }
                request.setAttribute("listaClientes", clienteServicio.listarClientes());
                request.getRequestDispatcher("/admin/clientes.jsp").forward(request, response);

            } else if ("crearCuenta".equals(accion)) {
                int codigoCliente = Integer.parseInt(request.getParameter("codigoCliente"));
                String numeroCuenta = request.getParameter("numeroCuenta").trim();
                TipoCuenta tipo = TipoCuenta.valueOf(request.getParameter("tipoCuenta"));
                String saldoTxt = request.getParameter("saldoInicial").trim();

                if (!saldoTxt.matches("^[0-9]+(\\.[0-9]{1,2})?$")) {
                    request.setAttribute("error", "Saldo inicial inválido. Use máximo 2 decimales (ej. 100.50).");
                } else {
                    BigDecimal saldo = new BigDecimal(saldoTxt).setScale(2, RoundingMode.HALF_UP);
                    Cuenta nueva = new Cuenta(codigoCliente, numeroCuenta, tipo, saldo, EstadoCuenta.ACTIVA, LocalDate.now());
                    String err = cuentaServicio.registrar(nueva);
                    if (err != null) {
                        request.setAttribute("error", err);
                    } else {
                        request.setAttribute("exito", "Cuenta " + numeroCuenta + " creada con éxito.");
                    }
                }
                request.setAttribute("listaClientes", clienteServicio.listarClientes());
                request.setAttribute("numeroGenerado", cuentaServicio.generarNumeroCuenta());
                request.setAttribute("clienteSeleccionado", clienteServicio.buscarPorCodigo(codigoCliente));
                request.setAttribute("cuentasCliente", cuentaServicio.listarCuentasPorCliente(codigoCliente));
                request.getRequestDispatcher("/admin/cuentas.jsp").forward(request, response);

            } else if ("cambiarEstadoCuenta".equals(accion)) {
                int codigoCliente = Integer.parseInt(request.getParameter("codigoCliente"));
                String numeroCuenta = request.getParameter("numeroCuenta");
                EstadoCuenta nuevoEstado = EstadoCuenta.valueOf(request.getParameter("nuevoEstado"));

                cuentaServicio.cambiarEstadoCuenta(numeroCuenta, nuevoEstado);
                request.setAttribute("exito", "Estado de cuenta " + numeroCuenta + " actualizado a " + nuevoEstado + ".");

                request.setAttribute("listaClientes", clienteServicio.listarClientes());
                request.setAttribute("numeroGenerado", cuentaServicio.generarNumeroCuenta());
                request.setAttribute("clienteSeleccionado", clienteServicio.buscarPorCodigo(codigoCliente));
                request.setAttribute("cuentasCliente", cuentaServicio.listarCuentasPorCliente(codigoCliente));
                request.getRequestDispatcher("/admin/cuentas.jsp").forward(request, response);
            }
        } catch (BancoException | IllegalArgumentException ex) {
            request.setAttribute("error", ex.getMessage());
            doGet(request, response);
        }
    }

    private void cargarDatosReportes(HttpServletRequest request) throws BancoException {
        String tipoReporte = request.getParameter("tipoReporte");
        if (tipoReporte == null || tipoReporte.isEmpty()) {
            tipoReporte = "activas";
        }
        request.setAttribute("tipoReporte", tipoReporte);
        request.setAttribute("totales", reporteServicio.obtenerTotalesGenerales());

        switch (tipoReporte) {
            case "activas":
                request.setAttribute("datosCuentas", reporteServicio.obtenerCuentasActivas());
                break;
            case "bloqueadas":
                request.setAttribute("datosCuentas", reporteServicio.obtenerCuentasBloqueadas());
                break;
            case "clientes":
                request.setAttribute("datosClientes", reporteServicio.obtenerClientesRegistrados());
                break;
            case "historial":
                request.setAttribute("datosMovimientos", reporteServicio.obtenerHistorialTransacciones());
                break;
            case "porCuenta":
                String cuenta = request.getParameter("numeroCuenta");
                if (cuenta != null && !cuenta.trim().isEmpty()) {
                    request.setAttribute("cuentaBuscada", cuenta.trim());
                    request.setAttribute("datosMovimientos", reporteServicio.obtenerTransaccionesPorCuenta(cuenta.trim()));
                }
                break;
        }
    }
}