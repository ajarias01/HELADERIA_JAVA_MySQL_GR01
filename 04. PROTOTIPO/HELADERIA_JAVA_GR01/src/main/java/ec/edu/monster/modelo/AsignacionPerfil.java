package ec.edu.monster.modelo;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;

/** Fila de XEUXP_USUPE: un perfil de un usuario, vigente mientras retiro sea nulo (RN-018). */
public record AsignacionPerfil(String perfil, String descripcion, LocalDate desde, LocalDate retiro) {

    private static final DateTimeFormatter F = DateTimeFormatter.ofPattern("dd/MM/yyyy");

    public boolean vigente() {
        return retiro == null;
    }

    public String desdeTexto() {
        return desde.format(F);
    }

    public String retiroTexto() {
        return retiro == null ? "" : retiro.format(F);
    }
}
