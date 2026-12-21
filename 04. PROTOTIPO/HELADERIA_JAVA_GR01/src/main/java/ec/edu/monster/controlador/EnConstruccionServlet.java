package ec.edu.monster.controlador;

import ec.edu.monster.modelo.AutenticacionBD;
import ec.edu.monster.modelo.ItemMenu;
import ec.edu.monster.modelo.SesionAcceso;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import java.util.Map;

/**
 * Plantilla genérica para las opciones cuya pantalla aún no está construida: GET /construccion?op=1P1.
 * Solo se muestra si la opción está en construcción y el perfil del usuario la tiene.
 */
@WebServlet("/construccion")
public class EnConstruccionServlet extends HttpServlet {

    private static final Map<String, String> ARCHIVO = Map.of(
            "exportar", "Exportar datos",
            "ayuda", "Ayuda en línea (diccionario del sistema)");

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String op = Vista.param(req, "op");
        SesionAcceso s = Vista.sesion(req);
        String archivo = ARCHIVO.get(op);
        if (archivo != null) { // Archivo → Exportar datos y Ayuda → Ayuda en línea del menú
            req.setAttribute("opcion", new ItemMenu("", archivo, null, op.equals("ayuda") ? "Ayuda" : "Archivo", true));
            req.setAttribute("subsistema", "SGHM");
            Vista.mostrar(req, resp, "frmconstruccion");
            return;
        }
        if (!AutenticacionBD.EN_CONSTRUCCION.contains(op) || !s.puede(op)) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "La opción no existe o no está habilitada para su perfil.");
            return;
        }
        for (Map.Entry<String, List<ItemMenu>> grupo : s.menu().entrySet()) {
            for (ItemMenu item : grupo.getValue()) {
                if (item.codigo().equals(op)) {
                    req.setAttribute("opcion", item);
                    req.setAttribute("subsistema", grupo.getKey());
                }
            }
        }
        Vista.mostrar(req, resp, "frmconstruccion");
    }
}
