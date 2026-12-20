package ec.edu.monster.modelo;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;

/** Tabla PEPER_PERSO (empleados). estado: A activa, I inactiva. */
public record Persona(String codigo, String genero, String generoDescripcion, String estadoCivil,
        String estadoCivilDescripcion, String apellidos, String nombres, LocalDate fechaNacimiento,
        String cedula, String pasaporte, String email, int cargasFamiliares, String foto,
        boolean discapacidad, String estado, boolean conUsuario) {

    private static final DateTimeFormatter F = DateTimeFormatter.ofPattern("dd/MM/yyyy");

    public String nombreCompleto() {
        return nombres + " " + apellidos;
    }

    public boolean activa() {
        return "A".equals(estado);
    }

    /** Tipo de documento que tiene la persona: C cédula, P pasaporte o N ninguno. */
    public String tipoDocumento() {
        if (cedula != null && !cedula.isBlank()) {
            return "C";
        }
        return pasaporte != null && !pasaporte.isBlank() ? "P" : "N";
    }

    /** Número de la cédula o del pasaporte; vacío si no tiene documento. */
    public String numeroDocumento() {
        return switch (tipoDocumento()) {
            case "C" -> cedula;
            case "P" -> pasaporte;
            default -> "";
        };
    }

    /** «1710034065», «Pasaporte AB12345» o «Sin documento» (para las tablas). */
    public String documento() {
        return switch (tipoDocumento()) {
            case "C" -> cedula;
            case "P" -> "Pasaporte " + pasaporte;
            default -> "Sin documento";
        };
    }

    public String fechaNacimientoTexto() {
        return fechaNacimiento == null ? "" : fechaNacimiento.format(F);
    }
}
