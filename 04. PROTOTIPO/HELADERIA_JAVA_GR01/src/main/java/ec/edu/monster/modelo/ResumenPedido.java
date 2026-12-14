package ec.edu.monster.modelo;

import java.math.BigDecimal;
import java.util.List;

public record ResumenPedido(Pedido pedido, Cliente cliente,
            Sabor sabor, BigDecimal precioSabor, TipoCono tipoCono, BigDecimal precioCono,
            List<DetalleComplemento> complementos) {
    
}
