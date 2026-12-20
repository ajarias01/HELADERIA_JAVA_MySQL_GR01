package ec.edu.monster.modelo;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

/** CU-12 Gestionar clientes (ECUD-12) sobre VECLI_CLIEN. */
public class CatalogoClientes {

    private static final String SELECT = "SELECT VECLI_CODIGO, VECLI_TIPDOC, VECLI_NUMDOC, VECLI_NOMBRE, VECLI_APELLI, "
            + "VECLI_EMAIL, VECLI_FOTO, XEEST_CODIGO FROM vecli_clien ";

    private static Cliente mapear(ResultSet rs) throws SQLException {
        return new Cliente(rs.getString(1), rs.getString(2), rs.getString(3), rs.getString(4), rs.getString(5),
                rs.getString(6), rs.getString(7), rs.getString(8));
    }

    public Optional<Cliente> buscar(String codigo) throws SQLException {
        return ConexionBD.consultar(SELECT + "WHERE VECLI_CODIGO = ?", CatalogoClientes::mapear, codigo)
                .stream().findFirst();
    }

    /**
     * Todos los clientes; los parámetros solo filtran. documento busca en el número de cédula o pasaporte,
     * nombre en nombres y apellidos, y estado es A, I o vacío (todos).
     */
    public List<Cliente> listar(String documento, String nombre, String estado) throws SQLException {
        StringBuilder sql = new StringBuilder(SELECT).append("WHERE 1 = 1 ");
        List<Object> p = new ArrayList<>();
        if (documento != null && !documento.isBlank()) {
            sql.append("AND (VECLI_NUMDOC LIKE ? OR VECLI_CODIGO LIKE ?) ");
            p.add("%" + documento.trim() + "%");
            p.add("%" + documento.trim() + "%");
        }
        if (nombre != null && !nombre.isBlank()) {
            sql.append("AND CONCAT(VECLI_NOMBRE, ' ', VECLI_APELLI) LIKE ? ");
            p.add("%" + nombre.trim() + "%");
        }
        if ("A".equals(estado) || "I".equals(estado)) {
            sql.append("AND XEEST_CODIGO = ? ");
            p.add(estado);
        }
        sql.append("ORDER BY VECLI_APELLI, VECLI_NOMBRE");
        return ConexionBD.consultar(sql.toString(), CatalogoClientes::mapear, p.toArray());
    }

    /** Clientes activos: son los que se pueden elegir al registrar un pedido. */
    public List<Cliente> activos() throws SQLException {
        return listar("", "", "A");
    }

    /**
     * Registra al cliente con el siguiente código CLI-nnnnnn y devuelve ese código. El documento es opcional;
     * si lo tiene no puede repetirse (RN-015).
     */
    public String crear(Cliente c) throws SQLException, ReglaNegocioException {
        try (Connection cn = ConexionBD.obtener()) {
            cn.setAutoCommit(false);
            try {
                validarDocumentoUnico(cn, c.tipoDocumento(), c.numeroDocumento(), null);
                String codigo;
                // FOR UPDATE: dos altas simultáneas no obtienen el mismo número
                try (Statement st = cn.createStatement();
                        ResultSet rs = st.executeQuery("SELECT COALESCE(MAX(CAST(SUBSTRING(VECLI_CODIGO, 5) AS UNSIGNED)), 0) + 1 "
                                + "FROM vecli_clien WHERE VECLI_CODIGO REGEXP '^CLI-[0-9]{6}$' FOR UPDATE")) {
                    rs.next();
                    codigo = String.format("CLI-%06d", rs.getInt(1));
                }
                try (PreparedStatement ps = cn.prepareStatement(
                        "INSERT INTO vecli_clien (VECLI_CODIGO, VECLI_TIPDOC, VECLI_NUMDOC, VECLI_NOMBRE, VECLI_APELLI, "
                        + "VECLI_EMAIL, VECLI_FOTO, XEEST_CODIGO) VALUES (?, ?, ?, ?, ?, ?, ?, 'A')")) {
                    ps.setString(1, codigo);
                    ps.setString(2, c.tipoDocumento());
                    ps.setString(3, numeroONulo(c));
                    ps.setString(4, c.nombres());
                    ps.setString(5, c.apellidos());
                    ps.setString(6, c.email());
                    ps.setString(7, c.foto());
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

    public void actualizar(Cliente c) throws SQLException, ReglaNegocioException {
        try (Connection cn = ConexionBD.obtener()) {
            cn.setAutoCommit(false);
            try {
                validarDocumentoUnico(cn, c.tipoDocumento(), c.numeroDocumento(), c.codigo());
                try (PreparedStatement ps = cn.prepareStatement(
                        "UPDATE vecli_clien SET VECLI_TIPDOC = ?, VECLI_NUMDOC = ?, VECLI_NOMBRE = ?, VECLI_APELLI = ?, "
                        + "VECLI_EMAIL = ?, VECLI_FOTO = ? WHERE VECLI_CODIGO = ?")) {
                    ps.setString(1, c.tipoDocumento());
                    ps.setString(2, numeroONulo(c));
                    ps.setString(3, c.nombres());
                    ps.setString(4, c.apellidos());
                    ps.setString(5, c.email());
                    ps.setString(6, c.foto());
                    ps.setString(7, c.codigo());
                    ps.executeUpdate();
                }
                cn.commit();
            } catch (SQLException | ReglaNegocioException | RuntimeException e) {
                cn.rollback();
                throw e;
            }
        }
    }

    /** Inactivar o reactivar (ECUD-12): el registro nunca se borra. estado = "A" o "I". */
    public boolean cambiarEstado(String codigo, String estado) throws SQLException {
        if (!"A".equals(estado) && !"I".equals(estado)) {
            throw new IllegalArgumentException("Estado no válido");
        }
        return ConexionBD.ejecutar("UPDATE vecli_clien SET XEEST_CODIGO = ? WHERE VECLI_CODIGO = ?", estado, codigo) == 1;
    }

    private static String numeroONulo(Cliente c) {
        boolean sinDocumento = TipoDocumento.NINGUNO.codigo().equals(c.tipoDocumento())
                || c.numeroDocumento() == null || c.numeroDocumento().isBlank();
        return sinDocumento ? null : c.numeroDocumento().trim();
    }

    private static void validarDocumentoUnico(Connection cn, String tipo, String numero, String excluir)
            throws SQLException, ReglaNegocioException {
        if (TipoDocumento.NINGUNO.codigo().equals(tipo) || numero == null || numero.isBlank()) {
            return;
        }
        try (PreparedStatement ps = cn.prepareStatement(
                "SELECT VECLI_CODIGO FROM vecli_clien WHERE VECLI_TIPDOC = ? AND VECLI_NUMDOC = ? AND VECLI_CODIGO <> ?")) {
            ps.setString(1, tipo);
            ps.setString(2, numero.trim());
            ps.setString(3, excluir == null ? "" : excluir);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    TipoDocumento t = TipoDocumento.de(tipo);
                    throw new ReglaNegocioException("Ya existe un cliente con " + (t == null ? "ese documento" : t.descripcion().toLowerCase())
                            + " " + numero.trim() + " (" + rs.getString(1) + ").");
                }
            }
        }
    }
}
