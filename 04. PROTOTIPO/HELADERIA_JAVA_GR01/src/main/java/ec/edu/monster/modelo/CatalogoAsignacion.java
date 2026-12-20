package ec.edu.monster.modelo;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Collection;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

/** CU-04 Asignar usuario a perfil (ECUD-04.1) sobre XEUXP_USUPE. */
public class CatalogoAsignacion {

    private final CatalogoUsuarios usuarios = new CatalogoUsuarios();

    /** Historial completo del usuario: vigentes primero, luego los retirados. */
    public List<AsignacionPerfil> deUsuario(String login) throws SQLException {
        return ConexionBD.consultar(
                "SELECT a.XEPER_CODIGO, f.XEPER_DESCRI, a.XEUXP_FECASI, a.XEUXP_FECRET "
                + "FROM xeusu_usuar u JOIN xeuxp_usupe a ON a.XEUSU_PASWD = u.XEUSU_PASWD "
                + "JOIN xeper_perfi f ON f.XEPER_CODIGO = a.XEPER_CODIGO "
                + "WHERE u.XEUSU_LOGIN = ? ORDER BY (a.XEUXP_FECRET IS NOT NULL), a.XEPER_CODIGO, a.XEUXP_FECASI DESC",
                rs -> new AsignacionPerfil(rs.getString(1), rs.getString(2),
                        rs.getObject(3, LocalDate.class), rs.getObject(4, LocalDate.class)), login);
    }

    /** Usuarios que tienen vigente un perfil (consulta inversa del ECUD-04.1). */
    public List<Usuario> usuariosDelPerfil(String perfil) throws SQLException {
        return ConexionBD.consultar(
                "SELECT u.XEUSU_LOGIN, u.XEEST_CODIGO, u.PEPER_CODIGO, CONCAT(p.PEPER_NOMBRE, ' ', p.PEPER_APELLI), "
                + "u.XEUSU_PIEFIR, (u.XEUSU_FECMOD <= u.XEUSU_FECCRE), a.XEPER_CODIGO "
                + "FROM xeusu_usuar u JOIN peper_perso p ON p.PEPER_CODIGO = u.PEPER_CODIGO "
                + "JOIN xeuxp_usupe a ON a.XEUSU_PASWD = u.XEUSU_PASWD "
                + "WHERE a.XEPER_CODIGO = ? AND a.XEUXP_FECRET IS NULL ORDER BY u.XEUSU_LOGIN",
                rs -> new Usuario(rs.getString(1), rs.getString(2), rs.getString(3), rs.getString(4),
                        rs.getString(5), rs.getBoolean(6), rs.getString(7)), perfil);
    }

    /**
     * Asigna un perfil. Precondición del ECUD: el usuario existe y está activo.
     * Si el perfil ya estuvo asignado el mismo día y se retiró, se reactiva (ON DUPLICATE KEY).
     */
    public void asignar(String login, String perfil) throws SQLException, ReglaNegocioException {
        Usuario u = usuarios.buscar(login).orElseThrow(() -> new ReglaNegocioException("El usuario no existe."));
        if (!u.activo()) {
            throw new ReglaNegocioException("Solo se pueden asignar perfiles a usuarios activos.");
        }
        if (ConexionBD.consultar("SELECT 1 FROM xeper_perfi WHERE XEPER_CODIGO = ?", rs -> 1, perfil).isEmpty()) {
            throw new ReglaNegocioException("El perfil no existe.");
        }
        if (deUsuario(login).stream().anyMatch(a -> a.vigente() && a.perfil().equals(perfil))) {
            throw new ReglaNegocioException("El usuario ya tiene vigente ese perfil.");
        }
        ConexionBD.ejecutar("INSERT INTO xeuxp_usupe (XEUSU_PASWD, XEPER_CODIGO, XEUXP_FECASI, XEUXP_FECRET) "
                + "SELECT u.XEUSU_PASWD, ?, CURDATE(), NULL FROM xeusu_usuar u WHERE u.XEUSU_LOGIN = ? "
                + "ON DUPLICATE KEY UPDATE XEUXP_FECRET = NULL", perfil, login);
    }

