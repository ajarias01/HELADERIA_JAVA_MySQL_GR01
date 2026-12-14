package ec.edu.monster.modelo;

public record Cliente(String cedula, String nombres, String apellidos, String email, String foto) {

    public String nombreCompleto() {
        return nombres + " " + apellidos;
    }
}