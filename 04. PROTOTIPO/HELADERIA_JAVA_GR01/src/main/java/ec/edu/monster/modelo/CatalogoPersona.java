package ec.edu.monster.modelo;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

/** CU-08 Gestionar personas (ECUD-08.1) sobre PEPER_PERSO. */
public class CatalogoPersona {

    private static final String SELECT =
            "SELECT p.PEPER_CODIGO, p.PEGEN_CODIGO, g.PEGEN_DESCRI, p.PEESC_CODIGO, e.PEESC_DESCRI, p.PEPER_APELLI, p.PEPER_NOMBRE, "
            + "p.PEPER_FECNAC, p.PEPER_CEDULA, p.PEPER_PASAPO, p.PEPER_EMAIL, p.PEPER_CARFAM, p.PEPER_FOTO, "
            + "p.PEPER_DISCAPACIDAD, p.XEEST_CODIGO, EXISTS(SELECT 1 FROM xeusu_usuar u WHERE u.PEPER_CODIGO = p.PEPER_CODIGO) "
            + "FROM peper_perso p JOIN pegen_genero g ON g.PEGEN_CODIGO = p.PEGEN_CODIGO "
            + "JOIN peesc_civil e ON e.PEESC_CODIGO = p.PEESC_CODIGO ";

    private static Persona mapear(ResultSet rs) throws SQLException {
        return new Persona(rs.getString(1), rs.getString(2), rs.getString(3), rs.getString(4), rs.getString(5),
                rs.getString(6), rs.getString(7), rs.getObject(8, LocalDate.class), rs.getString(9), rs.getString(10),
                rs.getString(11), rs.getInt(12), rs.getString(13), "S".equals(rs.getString(14)), rs.getString(15),
                rs.getBoolean(16));
    }

    /** Combobox de género (desde PEGEN_GENERO). */
    public List<Opcion> generos() throws SQLException {
        return ConexionBD.consultar("SELECT PEGEN_CODIGO, PEGEN_DESCRI FROM pegen_genero ORDER BY PEGEN_DESCRI",
                rs -> new Opcion(rs.getString(1), rs.getString(2)));
    }

    /** Combobox de estado civil (desde PEESC_CIVIL). */
    public List<Opcion> estadosCiviles() throws SQLException {
        return ConexionBD.consultar("SELECT PEESC_CODIGO, PEESC_DESCRI FROM peesc_civil ORDER BY PEESC_DESCRI",
                rs -> new Opcion(rs.getString(1), rs.getString(2)));
    }

    public List<Persona> listar(String filtro) throws SQLException {
        if (filtro == null || filtro.isBlank()) {
            return ConexionBD.consultar(SELECT + "ORDER BY p.PEPER_APELLI, p.PEPER_NOMBRE", CatalogoPersona::mapear);
        }
        String t = "%" + filtro.trim() + "%";
        return ConexionBD.consultar(SELECT + "WHERE p.PEPER_APELLI LIKE ? OR p.PEPER_NOMBRE LIKE ? OR p.PEPER_CEDULA LIKE ? "
                + "OR p.PEPER_PASAPO LIKE ? OR p.PEPER_CODIGO LIKE ? ORDER BY p.PEPER_APELLI, p.PEPER_NOMBRE",
                CatalogoPersona::mapear, t, t, t, t, t);
    }

    public Optional<Persona> buscar(String codigo) throws SQLException {
        return ConexionBD.consultar(SELECT + "WHERE p.PEPER_CODIGO = ?", CatalogoPersona::mapear, codigo)
                .stream().findFirst();
    }

    /**
     * Registra a la persona con el siguiente código PER-nnnnnn y devuelve ese código.
     * La cédula y el pasaporte no se pueden repetir.
     */
    public String crear(Persona p) throws SQLException, ReglaNegocioException {
        try (Connection cn = ConexionBD.obtener()) {
            cn.setAutoCommit(false);
            try {
                validarDocumentosUnicos(cn, p.cedula(), p.pasaporte(), null);
                String codigo;
                // FOR UPDATE evita que dos altas simultáneas obtengan el mismo número
                try (Statement st = cn.createStatement();
                        ResultSet rs = st.executeQuery("SELECT COALESCE(MAX(CAST(SUBSTRING(PEPER_CODIGO, 5) AS UNSIGNED)), 0) + 1 "
                                + "FROM peper_perso WHERE PEPER_CODIGO REGEXP '^PER-[0-9]{6}$' FOR UPDATE")) {
                    rs.next();
                    codigo = String.format("PER-%06d", rs.getInt(1));
                }
                try (PreparedStatement ps = cn.prepareStatement(
                        "INSERT INTO peper_perso (PEPER_CODIGO, PEGEN_CODIGO, PEESC_CODIGO, PEPER_APELLI, PEPER_NOMBRE, PEPER_FECNAC, "
                        + "PEPER_CEDULA, PEPER_PASAPO, PEPER_EMAIL, PEPER_CARFAM, PEPER_FOTO, PEPER_DISCAPACIDAD, XEEST_CODIGO) "
                        + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'A')")) {
                    ps.setString(1, codigo);
                    ps.setString(2, p.genero());
                    ps.setString(3, p.estadoCivil());
                    ps.setString(4, p.apellidos());
                    ps.setString(5, p.nombres());
                    ps.setObject(6, p.fechaNacimiento());
                    ps.setString(7, vacioANulo(p.cedula()));
                    ps.setString(8, vacioANulo(p.pasaporte()));
                    ps.setString(9, vacioANulo(p.email()));
                    ps.setInt(10, p.cargasFamiliares());
                    ps.setString(11, p.foto());
                    ps.setString(12, p.discapacidad() ? "S" : "N");
                    ps.executeUpdate();
                }
                cn.commit();
                return codigo;
            } catch (SQLException | ReglaNegocioException | RuntimeException e) {
                cn.rollback();
                throw e;
            }
        }
    }

