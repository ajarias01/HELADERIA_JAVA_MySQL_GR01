package ec.edu.monster.modelo;

public record ItemMenu(String codigo, String descripcion, String url) implements java.io.Serializable {

    public boolean disponible() {
        return url != null;
    }
}
