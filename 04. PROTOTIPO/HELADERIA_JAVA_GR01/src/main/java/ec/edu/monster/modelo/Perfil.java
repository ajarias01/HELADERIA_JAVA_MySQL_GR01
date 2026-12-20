package ec.edu.monster.modelo;

/** Fila de XEPER_PERFI con contadores para decidir si se puede eliminar. */
public record Perfil(String codigo, String descripcion, String observacion, int usuarios, int opciones,
        boolean conHistorial) {
}
