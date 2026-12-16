package ec.edu.monster.modelo;

/** Tabla VECLI_CLIEN. estado: A activo, I inactivo. */
public record Cliente(String cedula, String nombres, String apellidos, String email, String foto, String estado) {

    public String nombreCompleto() {
        return nombres + " " + apellidos;
    }

    public boolean activo() {
        return "A".equals(estado);
    }
}
