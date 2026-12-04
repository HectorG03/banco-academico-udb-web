package controlador;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import modelo.RolUsuario;
import modelo.Usuario;
import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;

@WebFilter("/*")
public class FiltroSeguridad implements Filter {

    private static final Logger logger = LogManager.getLogger(FiltroSeguridad.class);

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;

        String contextPath = request.getContextPath();
        String uri = request.getRequestURI().substring(contextPath.length());

        // Evitar caché del navegador para que no puedan volver atrás tras cerrar sesión
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);

        // Rutas públicas permitidas sin sesión
        boolean esRutaPublica = uri.equals("/")
                || uri.equals("/index.html")
                || uri.equals("/login.jsp")
                || uri.equals("/activar_cuenta.jsp")
                || uri.equals("/LoginServlet")
                || uri.startsWith("/css/")
                || uri.startsWith("/js/")
                || uri.startsWith("/img/");

        if (esRutaPublica) {
            chain.doFilter(request, response);
            return;
        }

        HttpSession session = request.getSession(false);
        Usuario usuario = (session != null) ? (Usuario) session.getAttribute("usuarioLogueado") : null;

        if (usuario == null) {
            logger.warn("Acceso no autenticado bloqueado a ruta: {}", uri);
            response.sendRedirect(contextPath + "/login.jsp?error=sesion");
            return;
        }

        RolUsuario rol = usuario.getRol();

        // Control de acceso por rol
        if ((uri.startsWith("/admin") || uri.equals("/AdminServlet") || uri.equals("/ReporteServlet"))
                && rol != RolUsuario.ADMINISTRADOR) {
            logger.warn("Acceso denegado por rol | Usuario: {} ({}) intentó acceder a {}", usuario.getUsername(), rol, uri);
            response.sendRedirect(contextPath + "/DashboardServlet?error=permiso");
            return;
        }

        if ((uri.startsWith("/cajero") || uri.equals("/CajeroServlet"))
                && rol != RolUsuario.CAJERO && rol != RolUsuario.ADMINISTRADOR) {
            logger.warn("Acceso denegado por rol | Usuario: {} ({}) intentó acceder a {}", usuario.getUsername(), rol, uri);
            response.sendRedirect(contextPath + "/DashboardServlet?error=permiso");
            return;
        }

        if ((uri.startsWith("/cliente") || uri.equals("/ClienteServlet"))
                && rol != RolUsuario.CLIENTE) {
            logger.warn("Acceso denegado por rol | Usuario: {} ({}) intentó acceder a {}", usuario.getUsername(), rol, uri);
            response.sendRedirect(contextPath + "/DashboardServlet?error=permiso");
            return;
        }

        chain.doFilter(request, response);
    }
}