package ec.edu.monster.modelo;

import java.util.regex.Pattern;

public final class Validaciones {

    private static final Pattern NOMBRE = Pattern.compile("^[A-Za-zÁÉÍÓÚÜÑáéíóúüñ ]{2,60}$");
    private static final Pattern EMAIL = Pattern.compile("^[\\w.+-]+@[\\w-]+(\\.[\\w-]+)*\\.[A-Za-z]{2,}$");
    private static final Pattern DESCRIPCION = Pattern.compile("^[A-Za-zÁÉÍÓÚÜÑáéíóúüñ0-9 .,'&()\\-]{2,50}$");
    private static final Pattern PRECIO = Pattern.compile("^\\d{1,4}([.,]\\d{1,2})?$");
    private static final Pattern CODIGO_CARTA = Pattern.compile("^[A-Z]{3}$");

    private Validaciones() {
    }

    /** RN-001: 10 dígitos, provincia 01-24 y dígito verificador módulo 10. */
    public static boolean cedula(String cedula) {
        if (cedula == null || !cedula.matches("\\d{10}")) {
            return false;
        }
        int provincia = Integer.parseInt(cedula.substring(0, 2));
        if (provincia < 1 || provincia > 24) {
            return false;
        }
        int suma = 0;
        for (int i = 0; i < 9; i++) {
            int d = (cedula.charAt(i) - '0') * (i % 2 == 0 ? 2 : 1);
            suma += d > 9 ? d - 9 : d;
        }
        int verificador = (10 - suma % 10) % 10;
        return verificador == cedula.charAt(9) - '0';
    }

    /** RN-002 */
    public static boolean nombre(String valor) {
        return valor != null && NOMBRE.matcher(valor.trim()).matches() && !valor.isBlank();
    }

    /** RN-003 */
    public static boolean email(String valor) {
        return valor != null && valor.length() <= 100 && EMAIL.matcher(valor.trim()).matches();
    }

    /** RN-014 */
    public static boolean codigoCarta(String valor) {
        return valor != null && CODIGO_CARTA.matcher(valor).matches();
    }

    /** RN-023 */
    public static boolean clave(String valor) {
        return valor != null && valor.length() >= 8 && valor.length() <= 64;
    }

    /** RN-004: solo JPG, JPEG o PNG. Devuelve la extensión normalizada o null. */
    public static String extensionFoto(String nombreArchivo) {
        if (nombreArchivo == null) {
            return null;
        }
        String n = nombreArchivo.toLowerCase();
        if (n.endsWith(".jpg") || n.endsWith(".jpeg")) {
            return ".jpg";
        }
        if (n.endsWith(".png")) {
            return ".png";
        }
        return null;
    }

    public static String limpiar(String valor) {
        return valor == null ? "" : valor.trim().replaceAll("\\s+", " ");
    }

    /** RN-012 y esquema DECIMAL(6,2): mayor que 0, máximo 2 decimales y hasta 9999,99. null si no es válido. */
    public static java.math.BigDecimal precio(String texto) {
        if (texto == null) {
            return null;
        }
        String t = texto.trim();
        if (!PRECIO.matcher(t).matches()) {
            return null;
        }
        java.math.BigDecimal v = new java.math.BigDecimal(t.replace(',', '.'));
        return v.signum() > 0 ? v.setScale(2) : null;
    }

    /** Descripción de un producto de la carta: 2 a 50 caracteres. */
    public static boolean descripcionProducto(String valor) {
        return valor != null && DESCRIPCION.matcher(valor.trim()).matches();
    }
}
