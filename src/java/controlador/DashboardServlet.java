package controlador;

import excepciones.BancoException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import modelo.RolUsuario;
import modelo.Usuario;
import servicio.ClienteServicio;
import servicio.CuentaServicio;
import servicio.ReporteServicio;
import servicio.TransaccionServicio;

@WebServlet("/DashboardServlet")
public class DashboardServlet extends HttpServlet {

    private final ReporteServicio reporteServicio = new ReporteServicio();
    private final ClienteServicio clienteServicio = new ClienteServicio();
    private final CuentaServicio cuentaServicio = new CuentaServicio();
    private final TransaccionServicio transaccionServicio = new TransaccionServicio();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Usuario usuario = (Usuario) request.getSession().getAttribute("usuarioLogueado");

        if ("permiso".equals(request.getParameter("error"))) {
            request.setAttribute("error", "No tiene permisos para acceder a ese módulo con su rol actual.");
        }

        try {
            if (usuario.getRol() == RolUsuario.ADMINISTRADOR || usuario.getRol() == RolUsuario.CAJERO) {
                request.setAttribute("totales", reporteServicio.obtenerTotalesGenerales());
                request.setAttribute("totalClientes", clienteServicio.listarClientes().size());
                request.setAttribute("totalCuentasActivas", reporteServicio.obtenerCuentasActivas().size());
                request.setAttribute("totalCuentasBloqueadas", reporteServicio.obtenerCuentasBloqueadas().size());
                request.setAttribute("ultimosMovimientos", transaccionServicio.listarHistorial());
            } else if (usuario.getRol() == RolUsuario.CLIENTE && usuario.getCodigoCliente() != null) {
                request.setAttribute("clientePerfil", clienteServicio.buscarPorCodigo(usuario.getCodigoCliente()));
                request.setAttribute("misCuentas", cuentaServicio.listarCuentasPorCliente(usuario.getCodigoCliente()));
            }
        } catch (BancoException ex) {
            request.setAttribute("error", ex.getMessage());
        }

        request.getRequestDispatcher("/dashboard.jsp").forward(request, response);
    }
}