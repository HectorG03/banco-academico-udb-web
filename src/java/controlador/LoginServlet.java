package controlador;

import excepciones.BancoException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import modelo.Usuario;
import servicio.UsuarioServicio;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {

    private final UsuarioServicio usuarioServicio = new UsuarioServicio();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String accion = request.getParameter("accion");
        if ("logout".equalsIgnoreCase(accion)) {
            HttpSession session = request.getSession(false);
            if (session != null) {
                session.invalidate();
            }
            response.sendRedirect(request.getContextPath() + "/login.jsp?msg=logout");
            return;
        }
        response.sendRedirect(request.getContextPath() + "/login.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String accion = request.getParameter("accion");

        if ("activar".equalsIgnoreCase(accion)) {
            String dui = request.getParameter("dui");
            String correo = request.getParameter("correo");
            String username = request.getParameter("username");
            String password = request.getParameter("password");
            String confirmar = request.getParameter("confirmarPassword");

            try {
                usuarioServicio.activarCuentaWeb(dui, correo, username, password, confirmar);
                response.sendRedirect(request.getContextPath() + "/login.jsp?msg=activado");
            } catch (BancoException ex) {
                request.setAttribute("error", ex.getMessage());
                request.setAttribute("duiPrevio", dui);
                request.setAttribute("correoPrevio", correo);
                request.setAttribute("usernamePrevio", username);
                request.getRequestDispatcher("/activar_cuenta.jsp").forward(request, response);
            }
            return;
        }

        String username = request.getParameter("username");
        String password = request.getParameter("password");

        try {
            Usuario usuario = usuarioServicio.iniciarSesion(username, password);
            HttpSession session = request.getSession(true);
            session.setAttribute("usuarioLogueado", usuario);
            response.sendRedirect(request.getContextPath() + "/DashboardServlet");
        } catch (BancoException ex) {
            request.setAttribute("error", ex.getMessage());
            request.setAttribute("usernamePrevio", username);
            request.getRequestDispatcher("/login.jsp").forward(request, response);
        }
    }
}