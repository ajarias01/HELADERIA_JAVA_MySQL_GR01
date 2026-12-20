package ec.edu.monster.modelo;

/**
 * Las tres secciones en que se divide cada subsistema. Se deducen del código de la opción:
 * la segunda letra es B (tablas básicas), R (reportes) o P (procesos); por ejemplo 2B1, 4R1, 3P2.
 */
public enum Categoria {

    BASICAS('B', "Administración de tablas básicas"),
    REPORTES('R', "Reportes"),
    PROCESOS('P', "Procesos");

    private final char letra;
    private final String descripcion;

    Categoria(char letra, String descripcion) {
        this.letra = letra;
        this.descripcion = descripcion;
    }

    public char letra() { return letra; }
    public String descripcion() { return descripcion; }

    /** Categoría de una opción a partir de su código (1B1, 2P1, 4R1...). */
    public static Categoria de(String codigoOpcion) {
        char l = codigoOpcion != null && codigoOpcion.length() > 1 ? codigoOpcion.charAt(1) : 'B';
        for (Categoria c : values()) {
            if (c.letra == l) {
                return c;
            }
        }
        return BASICAS;
    }
}
