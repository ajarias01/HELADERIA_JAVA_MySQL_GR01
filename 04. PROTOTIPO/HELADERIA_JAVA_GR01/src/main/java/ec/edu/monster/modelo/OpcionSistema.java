package ec.edu.monster.modelo;

/** Opción de menú (XEOPC_OPCIO) con su subsistema, su sección y los perfiles que la tienen vigente. */
public record OpcionSistema(String sistema, String sistemaDescripcion, String codigo, String descripcion,
        String categoria, String perfiles, boolean disponible) {
}
