package ec.edu.monster.modelo;

import java.sql.SQLException;
import java.util.List;
import java.util.Optional;

public class CatalogoClientes {

    private static final String COLUMNAS = "SELECT VECLI_CEDULA, VECLI_NOMBRE, VECLI_APELLI, VECLI_EMAIL, VECLI_FOTO, XEEST_CODIGO FROM vecli_clien ";

    private static Cliente mapear(java.sql.ResultSet rs) throws SQLException {
        return new Cliente(rs.getString(1), rs.getString(2), rs.getString(3), rs.getString(4), rs.getString(5), rs.getString(6));
    }

    public Optional<Cliente> buscar(String cedula) throws SQLException {
        return ConexionBD.consultar(COLUMNAS + "WHERE VECLI_CEDULA = ?", CatalogoClientes::mapear, cedula)
                .stream().findFirst();
    }

    public List<Cliente> buscarPorApellido(String texto) throws SQLException {
        return ConexionBD.consultar(COLUMNAS + "WHERE VECLI_APELLI LIKE ? OR VECLI_NOMBRE LIKE ? "
                + "ORDER BY VECLI_APELLI, VECLI_NOMBRE LIMIT 50",
                CatalogoClientes::mapear, "%" + texto + "%", "%" + texto + "%");
    }

    /** RN-015: un cliente se registra una sola vez por cédula. */
    public void registrar(Cliente c) throws SQLException, ReglaNegocioException {
        if (buscar(c.cedula()).isPresent()) {
            throw new ReglaNegocioException("Ya existe un cliente con la cédula " + c.cedula() + ".");
        }
        ConexionBD.ejecutar("INSERT INTO vecli_clien (VECLI_CEDULA, VECLI_NOMBRE, VECLI_APELLI, VECLI_EMAIL, VECLI_FOTO, XEEST_CODIGO) "
                + "VALUES (?, ?, ?, ?, ?, 'A')", c.cedula(), c.nombres(), c.apellidos(), c.email(), c.foto());
    }

    /** La cédula no se modifica una vez registrada (RF-CLI-002). */
    public void actualizar(Cliente c) throws SQLException {
        ConexionBD.ejecutar("UPDATE vecli_clien SET VECLI_NOMBRE = ?, VECLI_APELLI = ?, VECLI_EMAIL = ?, VECLI_FOTO = ? "
                + "WHERE VECLI_CEDULA = ?", c.nombres(), c.apellidos(), c.email(), c.foto(), c.cedula());
    }

    /** Inactivar o reactivar (ECUD-12): el registro nunca se borra. estado = "A" o "I". */
    public boolean cambiarEstado(String cedula, String estado) throws SQLException {
        if (!"A".equals(estado) && !"I".equals(estado)) {
            throw new IllegalArgumentException("Estado no válido");
        }
        return ConexionBD.ejecutar("UPDATE vecli_clien SET XEEST_CODIGO = ? WHERE VECLI_CEDULA = ?", estado, cedula) == 1;
    }
}
