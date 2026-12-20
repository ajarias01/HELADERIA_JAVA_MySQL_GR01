package ec.edu.monster.modelo;

/** Tabla PECAR_CARGO: el código numérico (001) es único dentro del departamento (RN-020). */
public record Cargo(String departamento, String departamentoDescripcion, String codigo, String descripcion) {

    /** Código visible: departamento + número, por ejemplo PRO-003. */
    public String codigoCompleto() {
        return departamento + "-" + codigo;
    }
}
