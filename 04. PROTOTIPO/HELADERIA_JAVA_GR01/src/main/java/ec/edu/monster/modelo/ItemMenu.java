package ec.edu.monster.modelo;

import java.io.Serializable;

/**
 * Opción del menú. categoria es la sección del subsistema (tablas básicas, reportes o procesos);
 * enConstruccion indica que su pantalla todavía es la plantilla genérica.
 */
public record ItemMenu(String codigo, String descripcion, String url, String categoria, boolean enConstruccion)
        implements Serializable {

    public boolean disponible() {
        return url != null;
    }
}
