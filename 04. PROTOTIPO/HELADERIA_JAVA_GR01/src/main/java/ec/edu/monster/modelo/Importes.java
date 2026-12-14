package ec.edu.monster.modelo;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.List;

public record Importes(BigDecimal subtotal, BigDecimal iva, BigDecimal total) {
    
    public static Importes calcular(BigDecimal precioSabor, BigDecimal precioCono,
                List<BigDecimal> preciosComplementos, BigDecimal tarifaIva){
        BigDecimal subtotal = precioSabor.add(precioCono);
        for (BigDecimal p : preciosComplementos) {
            subtotal = subtotal.add(p);
        }
        subtotal = subtotal.setScale(2, RoundingMode.HALF_UP);
        BigDecimal iva = subtotal.multiply(tarifaIva).setScale(2, RoundingMode.HALF_UP);
        return new Importes(subtotal, iva, subtotal.add(iva));
    }
}
