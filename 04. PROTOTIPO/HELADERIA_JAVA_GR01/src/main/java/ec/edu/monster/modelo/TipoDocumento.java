package ec.edu.monster.modelo;

import java.util.List;

/** Tipo de documento de identidad de un cliente o de una persona: la cédula, el pasaporte o ninguno. */
public enum TipoDocumento {

    CEDULA("C", "Cédula"),
    PASAPORTE("P", "Pasaporte"),
    NINGUNO("N", "Sin documento");

    private final String codigo;
    private final String descripcion;

    TipoDocumento(String codigo, String descripcion) {
        this.codigo = codigo;
        this.descripcion = descripcion;
    }

    public String codigo() { return codigo; }
    public String descripcion() { return descripcion; }

    /** @return el tipo, o null si el código no existe */
    public static TipoDocumento de(String codigo) {
        for (TipoDocumento t : values()) {
            if (t.codigo.equals(codigo)) {
                return t;
            }
        }
        return null;
    }

    /** Para el listbox de los formularios. */
    public static List<Opcion> opciones() {
        return List.of(new Opcion(CEDULA.codigo, CEDULA.descripcion), new Opcion(PASAPORTE.codigo, PASAPORTE.descripcion),
                new Opcion(NINGUNO.codigo, NINGUNO.descripcion));
    }

    /** @return mensaje de error si el número no corresponde al tipo, o null si es válido (RN-001) */
    public String validar(String numero) {
        String n = numero == null ? "" : numero.trim();
        return switch (this) {
            case CEDULA -> Validaciones.cedula(n) ? null
                    : "La cédula no es válida (10 dígitos, provincia 01-24 y dígito verificador).";
            case PASAPORTE -> Validaciones.pasaporte(n) ? null : "El pasaporte debe tener de 5 a 15 letras o números.";
            case NINGUNO -> null;
        };
    }
}
