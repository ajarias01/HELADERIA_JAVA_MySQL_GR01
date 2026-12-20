package ec.edu.monster.modelo;

import java.util.List;

/** Resultado de asignar o retirar varios usuarios a la vez: cuántos se procesaron y cuáles se omitieron (y por qué). */
public record ResultadoMasivo(int hechos, List<String> omitidos) {

    public String mensaje(String perfil, boolean asignacion) {
        StringBuilder m = new StringBuilder();
        if (asignacion) {
            m.append(hechos).append(hechos == 1 ? " usuario asignado" : " usuarios asignados").append(" al perfil ").append(perfil).append('.');
        } else {
            m.append(hechos).append(hechos == 1 ? " usuario eliminado" : " usuarios eliminados").append(" del perfil ").append(perfil).append('.');
        }
        if (!omitidos.isEmpty()) {
            m.append(" Omitidos: ").append(String.join(", ", omitidos)).append('.');
        }
        return m.toString();
    }
}
