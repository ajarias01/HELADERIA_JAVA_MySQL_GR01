package ec.edu.monster.modelo;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

/** CU-07 Gestionar cargos (ECUD-07.1) sobre PECAR_CARGO. */
public class CatalogoCargos {

    private static final String SELECT = "SELECT c.PEDEP_CODIGO, d.PEDEP_DESCRIP, c.PECAR_CODIGO, c.PECAR_DESCRI "
            + "FROM pecar_cargo c JOIN pedep_depar d ON d.PEDEP_CODIGO = c.PEDEP_CODIGO ";

    private static Cargo mapear(java.sql.ResultSet rs) throws SQLException {
        return new Cargo(rs.getString(1), rs.getString(2), rs.getString(3), rs.getString(4));
    }

    /** Combobox de departamentos (se carga desde la base de datos). */
    public List<Opcion> departamentos() throws SQLException {
        return ConexionBD.consultar("SELECT PEDEP_CODIGO, PEDEP_DESCRIP FROM pedep_depar ORDER BY PEDEP_DESCRIP",
                rs -> new Opcion(rs.getString(1), rs.getString(2)));
    }

    /** Cargos del departamento elegido (vacío = todos) con filtro opcional por texto. */
    public List<Cargo> listar(String departamento, String filtro) throws SQLException {
        StringBuilder sql = new StringBuilder(SELECT).append("WHERE 1 = 1 ");
        List<Object> p = new ArrayList<>();
        if (departamento != null && !departamento.isBlank()) {
            sql.append("AND c.PEDEP_CODIGO = ? ");
            p.add(departamento);
        }
        if (filtro != null && !filtro.isBlank()) {
            sql.append("AND (c.PECAR_CODIGO LIKE ? OR c.PECAR_DESCRI LIKE ?) ");
            p.add("%" + filtro.trim() + "%");
            p.add("%" + filtro.trim() + "%");
        }
        sql.append("ORDER BY d.PEDEP_DESCRIP, c.PECAR_CODIGO");
        return ConexionBD.consultar(sql.toString(), CatalogoCargos::mapear, p.toArray());
    }

    public Optional<Cargo> buscar(String departamento, String codigo) throws SQLException {
        return ConexionBD.consultar(SELECT + "WHERE c.PEDEP_CODIGO = ? AND c.PECAR_CODIGO = ?",
                CatalogoCargos::mapear, departamento, codigo).stream().findFirst();
    }

    /**
     * RN-020: el código numérico (001, 002...) lo asigna el sistema, es el siguiente libre dentro del
     * departamento, y junto al código del departamento forma el código visible (PRO-003).
     *
     * @return el código numérico generado
     */
    public String crear(String departamento, String descripcion) throws SQLException, ReglaNegocioException {
        try (Connection cn = ConexionBD.obtener()) {
            cn.setAutoCommit(false);
            try {
                // FOR UPDATE sobre el departamento: dos altas simultáneas no obtienen el mismo número
                try (PreparedStatement ps = cn.prepareStatement("SELECT 1 FROM pedep_depar WHERE PEDEP_CODIGO = ? FOR UPDATE")) {
                    ps.setString(1, departamento);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            throw new ReglaNegocioException("El departamento seleccionado no existe.");
                        }
                    }
                }
                int siguiente;
                try (PreparedStatement ps = cn.prepareStatement(
                        "SELECT COALESCE(MAX(CAST(PECAR_CODIGO AS UNSIGNED)), 0) + 1 FROM pecar_cargo "
                        + "WHERE PEDEP_CODIGO = ? AND PECAR_CODIGO REGEXP '^[0-9]{3}$'")) {
                    ps.setString(1, departamento);
                    try (ResultSet rs = ps.executeQuery()) {
                        rs.next();
                        siguiente = rs.getInt(1);
                    }
                }
                if (siguiente > 999) {
                    throw new ReglaNegocioException("El departamento ya tiene el máximo de 999 cargos.");
                }
                String codigo = String.format("%03d", siguiente);
                try (PreparedStatement ps = cn.prepareStatement(
                        "INSERT INTO pecar_cargo (PEDEP_CODIGO, PECAR_CODIGO, PECAR_DESCRI) VALUES (?, ?, ?)")) {
                    ps.setString(1, departamento);
                    ps.setString(2, codigo);
                    ps.setString(3, descripcion);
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

    public void actualizar(String departamento, String codigo, String descripcion) throws SQLException {
        ConexionBD.ejecutar("UPDATE pecar_cargo SET PECAR_DESCRI = ? WHERE PEDEP_CODIGO = ? AND PECAR_CODIGO = ?",
                descripcion, departamento, codigo);
    }

    /** Ninguna otra tabla referencia a los cargos, por eso se pueden eliminar. */
    public void eliminar(String departamento, String codigo) throws SQLException, ReglaNegocioException {
        if (ConexionBD.ejecutar("DELETE FROM pecar_cargo WHERE PEDEP_CODIGO = ? AND PECAR_CODIGO = ?", departamento, codigo) == 0) {
            throw new ReglaNegocioException("El cargo no existe.");
        }
    }
}
