package ec.edu.monster.modelo;

/** Fila de XEUSU_USUAR para el mantenimiento de usuarios (nunca incluye el hash ni el salt). */
public record Usuario(String login, String estado, String personaCodigo, String persona, String pie,
        boolean temporal, String perfiles) {

    public boolean activo() {
        return "A".equals(estado);
    }

    public String estadoTexto() {
        return switch (estado) {
            case "A" -> "Activo";
            case "B" -> "Bloqueado";
            default -> "Inactivo";
        };
    }
}
