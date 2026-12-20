package ec.edu.monster.modelo;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;

/** CU-03 Gestionar perfiles y opciones (ECUD-03.1) sobre XEPER_PERFI, XEOPC_OPCIO y XEOXP_OPCPE. */
public class CatalogoPerfiles {

    /** El administrador no puede quedarse sin acceso a la administración de seguridad (RN-018). */
    public static final Set<String> OPCIONES_OBLIGATORIAS_ADMIN = Set.of("3B2", "3B3", "3P2", "3P3");

    private static final String SELECT_PERFIL =
            "SELECT f.XEPER_CODIGO, f.XEPER_DESCRI, f.XEPER_OBSER, "
            + "(SELECT COUNT(*) FROM xeuxp_usupe a WHERE a.XEPER_CODIGO = f.XEPER_CODIGO AND a.XEUXP_FECRET IS NULL), "
            + "(SELECT COUNT(*) FROM xeoxp_opcpe o WHERE o.XEPER_CODIGO = f.XEPER_CODIGO AND o.XEOXP_FECRET IS NULL), "
            + "(EXISTS(SELECT 1 FROM xeuxp_usupe a WHERE a.XEPER_CODIGO = f.XEPER_CODIGO) "
            + "OR EXISTS(SELECT 1 FROM xeoxp_opcpe o WHERE o.XEPER_CODIGO = f.XEPER_CODIGO)) "
            + "FROM xeper_perfi f ";

    private static Perfil mapear(ResultSet rs) throws SQLException {
        return new Perfil(rs.getString(1), rs.getString(2), rs.getString(3), rs.getInt(4), rs.getInt(5), rs.getBoolean(6));
    }

    public List<Perfil> listar(String filtro) throws SQLException {
        if (filtro == null || filtro.isBlank()) {
            return ConexionBD.consultar(SELECT_PERFIL + "ORDER BY f.XEPER_CODIGO", CatalogoPerfiles::mapear);
        }
        String patron = "%" + filtro.trim() + "%";
        return ConexionBD.consultar(SELECT_PERFIL + "WHERE f.XEPER_CODIGO LIKE ? OR f.XEPER_DESCRI LIKE ? ORDER BY f.XEPER_CODIGO",
                CatalogoPerfiles::mapear, patron, patron);
    }

    public Optional<Perfil> buscar(String codigo) throws SQLException {
        return ConexionBD.consultar(SELECT_PERFIL + "WHERE f.XEPER_CODIGO = ?", CatalogoPerfiles::mapear, codigo)
                .stream().findFirst();
    }

    public void crear(String codigo, String descripcion, String observacion) throws SQLException, ReglaNegocioException {
        if (buscar(codigo).isPresent()) {
            throw new ReglaNegocioException("El código de perfil " + codigo + " ya existe.");
        }
        ConexionBD.ejecutar("INSERT INTO xeper_perfi (XEPER_CODIGO, XEPER_DESCRI, XEPER_OBSER) VALUES (?, ?, ?)",
                codigo, descripcion, observacion.isBlank() ? null : observacion);
    }

    public void actualizar(String codigo, String descripcion, String observacion) throws SQLException {
        ConexionBD.ejecutar("UPDATE xeper_perfi SET XEPER_DESCRI = ?, XEPER_OBSER = ? WHERE XEPER_CODIGO = ?",
                descripcion, observacion.isBlank() ? null : observacion, codigo);
    }

    /** Solo se elimina un perfil que nunca tuvo usuarios ni opciones; el historial no se borra. */
    public void eliminar(String codigo) throws SQLException, ReglaNegocioException {
        Perfil p = buscar(codigo).orElseThrow(() -> new ReglaNegocioException("El perfil no existe."));
        if (p.conHistorial()) {
            throw new ReglaNegocioException("El perfil " + codigo + " tiene usuarios u opciones asignadas (o las tuvo) y no se puede eliminar.");
        }
        ConexionBD.ejecutar("DELETE FROM xeper_perfi WHERE XEPER_CODIGO = ?", codigo);
    }

    // ------------------------------------------------------------------ opciones del perfil

