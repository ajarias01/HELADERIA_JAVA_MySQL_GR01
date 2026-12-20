package ec.edu.monster.modelo;

import java.util.regex.Pattern;

public final class Validaciones {

    private static final Pattern NOMBRE = Pattern.compile("^[A-Za-zÁÉÍÓÚÜÑáéíóúüñ ]{2,60}$");
    private static final Pattern EMAIL = Pattern.compile("^[\\w.+-]+@[\\w-]+(\\.[\\w-]+)*\\.[A-Za-z]{2,}$");
    private static final Pattern DESCRIPCION = Pattern.compile("^[A-Za-zÁÉÍÓÚÜÑáéíóúüñ0-9 .,'&()\\-]{2,50}$");
    private static final Pattern PRECIO = Pattern.compile("^\\d{1,4}([.,]\\d{1,2})?$");
    private static final Pattern LOGIN = Pattern.compile("^[A-Za-z0-9._-]{3,64}$");
    private static final Pattern CODIGO_PERFIL = Pattern.compile("^[A-Z0-9]{8}$");
    private static final Pattern CODIGO_DEPARTAMENTO = Pattern.compile("^[A-Z]{3}$");
    private static final Pattern CODIGO_CARGO = Pattern.compile("^[A-Z0-9]{3}$");
    private static final Pattern PASAPORTE = Pattern.compile("^[A-Za-z0-9]{5,15}$");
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

    /** RN-019 / RN-023: login de 3 a 64 caracteres (letras, números, punto, guion y guion bajo). */
    public static boolean login(String valor) {
        return valor != null && LOGIN.matcher(valor).matches();
    }

    /** Pie de firma del usuario: obligatorio, hasta 100 caracteres y sin caracteres de control. */
    public static boolean pieFirma(String valor) {
        return valor != null && valor.trim().length() >= 2 && valor.length() <= 100
                && valor.chars().noneMatch(Character::isISOControl);
    }

    /** Código de perfil: 8 caracteres entre letras mayúsculas y dígitos (ADMIN001). */
    public static boolean codigoPerfil(String valor) {
        return valor != null && CODIGO_PERFIL.matcher(valor).matches();
    }

    /** Texto libre corto (descripciones, observaciones): sin caracteres de control. */
    public static boolean textoLibre(String valor, int min, int max) {
        return valor != null && valor.trim().length() >= min && valor.length() <= max
                && valor.chars().noneMatch(c -> Character.isISOControl(c) && c != '\n' && c != '\r');
    }

    /** Código de departamento: 3 letras mayúsculas. */
    public static boolean codigoDepartamento(String valor) {
        return valor != null && CODIGO_DEPARTAMENTO.matcher(valor).matches();
    }

    /** Código de cargo: 3 caracteres entre letras mayúsculas y dígitos (001, GER). */
    public static boolean codigoCargo(String valor) {
        return valor != null && CODIGO_CARGO.matcher(valor).matches();
    }

    /** Pasaporte o identificación extranjera: 5 a 15 letras y números. */
    public static boolean pasaporte(String valor) {
        return valor != null && PASAPORTE.matcher(valor).matches();
    }

    /** Descripción de departamento o cargo: 2 a 50 caracteres (el ancho de la columna). */
    public static boolean descripcionCorta(String valor) {
        return textoLibre(valor, 2, 50);
    }
}
