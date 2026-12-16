package ec.edu.monster.modelo;

import java.math.BigDecimal;

public record DetalleComplemento(int pedido, Complemento complemento, BigDecimal precio) {
}
