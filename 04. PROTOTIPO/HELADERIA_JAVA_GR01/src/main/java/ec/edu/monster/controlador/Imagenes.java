package ec.edu.monster.controlador;

import ec.edu.monster.modelo.Validaciones;
import jakarta.servlet.http.Part;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;

/** Validación y almacenamiento de imágenes subidas (RN-004): JPG/PNG de hasta 5 MB. */
final class Imagenes {

    static final long MAX_BYTES = 5L * 1024 * 1024;

    private Imagenes() {
    }

    /** @return mensaje de error, o null si la imagen es válida. {@code nombre} es p. ej. "La fotografía". */
    static String validar(Part parte, String nombre) throws IOException {
        if (Validaciones.extensionFoto(parte.getSubmittedFileName()) == null || !firmaValida(parte)) {
            return nombre + " debe ser JPG, JPEG o PNG.";
        }
        if (parte.getSize() > MAX_BYTES) {
            return nombre + " no puede superar los 5 MB.";
        }
        return null;
    }

    /** Guarda la imagen como {base}_{milisegundos}.{ext} y devuelve el nombre del archivo. */
    static String guardar(Part parte, Path carpeta, String base) throws IOException {
        String nombre = base + "_" + System.currentTimeMillis()
                + Validaciones.extensionFoto(parte.getSubmittedFileName());
        Files.createDirectories(carpeta);
        try (InputStream in = parte.getInputStream()) {
            Files.copy(in, carpeta.resolve(nombre));
        }
        return nombre;
    }

    /** Revisa los primeros bytes: JPEG (FF D8 FF) o PNG (89 50 4E 47). */
    private static boolean firmaValida(Part parte) throws IOException {
        try (InputStream in = parte.getInputStream()) {
            byte[] b = in.readNBytes(4);
            if (b.length < 4) {
                return false;
            }
            boolean jpg = (b[0] & 0xFF) == 0xFF && (b[1] & 0xFF) == 0xD8 && (b[2] & 0xFF) == 0xFF;
            boolean png = (b[0] & 0xFF) == 0x89 && b[1] == 'P' && b[2] == 'N' && b[3] == 'G';
            return jpg || png;
        }
    }
}
