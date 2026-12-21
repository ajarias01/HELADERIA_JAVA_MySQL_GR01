package ec.edu.monster.modelo;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;

/** CU-01 Ingresar al sistema (DS_ECUD_01). */
public class AutenticacionBD {

    public enum Resultado { CORRECTO, CLAVE_TEMPORAL, INCORRECTO, BLOQUEADO, INACTIVO }

    /** RN-021: 5 intentos fallidos bloquean la cuenta. */
    public static final int MAX_INTENTOS = 5;

    /** Contador de intentos fallidos por login (vive mientras el servidor esté levantado). */
    private static final Map<String, Integer> INTENTOS = new ConcurrentHashMap<>();

    /** Salt fijo solo para gastar el mismo tiempo cuando el login no existe. */
    private static final String SALT_FICTICIO = "00000000000000000000000000000000";

    /** Rutas de las opciones ya construidas en el prototipo. Las demás aparecen como «próximamente». */
    private static final Map<String, String> RUTAS = Map.ofEntries(
            Map.entry("2B1", "clientes"),
            Map.entry("2P1", "pedidos?nuevo"),
            Map.entry("2P2", "pedidos"),
            Map.entry("3P1", "clave"),
            Map.entry("4B1", "sabores"),
            Map.entry("4B2", "conos"),
            Map.entry("4B3", "complementos"),
            Map.entry("2R1", "reporte?tipo=pedidos"),
            Map.entry("2R2", "reporte?tipo=ventas"),
            Map.entry("4R1", "reporte?tipo=carta"),
            Map.entry("3B2", "usuarios"),
            Map.entry("3B3", "perfiles"),
            Map.entry("3B4", "opciones"),
            Map.entry("3P2", "asignacion"),
            Map.entry("3P3", "perfiles?opciones"),
            Map.entry("1B1", "departamentos"),
            Map.entry("1B2", "cargos"),
            Map.entry("1B3", "persona"),
            Map.entry("1P1", "construccion?op=1P1"),
            Map.entry("1R1", "construccion?op=1R1"),
            Map.entry("3R1", "construccion?op=3R1"),
            Map.entry("4P1", "construccion?op=4P1"));

    /** Opciones cuya pantalla es todavía la plantilla genérica «en construcción». */
    public static final Set<String> EN_CONSTRUCCION = Set.of("1P1", "1R1", "3R1", "4P1");

    /** ¿La opción tiene su pantalla terminada? */
    public static boolean implementada(String opcion) {
        return RUTAS.containsKey(opcion) && !EN_CONSTRUCCION.contains(opcion);
    }

    /** RN-018: solo ADMIN001 accede a estas opciones, aunque otro perfil las tenga asignadas en la base. */
    private static final Set<String> SOLO_ADMINISTRADOR = Set.of("3B2", "3P2");

    /** Ruta de la opción, o null si todavía no está construida. */
    public static String rutaDe(String opcion) {
        return RUTAS.get(opcion);
    }

    /** Olvida los intentos fallidos acumulados (al reactivar o restablecer la clave de un usuario). */
    public static void reiniciarIntentos(String login) {
        INTENTOS.remove(login);
    }

