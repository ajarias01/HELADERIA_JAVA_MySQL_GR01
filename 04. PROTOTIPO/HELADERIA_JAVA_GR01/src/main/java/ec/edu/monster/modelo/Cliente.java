package ec.edu.monster.modelo;

/**
 * Tabla VECLI_CLIEN. El código (CLI-000001) lo genera el sistema; el documento es opcional:
 * tipoDocumento C cédula, P pasaporte o N sin documento (numeroDocumento nulo). estado: A activo, I inactivo.
 */
public record Cliente(String codigo, String tipoDocumento, String numeroDocumento, String nombres, String apellidos,
        String email, String foto, String estado) {

    public String nombreCompleto() {
        return nombres + " " + apellidos;
    }

    public boolean activo() {
        return "A".equals(estado);
    }

    /** «Cédula 1701234567», «Pasaporte AB12345» o «Sin documento». */
    public String documento() {
        TipoDocumento t = TipoDocumento.de(tipoDocumento);
        if (t == null || t == TipoDocumento.NINGUNO || numeroDocumento == null || numeroDocumento.isBlank()) {
            return "Sin documento";
        }
        return t.descripcion() + " " + numeroDocumento;
    }
}
