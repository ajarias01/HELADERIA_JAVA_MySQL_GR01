package ec.edu.monster.modelo;

/** Los reportes del sistema (CU-15) y la opción de menú que habilita cada uno. */
public enum TipoReporte {

    PEDIDOS("pedidos", "Pedidos por fechas", "2R1", true),
    VENTAS("ventas", "Ventas por producto", "2R2", true),
    CARTA("carta", "Carta vigente", "4R1", false);

    private final String codigo;
    private final String descripcion;
    private final String opcion;
    private final boolean usaFechas;

    TipoReporte(String codigo, String descripcion, String opcion, boolean usaFechas) {
        this.codigo = codigo;
        this.descripcion = descripcion;
        this.opcion = opcion;
        this.usaFechas = usaFechas;
    }

    public String codigo() { return codigo; }
    public String descripcion() { return descripcion; }
    public String opcion() { return opcion; }
    public boolean usaFechas() { return usaFechas; }
    /** Plantilla en src/main/resources/reportes. */
    public String plantilla() { return "/reportes/" + codigo + ".jrxml"; }

    /** @return el tipo, o null si el código no existe */
    public static TipoReporte porCodigo(String codigo) {
        for (TipoReporte t : values()) {
            if (t.codigo.equals(codigo)) {
                return t;
            }
        }
        return null;
    }
}
