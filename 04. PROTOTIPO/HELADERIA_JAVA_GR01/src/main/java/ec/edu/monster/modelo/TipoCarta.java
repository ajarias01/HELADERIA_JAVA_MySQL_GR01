package ec.edu.monster.modelo;

/** Los tres catálogos de la carta comparten estructura: se administran con el mismo código. */
public enum TipoCarta {

    SABOR("hesab_sabor", "HESAB", "Sabor", "Sabores de helado", "sabores", "4B1"),
    CONO("hetco_tipco", "HETCO", "Tipo de cono", "Tipos de cono", "conos", "4B2"),
    COMPLEMENTO("hecom_compl", "HECOM", "Complemento", "Complementos", "complementos", "4B3");

    private final String tabla;
    private final String prefijo;
    private final String singular;
    private final String plural;
    private final String ruta;
    private final String opcion;

    TipoCarta(String tabla, String prefijo, String singular, String plural, String ruta, String opcion) {
        this.tabla = tabla;
        this.prefijo = prefijo;
        this.singular = singular;
        this.plural = plural;
        this.ruta = ruta;
        this.opcion = opcion;
    }

    public String tabla() { return tabla; }
    public String prefijo() { return prefijo; }
    public String singular() { return singular; }
    public String plural() { return plural; }
    /** Ruta del servlet y carpeta de imágenes. */
    public String ruta() { return ruta; }
    /** Código de la opción del menú que habilita este mantenimiento. */
    public String opcion() { return opcion; }

    public static TipoCarta porRuta(String ruta) {
        for (TipoCarta t : values()) {
            if (t.ruta.equals(ruta)) {
                return t;
            }
        }
        throw new IllegalArgumentException("Ruta de carta desconocida: " + ruta);
    }
}
