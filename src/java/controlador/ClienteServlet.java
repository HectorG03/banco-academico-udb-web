package controlador;

import excepciones.BancoException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;
import modelo.Cuenta;
import modelo.Movimiento;
import modelo.Usuario;
import servicio.CuentaServicio;
import servicio.TransaccionServicio;

@WebServlet("/ClienteServlet")
public class ClienteServlet extends HttpServlet {

    private final CuentaServicio cuentaServicio = new CuentaServicio();
    private final TransaccionServicio transaccionServicio = new TransaccionServicio();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Usuario usuario = (Usuario) request.getSession().getAttribute("usuarioLogueado");
        int codigoCliente = usuario.getCodigoCliente();

        try {
            List<Cuenta> misCuentas = cuentaServicio.listarCuentasPorCliente(codigoCliente);
            request.setAttribute("misCuentas", misCuentas);

            String cuentaSeleccionada = request.getParameter("cuenta");
            if ((cuentaSeleccionada == null || cuentaSeleccionada.isEmpty()) && !misCuentas.isEmpty()) {
                cuentaSeleccionada = misCuentas.get(0).getNumeroCuenta();
            }

            if (cuentaSeleccionada != null && !cuentaSeleccionada.isEmpty()) {
                final String cuentaObjetivo = cuentaSeleccionada;
                boolean esMia = misCuentas.stream().anyMatch(c -> c.getNumeroCuenta().equals(cuentaObjetivo));
                if (!esMia) {
                    throw new BancoException("No tiene autorización para consultar esa cuenta.");
                }
                request.setAttribute("cuentaActual", cuentaObjetivo);
                request.setAttribute("movimientosCuenta", transaccionServicio.listarHistorialPorCuenta(cuentaObjetivo));
            }
        } catch (BancoException ex) {
            request.setAttribute("error", ex.getMessage());
        }

        request.getRequestDispatcher("/cliente/portal.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        Usuario usuario = (Usuario) request.getSession().getAttribute("usuarioLogueado");
        int codigoCliente = usuario.getCodigoCliente();

        String origen = request.getParameter("cuentaOrigen");
        String destino = request.getParameter("cuentaDestino");
        String montoTxt = request.getParameter("monto");
        String descripcion = request.getParameter("descripcion");

        try {
            List<Cuenta> misCuentas = cuentaServicio.listarCuentasPorCliente(codigoCliente);
            boolean esMia = misCuentas.stream().anyMatch(c -> c.getNumeroCuenta().equals(origen));
            if (!esMia) {
                throw new BancoException("La cuenta origen seleccionada no pertenece a su usuario.");
            }

            if (montoTxt == null || !montoTxt.trim().matches("^[0-9]+(\\.[0-9]{1,2})?$")) {
                throw new BancoException("Monto inválido. Ingrese un valor con máximo 2 decimales (ej. 50.00).");
            }

            BigDecimal monto = new BigDecimal(montoTxt.trim());
            Movimiento mov = transaccionServicio.realizarTransferencia(origen, destino, monto, descripcion);

            request.setAttribute("exito", "Transferencia realizada con éxito. Comprobante N° "
                    + mov.getIdMovimiento() + " por $" + mov.getMonto());
        } catch (BancoException ex) {
            request.setAttribute("error", ex.getMessage());
        }

        doGet(request, response);
    }
}