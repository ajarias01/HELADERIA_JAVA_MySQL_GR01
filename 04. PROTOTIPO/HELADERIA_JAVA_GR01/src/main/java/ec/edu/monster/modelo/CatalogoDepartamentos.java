package ec.edu.monster.modelo;

import java.sql.SQLException;
import java.util.List;
import java.util.Optional;

/** CU-06 Gestionar departamentos (ECUD-06.1) sobre PEDEP_DEPAR. */
public class CatalogoDepartamentos {

    private static final String SELECT = "SELECT d.PEDEP_CODIGO, d.PEDEP_DESCRIP, "
            + "(SELECT COUNT(*) FROM pecar_cargo c WHERE c.PEDEP_CODIGO = d.PEDEP_CODIGO) FROM pedep_depar d ";

    private static Departamento mapear(java.sql.ResultSet rs) throws SQLException {
        return new Departamento(rs.getString(1), rs.getString(2), rs.getInt(3));
    }

    public List<Departamento> listar(String filtro) throws SQLException {
        if (filtro == null || filtro.isBlank()) {
            return ConexionBD.consultar(SELECT + "ORDER BY d.PEDEP_DESCRIP", CatalogoDepartamentos::mapear);
        }
        String patron = "%" + filtro.trim() + "%";
        return ConexionBD.consultar(SELECT + "WHERE d.PEDEP_CODIGO LIKE ? OR d.PEDEP_DESCRIP LIKE ? ORDER BY d.PEDEP_DESCRIP",
                CatalogoDepartamentos::mapear, patron, patron);
    }

    public Optional<Departamento> buscar(String codigo) throws SQLException {
        return ConexionBD.consultar(SELECT + "WHERE d.PEDEP_CODIGO = ?", CatalogoDepartamentos::mapear, codigo)
                .stream().findFirst();
    }

    /**
     * Registra el departamento y devuelve el código de 3 letras que el sistema le asigna a partir de su
     * nombre («Producción» -> PRO). No se pide al usuario.
     */
    public String crear(String descripcion) throws SQLException, ReglaNegocioException {
        if (ConexionBD.consultar("SELECT 1 FROM pedep_depar WHERE LOWER(PEDEP_DESCRIP) = LOWER(?)", rs -> 1, descripcion).size() > 0) {
            throw new ReglaNegocioException("Ya existe un departamento llamado «" + descripcion + "».");
        }
        java.util.Set<String> usados = new java.util.HashSet<>(
                ConexionBD.consultar("SELECT PEDEP_CODIGO FROM pedep_depar", rs -> rs.getString(1)));
        String codigo = GeneradorCredenciales.codigoDepartamento(descripcion, usados::contains);
        ConexionBD.ejecutar("INSERT INTO pedep_depar (PEDEP_CODIGO, PEDEP_DESCRIP) VALUES (?, ?)", codigo, descripcion);
        return codigo;
    }

    public void actualizar(String codigo, String descripcion) throws SQLException {
        ConexionBD.ejecutar("UPDATE pedep_depar SET PEDEP_DESCRIP = ? WHERE PEDEP_CODIGO = ?", descripcion, codigo);
    }

    /** RF-PER-001: no se elimina un departamento con cargos asociados. */
    public void eliminar(String codigo) throws SQLException, ReglaNegocioException {
        Departamento d = buscar(codigo).orElseThrow(() -> new ReglaNegocioException("El departamento no existe."));
        if (d.cargos() > 0) {
            throw new ReglaNegocioException("El departamento «" + d.descripcion() + "» tiene " + d.cargos()
                    + " cargo(s) asociado(s): elimínelos primero.");
        }
        ConexionBD.ejecutar("DELETE FROM pedep_depar WHERE PEDEP_CODIGO = ?", codigo);
    }
}