    /**
     * Retira el perfil poniendo la fecha de hoy en XEUXP_FECRET: un perfil retirado no otorga acceso (RN-018).
     * No se permite dejar al sistema sin administradores activos.
     */
    public void retirar(String login, String perfil) throws SQLException, ReglaNegocioException {
        if ("ADMIN001".equals(perfil) && usuarios.esAdministradorActivo(login) && usuarios.administradoresActivos() <= 1) {
            throw new ReglaNegocioException("No se puede retirar el perfil ADMIN001 al único administrador activo.");
        }
        int n = ConexionBD.ejecutar("UPDATE xeuxp_usupe a JOIN xeusu_usuar u ON u.XEUSU_PASWD = a.XEUSU_PASWD "
                + "SET a.XEUXP_FECRET = CURDATE() "
                + "WHERE u.XEUSU_LOGIN = ? AND a.XEPER_CODIGO = ? AND a.XEUXP_FECRET IS NULL", login, perfil);
        if (n == 0) {
            throw new ReglaNegocioException("El usuario no tiene vigente ese perfil.");
        }
    }

    // ------------------------------------------------------------------ asignación por perfil (varios usuarios)

    private static final String SELECT_USUARIO_DE_PERFIL =
            "SELECT u.XEUSU_LOGIN, u.XEEST_CODIGO, u.PEPER_CODIGO, CONCAT(p.PEPER_NOMBRE, ' ', p.PEPER_APELLI), "
            + "u.XEUSU_PIEFIR, (u.XEUSU_FECMOD <= u.XEUSU_FECCRE), ? "
            + "FROM xeusu_usuar u JOIN peper_perso p ON p.PEPER_CODIGO = u.PEPER_CODIGO ";

    private static Usuario mapear(java.sql.ResultSet rs) throws SQLException {
        return new Usuario(rs.getString(1), rs.getString(2), rs.getString(3), rs.getString(4),
                rs.getString(5), rs.getBoolean(6), rs.getString(7));
    }

    /** Usuarios ACTIVOS que todavía no tienen vigente el perfil (la lista «Disponibles»). */
    public List<Usuario> disponiblesParaPerfil(String perfil) throws SQLException {
        return ConexionBD.consultar(SELECT_USUARIO_DE_PERFIL
                + "WHERE u.XEEST_CODIGO = 'A' AND NOT EXISTS (SELECT 1 FROM xeuxp_usupe a WHERE a.XEUSU_PASWD = u.XEUSU_PASWD "
                + "AND a.XEPER_CODIGO = ? AND a.XEUXP_FECRET IS NULL) ORDER BY u.XEUSU_LOGIN",
                CatalogoAsignacion::mapear, perfil, perfil);
    }

    /** Asigna el perfil a todos los usuarios activos que aún no lo tienen. */
    public ResultadoMasivo asignarTodos(String perfil) throws SQLException, ReglaNegocioException {
        List<String> logins = disponiblesParaPerfil(perfil).stream().map(Usuario::login).toList();
        return logins.isEmpty() ? new ResultadoMasivo(0, List.of()) : asignarVarios(perfil, logins);
    }

    /**
     * Asigna el perfil a los usuarios indicados en una sola transacción. Se omiten (y se informa) los que
     * no existen, no están activos o ya lo tienen vigente.
     */
    public ResultadoMasivo asignarVarios(String perfil, Collection<String> logins) throws SQLException, ReglaNegocioException {
        if (ConexionBD.consultar("SELECT 1 FROM xeper_perfi WHERE XEPER_CODIGO = ?", rs -> 1, perfil).isEmpty()) {
            throw new ReglaNegocioException("El perfil no existe.");
        }
        Set<String> pedidos = new LinkedHashSet<>(logins);
        if (pedidos.isEmpty()) {
            throw new ReglaNegocioException("Seleccione al menos un usuario.");
        }
        Set<String> yaLoTienen = new LinkedHashSet<>(usuariosDelPerfil(perfil).stream().map(Usuario::login).toList());
        List<String> omitidos = new ArrayList<>();
        int hechos = 0;
        try (Connection cn = ConexionBD.obtener()) {
            cn.setAutoCommit(false);
            try (PreparedStatement ps = cn.prepareStatement(
                    "INSERT INTO xeuxp_usupe (XEUSU_PASWD, XEPER_CODIGO, XEUXP_FECASI, XEUXP_FECRET) "
                    + "SELECT u.XEUSU_PASWD, ?, CURDATE(), NULL FROM xeusu_usuar u WHERE u.XEUSU_LOGIN = ? AND u.XEEST_CODIGO = 'A' "
                    + "ON DUPLICATE KEY UPDATE XEUXP_FECRET = NULL")) {
                for (String login : pedidos) {
                    if (yaLoTienen.contains(login)) {
                        omitidos.add(login + " (ya lo tenía)");
                        continue;
                    }
                    ps.setString(1, perfil);
                    ps.setString(2, login);
                    if (ps.executeUpdate() > 0) {
                        hechos++;
                    } else {
                        omitidos.add(login + " (no existe o no está activo)");
                    }
                }
                cn.commit();
            } catch (SQLException | RuntimeException e) {
                cn.rollback();
                throw e;
            }
        }
        return new ResultadoMasivo(hechos, omitidos);
    }

