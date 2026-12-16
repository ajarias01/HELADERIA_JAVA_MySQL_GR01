package ec.edu.monster.controlador;

import ec.edu.monster.modelo.Configuracion;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Set;

/**
 * Sirve las imágenes de la carta: /carta/{sabores|conos|complementos}/{archivo}.
 * Primero busca entre las subidas desde el sistema y luego entre las incluidas en el proyecto (img/).
 */
@WebServlet("/carta/*")
public class CartaImagenServlet extends HttpServlet {

    private static final Set<String> CARPETAS = Set.of("sabores", "conos", "complementos");

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String[] partes = (req.getPathInfo() == null ? "" : req.getPathInfo()).split("/");
        // pathInfo = /tipo/archivo  ->  ["", "tipo", "archivo"]
        if (partes.length != 3 || !CARPETAS.contains(partes[1])
                || !partes[2].matches("[A-Za-z0-9_\\-]+\\.(jpg|jpeg|png)")) {
            porDefecto(req, resp);
            return;
        }
        String tipo = partes[1];
        String archivo = partes[2];
        resp.setContentType(archivo.endsWith(".png") ? "image/png" : "image/jpeg");
        resp.setHeader("Cache-Control", "private, max-age=300");

        Path subido = Configuracion.carpetaCarta().resolve(tipo).resolve(archivo);
        if (Files.isRegularFile(subido)) {
            resp.setContentLengthLong(Files.size(subido));
            Files.copy(subido, resp.getOutputStream());
            return;
        }
        try (InputStream in = getServletContext().getResourceAsStream("/img/" + tipo + "/" + archivo)) {
            if (in == null) {
                resp.reset();
                porDefecto(req, resp);
                return;
            }
            in.transferTo(resp.getOutputStream());
        }
    }

    private void porDefecto(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.sendRedirect(req.getContextPath() + "/img/default.png");
    }
}
