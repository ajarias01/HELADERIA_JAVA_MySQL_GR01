package ec.edu.monster.modelo;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

public record Pedido(int codigo, String documento, String cliente, String sabor, String tipoCono,
        String usuario, LocalDateTime fecha, BigDecimal subtotal, BigDecimal iva,
        BigDecimal total, String estado) {

    private static final DateTimeFormatter FORMATO = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

    public String fechaTexto() {
        return fecha.format(FORMATO);
    }

    public boolean activo() {
        return "A".equals(estado);
    }
}