    /** Retira el perfil a todos los usuarios que lo tienen vigente. */
    public ResultadoMasivo retirarTodos(String perfil, String quienRetira) throws SQLException, ReglaNegocioException {
        List<String> logins = usuariosDelPerfil(perfil).stream().map(Usuario::login).toList();
        return logins.isEmpty() ? new ResultadoMasivo(0, List.of()) : retirarVarios(perfil, logins, quienRetira);
    }

    /**
     * Retira el perfil (fecha de retiro = hoy, nada se borra) a los usuarios indicados, en una transacción.
     * En ADMIN001 nunca se retira a quien está operando y nunca se deja al sistema sin un administrador activo.
     */
    public ResultadoMasivo retirarVarios(String perfil, Collection<String> logins, String quienRetira)
            throws SQLException, ReglaNegocioException {
        Set<String> pedidos = new LinkedHashSet<>(logins);
        if (pedidos.isEmpty()) {
            throw new ReglaNegocioException("Seleccione al menos un usuario.");
        }
        List<String> omitidos = new ArrayList<>();
        if ("ADMIN001".equals(perfil)) {
            if (pedidos.removeIf(l -> l.equalsIgnoreCase(quienRetira))) {
                omitidos.add(quienRetira + " (no puede retirarse a sí mismo ADMIN001)");
            }
            if (pedidos.isEmpty()) {
                return new ResultadoMasivo(0, omitidos);
            }
            Set<String> administradores = new LinkedHashSet<>(ConexionBD.consultar(
                    "SELECT DISTINCT u.XEUSU_LOGIN FROM xeusu_usuar u JOIN xeuxp_usupe a ON a.XEUSU_PASWD = u.XEUSU_PASWD "
                    + "WHERE u.XEEST_CODIGO = 'A' AND a.XEPER_CODIGO = 'ADMIN001' AND a.XEUXP_FECRET IS NULL",
                    rs -> rs.getString(1)));
            administradores.removeAll(pedidos);
            if (administradores.isEmpty()) {
                throw new ReglaNegocioException("No se puede dejar el sistema sin administradores activos.");
            }
        }
        int hechos = 0;
        try (Connection cn = ConexionBD.obtener()) {
            cn.setAutoCommit(false);
            try (PreparedStatement ps = cn.prepareStatement(
                    "UPDATE xeuxp_usupe a JOIN xeusu_usuar u ON u.XEUSU_PASWD = a.XEUSU_PASWD SET a.XEUXP_FECRET = CURDATE() "
                    + "WHERE u.XEUSU_LOGIN = ? AND a.XEPER_CODIGO = ? AND a.XEUXP_FECRET IS NULL")) {
                for (String login : pedidos) {
                    ps.setString(1, login);
                    ps.setString(2, perfil);
                    if (ps.executeUpdate() > 0) {
                        hechos++;
                    } else {
                        omitidos.add(login + " (no lo tenía vigente)");
                    }
                }
                cn.commit();
            } catch (SQLException | RuntimeException e) {
                cn.rollback();
                throw e;
            }
        }
        return new ResultadoMasivo(hechos, omitidos);
    }
}
