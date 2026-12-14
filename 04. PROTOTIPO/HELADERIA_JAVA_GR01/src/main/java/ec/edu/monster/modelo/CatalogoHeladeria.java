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
}