    public void actualizar(Persona p) throws SQLException, ReglaNegocioException {
        try (Connection cn = ConexionBD.obtener()) {
            cn.setAutoCommit(false);
            try {
                validarDocumentosUnicos(cn, p.cedula(), p.pasaporte(), p.codigo());
                try (PreparedStatement ps = cn.prepareStatement(
                        "UPDATE peper_perso SET PEGEN_CODIGO = ?, PEESC_CODIGO = ?, PEPER_APELLI = ?, PEPER_NOMBRE = ?, "
                        + "PEPER_FECNAC = ?, PEPER_CEDULA = ?, PEPER_PASAPO = ?, PEPER_EMAIL = ?, PEPER_CARFAM = ?, "
                        + "PEPER_FOTO = ?, PEPER_DISCAPACIDAD = ? WHERE PEPER_CODIGO = ?")) {
                    ps.setString(1, p.genero());
                    ps.setString(2, p.estadoCivil());
                    ps.setString(3, p.apellidos());
                    ps.setString(4, p.nombres());
                    ps.setObject(5, p.fechaNacimiento());
                    ps.setString(6, vacioANulo(p.cedula()));
                    ps.setString(7, vacioANulo(p.pasaporte()));
                    ps.setString(8, vacioANulo(p.email()));
                    ps.setInt(9, p.cargasFamiliares());
                    ps.setString(10, p.foto());
                    ps.setString(11, p.discapacidad() ? "S" : "N");
                    ps.setString(12, p.codigo());
                    ps.executeUpdate();
                }
                // el pie de firma de su usuario es siempre «Nombres Apellidos»: se mantiene al día
                try (PreparedStatement ps = cn.prepareStatement(
                        "UPDATE xeusu_usuar SET XEUSU_PIEFIR = LEFT(?, 100) WHERE PEPER_CODIGO = ?")) {
                    ps.setString(1, p.nombres() + " " + p.apellidos());
                    ps.setString(2, p.codigo());
                    ps.executeUpdate();
                }
                cn.commit();
            } catch (SQLException | ReglaNegocioException | RuntimeException e) {
                cn.rollback();
                throw e;
            }
        }
    }

    /**
     * Inactivar o reactivar (ECUD-08, flujo alterno 3). Una persona con usuario ACTIVO no se inactiva:
     * primero hay que inactivar su usuario, para no dejar una cuenta funcionando sin su titular.
     */
    public void cambiarEstado(String codigo, String estado) throws SQLException, ReglaNegocioException {
        if (!"A".equals(estado) && !"I".equals(estado)) {
            throw new IllegalArgumentException("Estado no válido");
        }
        if ("I".equals(estado) && !ConexionBD.consultar(
                "SELECT 1 FROM xeusu_usuar WHERE PEPER_CODIGO = ? AND XEEST_CODIGO = 'A'", rs -> 1, codigo).isEmpty()) {
            throw new ReglaNegocioException("La persona tiene un usuario activo. Inactive o bloquee primero su usuario.");
        }
        ConexionBD.ejecutar("UPDATE peper_perso SET XEEST_CODIGO = ? WHERE PEPER_CODIGO = ?", estado, codigo);
    }

    private static String vacioANulo(String v) {
        return v == null || v.isBlank() ? null : v.trim();
    }

    /** «La cédula de la persona es válida y única» (RF-PER-003). */
    private static void validarDocumentosUnicos(Connection cn, String cedula, String pasaporte, String excluirCodigo)
            throws SQLException, ReglaNegocioException {
        if (cedula != null && !cedula.isBlank() && existe(cn, "PEPER_CEDULA", cedula, excluirCodigo)) {
            throw new ReglaNegocioException("Ya existe una persona con la cédula " + cedula + ".");
        }
        if (pasaporte != null && !pasaporte.isBlank() && existe(cn, "PEPER_PASAPO", pasaporte, excluirCodigo)) {
            throw new ReglaNegocioException("Ya existe una persona con el pasaporte " + pasaporte + ".");
        }
    }

    /** columna viene de constantes de este archivo, nunca del usuario. */
    private static boolean existe(Connection cn, String columna, String valor, String excluirCodigo) throws SQLException {
        try (PreparedStatement ps = cn.prepareStatement(
                "SELECT 1 FROM peper_perso WHERE " + columna + " = ? AND PEPER_CODIGO <> ?")) {
            ps.setString(1, valor);
            ps.setString(2, excluirCodigo == null ? "" : excluirCodigo);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }
}
