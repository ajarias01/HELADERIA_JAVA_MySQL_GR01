package ec.edu.monster.modelo;

import java.io.IOException;
import java.io.InputStream;
import java.math.BigDecimal;
import java.nio.file.Path;
import java.util.Properties;

public final class Configuracion {

    private static final Properties PROPS = new Properties();

    static {
        try (InputStream in = Configuracion.class.getResourceAsStream("/config.properties")) {
            if (in != null) {
                PROPS.load(in);
            }
        } catch (IOException e) {
            throw new ExceptionInInitializerError("No se pudo leer config.properties: " + e.getMessage());
        }
    }

    private Configuracion() {
    }

    public static String valor(String clave, String porDefecto) {
        String v = PROPS.getProperty(clave);
        return (v == null || v.isBlank()) ? porDefecto : v.trim();
    }

    /** Tarifa de IVA (0.15 = 15 %). */
    public static BigDecimal iva() {
        return new BigDecimal(valor("iva", "0.15"));
    }

    /** Carpeta física donde se guardan las fotos de clientes. */
    public static Path carpetaFotos() {
        String ruta = valor("fotos.ruta", null);
        return ruta != null ? Path.of(ruta)
                : Path.of(System.getProperty("user.home"), "heladeria_gr01", "fotos");
    }

    /** Carpeta donde se guardan las imágenes de la carta subidas desde el sistema. */
    public static Path carpetaCarta() {
        String ruta = valor("carta.ruta", null);
        return ruta != null ? Path.of(ruta)
                : Path.of(System.getProperty("user.home"), "heladeria_gr01", "carta");
    }
}
