package ec.edu.monster.modelo;

/** Login y clave temporal generados por el sistema. La clave solo se muestra una vez: no se guarda en claro. */
public record Credenciales(String login, String clave) {
}
