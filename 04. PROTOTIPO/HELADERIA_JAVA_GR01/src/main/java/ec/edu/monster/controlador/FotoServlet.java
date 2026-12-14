package ec.edu.monster.controlador;

import ec.edu.monster.modelo.Configuracion;
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.nio.file.Files;
import java.nio.file.Path;

/** Sirve las fotos de clientes guardadas fuera del WAR: /foto/{archivo}. */
@WebServlet("/foto/*")
public class FotoServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String nombre = req.getPathInfo() == null ? "" : req.getPathInfo().substring(1);
        // Solo nombres simples: evita salir de la carpeta con ../
        if (!nombre.matches("[A-Za-z0-9_\\-]+\\.(jpg|jpeg|png)")) {
            resp.sendRedirect(req.getContextPath() + "/img/default.png");
            return;
        }
        Path archivo = Configuracion.carpetaFotos().resolve(nombre);
        if (!Files.isRegularFile(archivo)) {
            resp.sendRedirect(req.getContextPath() + "/img/default.png");
            return;
        }
        resp.setContentType(nombre.endsWith(".png") ? "image/png" : "image/jpeg");
        resp.setContentLengthLong(Files.size(archivo));
        resp.setHeader("Cache-Control", "private, max-age=3600");
        Files.copy(archivo, resp.getOutputStream());
    }
}