    public Resultado autenticar(String login, String clave) throws SQLException {
        String sql = "SELECT XEUSU_PASWD, XEUSU_SALT, XEEST_CODIGO, XEUSU_FECCRE, XEUSU_FECMOD "
                + "FROM xeusu_usuar WHERE XEUSU_LOGIN = ?";
        try (Connection cn = ConexionBD.obtener(); PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setString(1, login);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    Seguridad.derivar(clave, SALT_FICTICIO);
                    return Resultado.INCORRECTO;
                }
                String hash = rs.getString("XEUSU_PASWD");
                String salt = rs.getString("XEUSU_SALT");
                String estado = rs.getString("XEEST_CODIGO");
                LocalDateTime creado = rs.getObject("XEUSU_FECCRE", LocalDateTime.class);
                LocalDateTime modificado = rs.getObject("XEUSU_FECMOD", LocalDateTime.class);

                if (!Seguridad.coincide(clave, salt, hash)) {
                    if ("A".equals(estado)) {
                        int n = INTENTOS.merge(login, 1, Integer::sum);
                        if (n >= MAX_INTENTOS) {
                            bloquear(cn, login);
                            INTENTOS.remove(login);
                            return Resultado.BLOQUEADO;
                        }
                    }
                    return Resultado.INCORRECTO;
                }
                INTENTOS.remove(login);
                if ("B".equals(estado)) {
                    return Resultado.BLOQUEADO;
                }
                if (!"A".equals(estado)) {
                    return Resultado.INACTIVO;
                }
                // RN-022: la clave es temporal mientras FECMOD <= FECCRE
                return modificado.isAfter(creado) ? Resultado.CORRECTO : Resultado.CLAVE_TEMPORAL;
            }
        }
    }

    public int intentosRestantes(String login) {
        return MAX_INTENTOS - INTENTOS.getOrDefault(login, 0);
    }

    private void bloquear(Connection cn, String login) throws SQLException {
        try (PreparedStatement ps = cn.prepareStatement(
                "UPDATE xeusu_usuar SET XEEST_CODIGO = 'B' WHERE XEUSU_LOGIN = ?")) {
            ps.setString(1, login);
            ps.executeUpdate();
        }
    }

    /** Arma los datos de sesión: nombre de la persona, si es administrador y su menú. */
    public SesionAcceso cargarSesion(String login) throws SQLException {
        String nombre = ConexionBD.consultar(
                "SELECT p.PEPER_NOMBRE, p.PEPER_APELLI FROM xeusu_usuar u "
                + "JOIN peper_perso p ON p.PEPER_CODIGO = u.PEPER_CODIGO WHERE u.XEUSU_LOGIN = ?",
                rs -> rs.getString(1) + " " + rs.getString(2), login)
                .stream().findFirst().orElse(login);

        // RN-018: perfil ADMIN001 vigente (FECRET nulo)
        boolean admin = !ConexionBD.consultar(
                "SELECT 1 FROM xeusu_usuar u JOIN xeuxp_usupe a ON a.XEUSU_PASWD = u.XEUSU_PASWD "
                + "WHERE u.XEUSU_LOGIN = ? AND a.XEPER_CODIGO = 'ADMIN001' AND a.XEUXP_FECRET IS NULL",
                rs -> 1, login).isEmpty();

        // Opciones vigentes de todos los perfiles vigentes del usuario, agrupadas por subsistema
        String sql = "SELECT DISTINCT s.XESIS_CODIGO, s.XESIS_DESCRI, o.XEOPC_CODIGO, o.XEOPC_DESCRI "
                + "FROM xeusu_usuar u "
                + "JOIN xeuxp_usupe a ON a.XEUSU_PASWD = u.XEUSU_PASWD AND a.XEUXP_FECRET IS NULL "
                + "JOIN xeoxp_opcpe x ON x.XEPER_CODIGO = a.XEPER_CODIGO AND x.XEOXP_FECRET IS NULL "
                + "JOIN xeopc_opcio o ON o.XEOPC_CODIGO = x.XEOPC_CODIGO "
                + "JOIN xesis_siste s ON s.XESIS_CODIGO = o.XESIS_CODIGO "
                + "WHERE u.XEUSU_LOGIN = ? "
                + "ORDER BY s.XESIS_CODIGO, FIELD(SUBSTRING(o.XEOPC_CODIGO, 2, 1), 'B', 'P', 'R'), o.XEOPC_CODIGO";
        Set<String> opciones = new LinkedHashSet<>();
        Map<String, List<ItemMenu>> menu = new LinkedHashMap<>();
        // Todos los subsistemas, como en SIGH: los que quedan sin opciones se muestran bloqueados (🔒)
        for (String sistema : ConexionBD.consultar(
                "SELECT XESIS_DESCRI FROM xesis_siste ORDER BY XESIS_CODIGO", rs -> rs.getString(1))) {
            menu.put(sistema, new ArrayList<>());
        }
        for (String[] f : ConexionBD.consultar(sql,
                rs -> new String[]{rs.getString(2), rs.getString(3), rs.getString(4)}, login)) {
            if (!admin && SOLO_ADMINISTRADOR.contains(f[1])) {
                continue;
            }
            opciones.add(f[1]);
            menu.computeIfAbsent(f[0], k -> new ArrayList<>())
                    .add(new ItemMenu(f[1], f[2], RUTAS.get(f[1]), Categoria.de(f[1]).descripcion(),
                            EN_CONSTRUCCION.contains(f[1])));
        }
        return new SesionAcceso(login, nombre, admin, Set.copyOf(opciones), menu);
    }

    /**
     * Vuelve a leer del servidor lo que puede haber cambiado mientras el usuario trabaja
     * (estado de la cuenta, perfiles y opciones).
     *
     * @return la sesión actualizada, o null si la cuenta ya no está activa
     */
    public SesionAcceso refrescar(String login) throws SQLException {
        List<String> estado = ConexionBD.consultar("SELECT XEEST_CODIGO FROM xeusu_usuar WHERE XEUSU_LOGIN = ?",
                rs -> rs.getString(1), login);
        if (estado.isEmpty() || !"A".equals(estado.get(0))) {
            return null;
        }
        return cargarSesion(login);
    }

    /** Marca de la última modificación de la clave: si cambia, las sesiones abiertas dejan de ser válidas. */
    public LocalDateTime versionClave(String login) throws SQLException {
        return ConexionBD.consultar("SELECT XEUSU_FECMOD FROM xeusu_usuar WHERE XEUSU_LOGIN = ?",
                rs -> rs.getObject(1, LocalDateTime.class), login).stream().findFirst().orElse(null);
    }
}
