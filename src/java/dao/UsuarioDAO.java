package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import modelo.RolUsuario;
import modelo.Usuario;

public class UsuarioDAO {

    public Usuario autenticar(String username, String password) throws SQLException {
        String sql = "SELECT id_usuario, username, nombre_mostrar, rol, estado, codigo_cliente "
                   + "FROM usuarios WHERE username = ? AND password = ?";
        Usuario usuario = null;

        try (Connection con = ConexionBD.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, username);
            ps.setString(2, password);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    usuario = new Usuario();
                    usuario.setIdUsuario(rs.getInt("id_usuario"));
                    usuario.setUsername(rs.getString("username"));
                    usuario.setNombreMostrar(rs.getString("nombre_mostrar"));
                    usuario.setRol(RolUsuario.valueOf(rs.getString("rol").toUpperCase()));
                    usuario.setEstado(rs.getString("estado"));

                    int codCliente = rs.getInt("codigo_cliente");
                    usuario.setCodigoCliente(rs.wasNull() ? null : codCliente);
                }
            }
        }
        return usuario;
    }

    public void crearUsuarioCliente(String username, String password, String nombreMostrar, int codigoCliente) throws SQLException {
        String sql = "INSERT INTO usuarios (username, password, nombre_mostrar, rol, estado, codigo_cliente) "
                   + "VALUES (?, ?, ?, 'CLIENTE', 'ACTIVO', ?)";
        try (Connection con = ConexionBD.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, username);
            ps.setString(2, password);
            ps.setString(3, nombreMostrar);
            ps.setInt(4, codigoCliente);
            ps.executeUpdate();
        }
    }

    public boolean existeUsername(String username) throws SQLException {
        String sql = "SELECT 1 FROM usuarios WHERE username = ?";
        try (Connection con = ConexionBD.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public boolean clienteYaTieneUsuario(int codigoCliente) throws SQLException {
        String sql = "SELECT 1 FROM usuarios WHERE codigo_cliente = ?";
        try (Connection con = ConexionBD.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, codigoCliente);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }
}