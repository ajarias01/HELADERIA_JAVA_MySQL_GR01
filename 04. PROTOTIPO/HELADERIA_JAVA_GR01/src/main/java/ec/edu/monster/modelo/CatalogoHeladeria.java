package ec.edu.monster.modelo;

import java.sql.SQLException;
import java.util.List;

/** Carta de la heladería: alimenta los combobox y casillas (ERS 9.6, RN-007). */
public class CatalogoHeladeria {

    public List<Sabor> sabores() throws SQLException {
        return ConexionBD.consultar(
                "SELECT HESAB_CODIGO, HESAB_DESCRI, HESAB_PRECIO, HESAB_IMAGEN, XEEST_CODIGO "
                + "FROM hesab_sabor WHERE XEEST_CODIGO = 'A' ORDER BY HESAB_DESCRI",
                rs -> new Sabor(rs.getString(1), rs.getString(2), rs.getBigDecimal(3), rs.getString(4), rs.getString(5)));
    }

    public List<TipoCono> tiposCono() throws SQLException {
        return ConexionBD.consultar(
                "SELECT HETCO_CODIGO, HETCO_DESCRI, HETCO_PRECIO, HETCO_IMAGEN, XEEST_CODIGO "
                + "FROM hetco_tipco WHERE XEEST_CODIGO = 'A' ORDER BY HETCO_DESCRI",
                rs -> new TipoCono(rs.getString(1), rs.getString(2), rs.getBigDecimal(3), rs.getString(4), rs.getString(5)));
    }

    public List<Complemento> complementos() throws SQLException {
        return ConexionBD.consultar(
                "SELECT HECOM_CODIGO, HECOM_DESCRI, HECOM_PRECIO, HECOM_IMAGEN, XEEST_CODIGO "
                + "FROM hecom_compl WHERE XEEST_CODIGO = 'A' ORDER BY HECOM_DESCRI",
                rs -> new Complemento(rs.getString(1), rs.getString(2), rs.getBigDecimal(3), rs.getString(4), rs.getString(5)));
    }

    public List<Opcion> estados() throws SQLException {
        return ConexionBD.consultar("SELECT XEEST_CODIGO, XEEST_DESCRI FROM xeest_estad ORDER BY XEEST_DESCRI",
                rs -> new Opcion(rs.getString(1), rs.getString(2)));
    }

    /** RF-REP-003: solo productos activos, agrupados en sabores, conos y complementos. */
    public List<java.util.Map<String, ?>> datosCarta() throws SQLException {
        return ConexionBD.consultar(
                "SELECT 1 AS orden, 'Sabores de helado' AS seccion, HESAB_CODIGO, HESAB_DESCRI, HESAB_PRECIO "
                + "FROM hesab_sabor WHERE XEEST_CODIGO = 'A' "
                + "UNION ALL SELECT 2, 'Tipos de cono', HETCO_CODIGO, HETCO_DESCRI, HETCO_PRECIO "
                + "FROM hetco_tipco WHERE XEEST_CODIGO = 'A' "
                + "UNION ALL SELECT 3, 'Complementos', HECOM_CODIGO, HECOM_DESCRI, HECOM_PRECIO "
                + "FROM hecom_compl WHERE XEEST_CODIGO = 'A' "
                + "ORDER BY 1, 4",
                rs -> {
                    java.util.Map<String, Object> f = new java.util.LinkedHashMap<>();
                    f.put("seccion", rs.getString(2));
                    f.put("codigo", rs.getString(3));
                    f.put("descripcion", rs.getString(4));
                    f.put("precio", rs.getBigDecimal(5));
                    return (java.util.Map<String, ?>) f;
                });
    }
}