    /** Todas las opciones del sistema con su subsistema, para mostrarlas agrupadas. */
    public List<OpcionSistema> catalogoOpciones() throws SQLException {
        return ConexionBD.consultar(
                "SELECT s.XESIS_CODIGO, s.XESIS_DESCRI, o.XEOPC_CODIGO, o.XEOPC_DESCRI, "
                + "COALESCE((SELECT GROUP_CONCAT(DISTINCT x.XEPER_CODIGO ORDER BY x.XEPER_CODIGO SEPARATOR ', ') "
                + "FROM xeoxp_opcpe x WHERE x.XEOPC_CODIGO = o.XEOPC_CODIGO AND x.XEOXP_FECRET IS NULL), 'Ninguno') "
                + "FROM xeopc_opcio o JOIN xesis_siste s ON s.XESIS_CODIGO = o.XESIS_CODIGO "
                + "ORDER BY s.XESIS_CODIGO, FIELD(SUBSTRING(o.XEOPC_CODIGO, 2, 1), 'B', 'R', 'P'), o.XEOPC_CODIGO",
                rs -> new OpcionSistema(rs.getString(1), rs.getString(2), rs.getString(3), rs.getString(4),
                        Categoria.de(rs.getString(3)).descripcion(), rs.getString(5),
                        AutenticacionBD.implementada(rs.getString(3))));
    }

    /**
     * Organiza las opciones como un árbol de tres niveles: subsistema -> sección (tablas básicas, reportes,
     * procesos) -> opciones. Respeta el orden en que llegan.
     */
    public static Map<String, Map<String, List<OpcionSistema>>> agrupar(List<OpcionSistema> opciones) {
        Map<String, Map<String, List<OpcionSistema>>> arbol = new LinkedHashMap<>();
        for (OpcionSistema o : opciones) {
            arbol.computeIfAbsent(o.sistemaDescripcion(), k -> new LinkedHashMap<>())
                    .computeIfAbsent(o.categoria(), k -> new ArrayList<>()).add(o);
        }
        return arbol;
    }

    /** Códigos de las opciones vigentes del perfil (FECRET nulo). */
    public Set<String> opcionesVigentes(String perfil) throws SQLException {
        return new HashSet<>(ConexionBD.consultar(
                "SELECT XEOPC_CODIGO FROM xeoxp_opcpe WHERE XEPER_CODIGO = ? AND XEOXP_FECRET IS NULL",
                rs -> rs.getString(1), perfil));
    }

    /**
     * Deja vigentes exactamente las opciones marcadas: asigna con la fecha de hoy las nuevas y retira
     * con la fecha de hoy las desmarcadas (RF-SEG-003). Todo en una transacción.
     */
    public void asignarOpciones(String perfil, Set<String> marcadas) throws SQLException, ReglaNegocioException {
        Perfil p = buscar(perfil).orElseThrow(() -> new ReglaNegocioException("El perfil no existe."));
        Set<String> deseadas = new HashSet<>(marcadas);
        if ("ADMIN001".equals(p.codigo())) {
            deseadas.addAll(OPCIONES_OBLIGATORIAS_ADMIN);
        }
        Set<String> validas = new HashSet<>();
        for (OpcionSistema o : catalogoOpciones()) {
            validas.add(o.codigo());
        }
        if (!validas.containsAll(deseadas)) {
            throw new ReglaNegocioException("Alguna de las opciones seleccionadas no existe.");
        }
        try (Connection cn = ConexionBD.obtener()) {
            cn.setAutoCommit(false);
            try {
                Set<String> vigentes = new HashSet<>();
                try (PreparedStatement ps = cn.prepareStatement(
                        "SELECT XEOPC_CODIGO FROM xeoxp_opcpe WHERE XEPER_CODIGO = ? AND XEOXP_FECRET IS NULL FOR UPDATE")) {
                    ps.setString(1, perfil);
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            vigentes.add(rs.getString(1));
                        }
                    }
                }
                try (PreparedStatement alta = cn.prepareStatement(
                        "INSERT INTO xeoxp_opcpe (XEOPC_CODIGO, XEPER_CODIGO, XEOXP_FECASI, XEOXP_FECRET) "
                        + "VALUES (?, ?, CURDATE(), NULL) ON DUPLICATE KEY UPDATE XEOXP_FECRET = NULL");
                        PreparedStatement baja = cn.prepareStatement(
                        "UPDATE xeoxp_opcpe SET XEOXP_FECRET = CURDATE() "
                        + "WHERE XEOPC_CODIGO = ? AND XEPER_CODIGO = ? AND XEOXP_FECRET IS NULL")) {
                    for (String o : deseadas) {
                        if (!vigentes.contains(o)) {
                            alta.setString(1, o);
                            alta.setString(2, perfil);
                            alta.executeUpdate();
                        }
                    }
                    for (String o : vigentes) {
                        if (!deseadas.contains(o)) {
                            baja.setString(1, o);
                            baja.setString(2, perfil);
                            baja.executeUpdate();
                        }
                    }
                }
                cn.commit();
            } catch (SQLException | RuntimeException e) {
                cn.rollback();
                throw e;
            }
        }
    }
}
