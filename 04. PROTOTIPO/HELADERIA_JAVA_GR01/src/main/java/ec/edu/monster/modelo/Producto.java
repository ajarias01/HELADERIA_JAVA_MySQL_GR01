package ec.edu.monster.modelo;

import java.math.BigDecimal;

/** Sabor, tipo de cono o complemento visto desde el mantenimiento de la carta. */
public record Producto(String codigo, String descripcion, BigDecimal precio, String imagen, String estado) {

    public boolean activo() {
        return "A".equals(estado);
    }
}
