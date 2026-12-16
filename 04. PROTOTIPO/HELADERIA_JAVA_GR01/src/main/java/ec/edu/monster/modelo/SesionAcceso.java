package ec.edu.monster.modelo;

import java.io.Serializable;
import java.util.List;
import java.util.Map;
import java.util.Set;


public record SesionAcceso(String login, String nombre, boolean administrador,
        Set<String> opciones, Map<String, List<ItemMenu>> menu) implements Serializable {

    /** ¿Tiene alguna de estas opciones vigente en sus perfiles? */
    public boolean puede(String... codigos) {
        for (String c : codigos) {
            if (opciones.contains(c)) {
                return true;
            }
        }
        return false;
    }
}