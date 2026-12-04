package servicio;

import dao.ClienteDAO;
import dao.UsuarioDAO;
import excepciones.BancoException;
import java.sql.SQLException;
import modelo.Cliente;
import modelo.EstadoCliente;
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

    public void activarCuentaWeb(String dui, String correo, String username, String password, String confirmarPassword)
            throws BancoException {
        try {
            if (dui == null || dui.trim().isEmpty() || correo == null || correo.trim().isEmpty()
                    || username == null || username.trim().isEmpty() || password == null || password.trim().isEmpty()) {
                throw new BancoException("Todos los campos son obligatorios.");
            }

            if (!username.trim().matches("^[a-zA-Z0-9._]{4,30}$")) {
                throw new BancoException("El usuario debe tener entre 4 y 30 caracteres (letras, números, punto o guion bajo).");
            }

            if (password.trim().length() < 6) {
                throw new BancoException("La contraseña debe tener al menos 6 caracteres.");
            }

            if (!password.equals(confirmarPassword)) {
                throw new BancoException("Las contraseñas no coinciden.");
            }

            ClienteDAO clienteDAO = new ClienteDAO();
            Cliente cliente = clienteDAO.buscarPorDui(dui.trim());

            if (cliente == null || !cliente.getCorreo().equalsIgnoreCase(correo.trim())) {
                logger.warn("Activación web fallida: DUI {} y correo {} no coinciden con ningún cliente.", dui, correo);
                throw new BancoException("Los datos de identidad (DUI y correo electrónico) no coinciden con nuestros registros.");
            }

            if (cliente.getEstado() != EstadoCliente.ACTIVO) {
                logger.warn("Activación web rechazada: cliente {} está en estado {}.", dui, cliente.getEstado());
                throw new BancoException("Su perfil de cliente no se encuentra Activo. Acuda a una sucursal.");
            }

            if (usuarioDAO.clienteYaTieneUsuario(cliente.getCodigoCliente())) {
                logger.warn("Activación web rechazada: cliente DUI {} ya posee un usuario registrado.", dui);
                throw new BancoException("Este cliente ya tiene un usuario de Banca en Línea activo.");
            }

            if (usuarioDAO.existeUsername(username.trim().toLowerCase())) {
                throw new BancoException("El nombre de usuario '" + username.trim() + "' ya está en uso. Elija otro.");
            }

            usuarioDAO.crearUsuarioCliente(
                    username.trim().toLowerCase(),
                    password.trim(),
                    cliente.getNombre(),
                    cliente.getCodigoCliente()
            );

            logger.info("Banca en Línea activada | Cliente: {} (DUI: {}) | Nuevo usuario: {}",
                    cliente.getNombre(), cliente.getDui(), username.trim().toLowerCase());

        } catch (SQLException ex) {
            logger.error("Error SQL durante activación web para DUI {}: {}", dui, ex.getMessage(), ex);
            throw new BancoException("Error de conexión con la base de datos al activar su usuario.");
        }
    }
}