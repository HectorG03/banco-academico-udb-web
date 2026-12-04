package servicio;

import dao.UsuarioDAO;
import excepciones.BancoException;
import java.sql.SQLException;
import modelo.Usuario;
import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;

public class UsuarioServicio {

    private static final Logger logger = LogManager.getLogger(UsuarioServicio.class);
    private final UsuarioDAO usuarioDAO;

    public UsuarioServicio() {
        this.usuarioDAO = new UsuarioDAO();
    }

    public Usuario iniciarSesion(String username, String password) throws BancoException {
        try {
            if (username == null || username.trim().isEmpty() || password == null || password.trim().isEmpty()) {
                logger.warn("Intento de inicio de sesión web con credenciales vacías.");
                throw new BancoException("Debe ingresar su usuario y contraseña.");
            }

            Usuario usuario = usuarioDAO.autenticar(username.trim(), password.trim());
            if (usuario == null) {
                logger.warn("Inicio de sesión web fallido: credenciales incorrectas para usuario '{}'.", username);
                throw new BancoException("Usuario o contraseña incorrectos.");
            }

            if (!"ACTIVO".equalsIgnoreCase(usuario.getEstado())) {
                logger.warn("Inicio de sesión web rechazado: usuario '{}' se encuentra INACTIVO.", username);
                throw new BancoException("Su cuenta de acceso se encuentra inactiva. Contacte al administrador.");
            }

            logger.info("Inicio de sesión web exitoso | Usuario: {} | Rol: {}", usuario.getUsername(), usuario.getRol());
            return usuario;

        } catch (SQLException ex) {
            logger.error("Error SQL al autenticar usuario '{}': {}", username, ex.getMessage(), ex);
            throw new BancoException("Error de conexión con la base de datos al iniciar sesión.");
        }
    }
}