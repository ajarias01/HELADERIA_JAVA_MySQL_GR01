package ec.edu.monster.modelo;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public final class ConexionBD {

    /** Convierte una fila del ResultSet en un objeto del modelo. */
    @FunctionalInterface
    public interface Fila<T> {
        T mapear(ResultSet rs) throws SQLException;
    }

    static {
        try {
            // En GlassFish el driver vive en WEB-INF/lib y hay que registrarlo explícitamente
            Class.forName("org.mariadb.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new ExceptionInInitializerError("No se encontró mariadb-java-client en el classpath");
        }
    }

    private ConexionBD() {
    }

    public static Connection obtener() throws SQLException {
        return DriverManager.getConnection(
                Configuracion.valor("db.url", "jdbc:mariadb://localhost:3306/heladeria_gr01"),
                Configuracion.valor("db.usuario", "root"),
                Configuracion.valor("db.clave", ""));
    }

    /** Ejecuta un SELECT con parámetros y devuelve la lista mapeada. */
    public static <T> List<T> consultar(String sql, Fila<T> fila, Object... parametros) throws SQLException {
        try (Connection cn = obtener(); PreparedStatement ps = cn.prepareStatement(sql)) {
            for (int i = 0; i < parametros.length; i++) {
                ps.setObject(i + 1, parametros[i]);
            }
            List<T> lista = new ArrayList<>();
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lista.add(fila.mapear(rs));
                }
            }
            return lista;
        }
    }

    /** Ejecuta un INSERT / UPDATE con parámetros y devuelve las filas afectadas. */
    public static int ejecutar(String sql, Object... parametros) throws SQLException {
        try (Connection cn = obtener(); PreparedStatement ps = cn.prepareStatement(sql)) {
            for (int i = 0; i < parametros.length; i++) {
                ps.setObject(i + 1, parametros[i]);
            }
            return ps.executeUpdate();
        }
    }
}

