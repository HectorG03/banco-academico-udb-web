package controlador;

import excepciones.BancoException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;
import modelo.Movimiento;
import servicio.TransaccionServicio;

@WebServlet("/CajeroServlet")
public class CajeroServlet extends HttpServlet {

    private final TransaccionServicio transaccionServicio = new TransaccionServicio();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String cuentaFiltro = request.getParameter("cuentaFiltro");
            String idBuscar = request.getParameter("idBuscar");

            if (idBuscar != null && !idBuscar.trim().isEmpty()) {
                int id = Integer.parseInt(idBuscar.trim());
                request.setAttribute("movimientoPuntual", transaccionServicio.consultarMovimiento(id));
            }

            if (cuentaFiltro != null && !cuentaFiltro.trim().isEmpty()) {
                request.setAttribute("cuentaFiltro", cuentaFiltro.trim());
                request.setAttribute("historial", transaccionServicio.listarHistorialPorCuenta(cuentaFiltro.trim()));
            } else {
                request.setAttribute("historial", transaccionServicio.listarHistorial());
            }
        } catch (BancoException ex) {
            request.setAttribute("error", ex.getMessage());
            try {
                request.setAttribute("historial", transaccionServicio.listarHistorial());
            } catch (BancoException ignored) {}
        } catch (NumberFormatException ex) {
            request.setAttribute("error", "El ID del movimiento debe ser un número entero válido.");
        }

        request.getRequestDispatcher("/cajero/operaciones.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String tipo = request.getParameter("tipoOperacion");
        String origen = request.getParameter("cuentaOrigen");
        String destino = request.getParameter("cuentaDestino");
        String montoTxt = request.getParameter("monto");
        String descripcion = request.getParameter("descripcion");

        try {
            if (montoTxt == null || !montoTxt.trim().matches("^[0-9]+(\\.[0-9]{1,2})?$")) {
                throw new BancoException("Monto inválido. Ingrese un valor positivo con máximo 2 decimales (ej. 25.12).");
            }

            BigDecimal monto = new BigDecimal(montoTxt.trim());
            Movimiento mov = null;

            if ("DEPOSITO".equals(tipo)) {
                mov = transaccionServicio.realizarDeposito(destino, monto, descripcion);
            } else if ("RETIRO".equals(tipo)) {
                mov = transaccionServicio.realizarRetiro(origen, monto, descripcion);
            } else if ("TRANSFERENCIA".equals(tipo)) {
                mov = transaccionServicio.realizarTransferencia(origen, destino, monto, descripcion);
            } else {
                throw new BancoException("Seleccione un tipo de operación válido.");
            }

            if (mov != null) {
                request.setAttribute("exito", tipo + " realizada con éxito. Comprobante N° "
                        + mov.getIdMovimiento() + " por $" + mov.getMonto());
            }
        } catch (BancoException ex) {
            request.setAttribute("error", ex.getMessage());
        }

        try {
            request.setAttribute("historial", transaccionServicio.listarHistorial());
        } catch (BancoException ignored) {}

        request.getRequestDispatcher("/cajero/operaciones.jsp").forward(request, response);
    }
}