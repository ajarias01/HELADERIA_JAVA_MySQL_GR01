package ec.edu.monster.modelo;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

/** Operaciones sobre XEUSU_USUAR: CU-02 Gestionar usuarios y CU-05 Cambiar clave. */
public class CatalogoUsuarios {

    /**
     * Cambia la clave con nuevo salt y nuevo hash, y marca FECMOD = NOW() (deja de ser temporal).
     * XEUSU_PASWD es la PK y XEUXP_USUPE la referencia con ON UPDATE CASCADE,
     * así que al actualizar el usuario la asignación de perfiles se actualiza sola.
     *
     * @return false si la clave actual no es correcta
     */
    public boolean cambiarClave(String login, String actual, String nueva) throws SQLException {
        try (Connection cn = ConexionBD.obtener()) {
            cn.setAutoCommit(false);
            try {
                String hash;
                String salt;
                try (PreparedStatement ps = cn.prepareStatement(
                        "SELECT XEUSU_PASWD, XEUSU_SALT FROM xeusu_usuar WHERE XEUSU_LOGIN = ? FOR UPDATE")) {
                    ps.setString(1, login);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            cn.rollback();
                            return false;
                        }
                        hash = rs.getString(1);
                        salt = rs.getString(2);
                    }
                }
                if (!Seguridad.coincide(actual, salt, hash)) {
                    cn.rollback();
                    return false;
                }
                String nuevoSalt = Seguridad.nuevoSalt();
                try (PreparedStatement ps = cn.prepareStatement(
                        "UPDATE xeusu_usuar SET XEUSU_PASWD = ?, XEUSU_SALT = ?, XEUSU_FECMOD = NOW() "
                        + "WHERE XEUSU_LOGIN = ?")) {
                    ps.setString(1, Seguridad.derivar(nueva, nuevoSalt));
                    ps.setString(2, nuevoSalt);
                    ps.setString(3, login);
                    ps.executeUpdate();
                }
                cn.commit();
                return true;
            } catch (SQLException | RuntimeException e) {
                cn.rollback();
                throw e;
            }
        }
    }

    // ------------------------------------------------------------------ CU-02 Gestionar usuarios

    private static final String SELECT_USUARIO =
            "SELECT u.XEUSU_LOGIN, u.XEEST_CODIGO, u.PEPER_CODIGO, CONCAT(p.PEPER_NOMBRE, ' ', p.PEPER_APELLI), "
            + "u.XEUSU_PIEFIR, (u.XEUSU_FECMOD <= u.XEUSU_FECCRE), "
            + "COALESCE((SELECT GROUP_CONCAT(a.XEPER_CODIGO ORDER BY a.XEPER_CODIGO SEPARATOR ', ') FROM xeuxp_usupe a "
            + "WHERE a.XEUSU_PASWD = u.XEUSU_PASWD AND a.XEUXP_FECRET IS NULL), 'Sin perfil') "
            + "FROM xeusu_usuar u JOIN peper_perso p ON p.PEPER_CODIGO = u.PEPER_CODIGO ";

    private static Usuario mapear(java.sql.ResultSet rs) throws SQLException {
        return new Usuario(rs.getString(1), rs.getString(2), rs.getString(3), rs.getString(4),
                rs.getString(5), rs.getBoolean(6), rs.getString(7));
    }

    public List<Usuario> listar(String filtro) throws SQLException {
        if (filtro == null || filtro.isBlank()) {
            return ConexionBD.consultar(SELECT_USUARIO + "ORDER BY u.XEUSU_LOGIN", CatalogoUsuarios::mapear);
        }
        String patron = "%" + filtro.trim() + "%";
        return ConexionBD.consultar(SELECT_USUARIO + "WHERE u.XEUSU_LOGIN LIKE ? OR p.PEPER_NOMBRE LIKE ? "
                + "OR p.PEPER_APELLI LIKE ? ORDER BY u.XEUSU_LOGIN", CatalogoUsuarios::mapear, patron, patron, patron);
    }

    public Optional<Usuario> buscar(String login) throws SQLException {
        return ConexionBD.consultar(SELECT_USUARIO + "WHERE u.XEUSU_LOGIN = ?", CatalogoUsuarios::mapear, login)
                .stream().findFirst();
    }

    /** RN-019: el combobox solo ofrece personas que todavía no tienen usuario. */
    public List<Opcion> personasSinUsuario() throws SQLException {
        return ConexionBD.consultar(
                "SELECT p.PEPER_CODIGO, CONCAT(p.PEPER_NOMBRE, ' ', p.PEPER_APELLI, ' (', p.PEPER_CEDULA, ')') "
                + "FROM peper_perso p WHERE p.XEEST_CODIGO = 'A' AND NOT EXISTS (SELECT 1 FROM xeusu_usuar u WHERE u.PEPER_CODIGO = p.PEPER_CODIGO) "
                + "ORDER BY p.PEPER_APELLI, p.PEPER_NOMBRE",
                rs -> new Opcion(rs.getString(1), rs.getString(2)));
    }

    /**
     * Crea el usuario de una persona: el sistema genera el login (inicial del nombre + primer apellido), una clave
     * temporal y el pie de firma («Nombres Apellidos»). Se guarda solo el hash PBKDF2 con un salt nuevo (RN-016)
     * y FECCRE = FECMOD, que marca la clave como temporal (RN-022). Devuelve las credenciales para entregarlas.
     */
    public Credenciales crear(String persona) throws SQLException, ReglaNegocioException {
        try (Connection cn = ConexionBD.obtener()) {
            cn.setAutoCommit(false);
            try {
                String nombres;
                String apellidos;
                // FOR UPDATE: dos administradores no pueden crear a la vez dos usuarios para la misma persona (RN-019)
                try (PreparedStatement ps = cn.prepareStatement(
                        "SELECT PEPER_NOMBRE, PEPER_APELLI FROM peper_perso WHERE PEPER_CODIGO = ? AND XEEST_CODIGO = 'A' FOR UPDATE")) {
                    ps.setString(1, persona);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            throw new ReglaNegocioException("La persona seleccionada no existe o está inactiva.");
                        }
                        nombres = rs.getString(1);
                        apellidos = rs.getString(2);
                    }
                }
                if (existe(cn, "SELECT 1 FROM xeusu_usuar WHERE PEPER_CODIGO = ?", persona)) {
                    throw new ReglaNegocioException("Esa persona ya tiene un usuario asignado.");
                }
                String login = GeneradorCredenciales.login(nombres, apellidos, candidato -> {
                    try {
                        return existe(cn, "SELECT 1 FROM xeusu_usuar WHERE XEUSU_LOGIN = ?", candidato);
                    } catch (SQLException e) {
                        throw new IllegalStateException(e);
                    }
                });
                String clave = GeneradorCredenciales.clave();
                String salt = Seguridad.nuevoSalt();
                Timestamp ahora = Timestamp.valueOf(LocalDateTime.now().withNano(0));
                try (PreparedStatement ps = cn.prepareStatement(
                        "INSERT INTO xeusu_usuar (XEUSU_PASWD, XEUSU_LOGIN, XEUSU_SALT, XEEST_CODIGO, PEPER_CODIGO, "
                        + "XEUSU_FECCRE, XEUSU_FECMOD, XEUSU_PIEFIR) VALUES (?, ?, ?, 'A', ?, ?, ?, ?)")) {
                    ps.setString(1, Seguridad.derivar(clave, salt));
                    ps.setString(2, login);
                    ps.setString(3, salt);
                    ps.setString(4, persona);
                    ps.setTimestamp(5, ahora);
                    ps.setTimestamp(6, ahora);
                    String pie = nombres + " " + apellidos;
                    ps.setString(7, pie.length() > 100 ? pie.substring(0, 100) : pie);
                    ps.executeUpdate();
                }
                cn.commit();
                return new Credenciales(login, clave);
            } catch (SQLException | ReglaNegocioException | RuntimeException e) {
                cn.rollback();
                throw e;
            }
        }
    }

    /** El login y la persona no cambian (RN-025); el pie de firma sigue al nombre de la persona. Estado: A, I o B. */
    public boolean actualizar(String login, String estado) throws SQLException {
        return ConexionBD.ejecutar("UPDATE xeusu_usuar SET XEEST_CODIGO = ? WHERE XEUSU_LOGIN = ?", estado, login) == 1;
    }

    /**
     * Restablecer clave: el sistema genera una clave temporal nueva y la devuelve (para entregarla). Se deja
     * FECMOD = FECCRE para que el usuario deba cambiarla en el próximo ingreso (RN-022). Sus perfiles se
     * conservan porque XEUXP_USUPE se actualiza en cascada.
     */
    public String restablecerClave(String login) throws SQLException {
        String nueva = GeneradorCredenciales.clave();
        String salt = Seguridad.nuevoSalt();
        ConexionBD.ejecutar("UPDATE xeusu_usuar SET XEUSU_PASWD = ?, XEUSU_SALT = ?, XEUSU_FECMOD = XEUSU_FECCRE "
                + "WHERE XEUSU_LOGIN = ?", Seguridad.derivar(nueva, salt), salt, login);
        return nueva;
    }

    /** ¿Es el login un administrador activo (ADMIN001 vigente)? */
    public boolean esAdministradorActivo(String login) throws SQLException {
        return !ConexionBD.consultar(
                "SELECT 1 FROM xeusu_usuar u JOIN xeuxp_usupe a ON a.XEUSU_PASWD = u.XEUSU_PASWD "
                + "WHERE u.XEUSU_LOGIN = ? AND u.XEEST_CODIGO = 'A' AND a.XEPER_CODIGO = 'ADMIN001' AND a.XEUXP_FECRET IS NULL",
                rs -> 1, login).isEmpty();
    }

    /** Cuántos administradores activos hay: nunca se debe dejar al sistema sin ninguno. */
    public int administradoresActivos() throws SQLException {
        return ConexionBD.consultar(
                "SELECT COUNT(DISTINCT u.XEUSU_LOGIN) FROM xeusu_usuar u JOIN xeuxp_usupe a ON a.XEUSU_PASWD = u.XEUSU_PASWD "
                + "WHERE u.XEEST_CODIGO = 'A' AND a.XEPER_CODIGO = 'ADMIN001' AND a.XEUXP_FECRET IS NULL",
                rs -> rs.getInt(1)).get(0);
    }

    private static boolean existe(Connection cn, String sql, String valor) throws SQLException {
        try (PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setString(1, valor);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }
}
