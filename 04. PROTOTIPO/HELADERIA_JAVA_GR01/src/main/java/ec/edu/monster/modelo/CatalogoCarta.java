package ec.edu.monster.modelo;

import java.sql.SQLException;
import java.util.List;
import java.util.Optional;

/**
 * CU-09, CU-10 y CU-11: mantenimiento de HESAB_SABOR, HETCO_TIPCO y HECOM_COMPL.
 * Los nombres de tabla y columna salen del enum TipoCarta (constantes), nunca del usuario.
 */
public class CatalogoCarta {

    private static Producto mapear(java.sql.ResultSet rs) throws SQLException {
        return new Producto(rs.getString(1), rs.getString(2), rs.getBigDecimal(3), rs.getString(4), rs.getString(5));
    }

    private static String columnas(TipoCarta t) {
        String p = t.prefijo();
        return "SELECT " + p + "_CODIGO, " + p + "_DESCRI, " + p + "_PRECIO, " + p + "_IMAGEN, XEEST_CODIGO FROM " + t.tabla() + " ";
    }

    /** Todos los registros (activos e inactivos), con filtro opcional por código o descripción. */
    public List<Producto> listar(TipoCarta t, String filtro) throws SQLException {
        String p = t.prefijo();
        if (filtro == null || filtro.isBlank()) {
            return ConexionBD.consultar(columnas(t) + "ORDER BY " + p + "_DESCRI", CatalogoCarta::mapear);
        }
        String patron = "%" + filtro.trim() + "%";
        return ConexionBD.consultar(columnas(t) + "WHERE " + p + "_CODIGO LIKE ? OR " + p + "_DESCRI LIKE ? ORDER BY " + p + "_DESCRI",
                CatalogoCarta::mapear, patron, patron);
    }

    public Optional<Producto> buscar(TipoCarta t, String codigo) throws SQLException {
        return ConexionBD.consultar(columnas(t) + "WHERE " + t.prefijo() + "_CODIGO = ?", CatalogoCarta::mapear, codigo)
                .stream().findFirst();
    }

    /** RN-014: el código es único. */
    public void crear(TipoCarta t, Producto pr) throws SQLException, ReglaNegocioException {
        if (buscar(t, pr.codigo()).isPresent()) {
            throw new ReglaNegocioException("El código " + pr.codigo() + " ya existe en " + t.plural().toLowerCase() + ".");
        }
        String p = t.prefijo();
        ConexionBD.ejecutar("INSERT INTO " + t.tabla() + " (" + p + "_CODIGO, " + p + "_DESCRI, " + p + "_PRECIO, " + p
                + "_IMAGEN, XEEST_CODIGO) VALUES (?, ?, ?, ?, ?)",
                pr.codigo(), pr.descripcion(), pr.precio(), pr.imagen(), pr.estado());
    }

    /**
     * El código no cambia. RN-009: modificar el precio no altera pedidos ya registrados,
     * porque cada pedido guarda el precio cobrado en su momento.
     */
    public void actualizar(TipoCarta t, Producto pr) throws SQLException {
        String p = t.prefijo();
        ConexionBD.ejecutar("UPDATE " + t.tabla() + " SET " + p + "_DESCRI = ?, " + p + "_PRECIO = ?, " + p
                + "_IMAGEN = ?, XEEST_CODIGO = ? WHERE " + p + "_CODIGO = ?",
                pr.descripcion(), pr.precio(), pr.imagen(), pr.estado(), pr.codigo());
    }

    /** RN-013: los productos no se eliminan, se inactivan. */
    public boolean cambiarEstado(TipoCarta t, String codigo, String estado) throws SQLException {
        if (!"A".equals(estado) && !"I".equals(estado)) {
            throw new IllegalArgumentException("Estado no válido");
        }
        return ConexionBD.ejecutar("UPDATE " + t.tabla() + " SET XEEST_CODIGO = ? WHERE " + t.prefijo() + "_CODIGO = ?",
                estado, codigo) == 1;
    }
}
