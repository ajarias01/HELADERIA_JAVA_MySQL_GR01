package ec.edu.monster.controlador;

import ec.edu.monster.modelo.CatalogoCargos;
import ec.edu.monster.modelo.Cargo;
import ec.edu.monster.modelo.ReglaNegocioException;
import ec.edu.monster.modelo.Validaciones;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

/**
 * CU-07 Gestionar cargos (ECUD-07.1). Opción 1B2.
 * GET /cargos?dep=ADM&q | ?nuevo&dep= | ?editar=001&dep=ADM     POST accion=guardar | eliminar
 */
@WebServlet("/cargos")
public class CargosServlet extends HttpServlet {

    private final CatalogoCargos cargos = new CatalogoCargos();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            String dep = Vista.param(req, "dep");
            String editar = Vista.param(req, "editar");
            if (!editar.isEmpty()) {
                Optional<Cargo> c = Validaciones.codigoDepartamento(dep) && Validaciones.codigoCargo(editar)
                        ? cargos.buscar(dep, editar) : Optional.empty();
                if (c.isPresent()) {
                    req.setAttribute("cargo", c.get());
                } else {
                    req.setAttribute("errores", List.of("El cargo no existe."));
                }
            } else if (req.getParameter("nuevo") != null) {
                req.setAttribute("nuevo", true);
            }
            mostrar(req, resp, dep, Vista.param(req, "q"));
        } catch (SQLException e) {
            throw Vista.errorBD(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            if ("eliminar".equals(req.getParameter("accion"))) {
                eliminar(req, resp);
            } else {
                guardar(req, resp);
            }
        } catch (SQLException e) {
            throw Vista.errorBD(e);
        }
    }

    private void guardar(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException, SQLException {
        boolean nuevo = "true".equals(req.getParameter("esNuevo"));
        String dep = Vista.param(req, "departamento");
        String codigo = Vista.param(req, "codigo").toUpperCase();
        String descripcion = Validaciones.limpiar(req.getParameter("descripcion"));

        List<String> errores = new ArrayList<>();
        if (!Validaciones.codigoDepartamento(dep)) {
            errores.add("Seleccione el departamento.");
        }
        if (!Validaciones.descripcionCorta(descripcion)) {
            errores.add("La descripción es obligatoria (2 a 50 caracteres).");
        }
        if (errores.isEmpty()) {
            try {
                if (nuevo) {
                    String generado = cargos.crear(dep, descripcion);
                    Vista.avisar(req, "Cargo registrado con el código " + dep + "-" + generado + ".");
                } else if (Validaciones.codigoCargo(codigo) && cargos.buscar(dep, codigo).isPresent()) {
                    cargos.actualizar(dep, codigo, descripcion);
                    Vista.avisar(req, "Registro guardado correctamente.");
                } else {
                    throw new ReglaNegocioException("El cargo ya no existe.");
                }
                Vista.redirigir(req, resp, "cargos?dep=" + URLEncoder.encode(dep, StandardCharsets.UTF_8));
                return;
            } catch (ReglaNegocioException e) {
                errores.add(e.getMessage());
            }
        }
        req.setAttribute("errores", errores);
        req.setAttribute("nuevo", nuevo);
        req.setAttribute("cargo", new Cargo(dep, "", codigo, descripcion));
        mostrar(req, resp, dep, "");
    }

    private void eliminar(HttpServletRequest req, HttpServletResponse resp) throws IOException, SQLException {
        String dep = Vista.param(req, "departamento");
        String codigo = Vista.param(req, "codigo");
        try {
            if (!Validaciones.codigoDepartamento(dep) || !Validaciones.codigoCargo(codigo)) {
                throw new ReglaNegocioException("Datos del cargo no válidos.");
            }
            cargos.eliminar(dep, codigo);
            Vista.avisar(req, "Cargo " + codigo + " eliminado.");
        } catch (ReglaNegocioException e) {
            Vista.avisar(req, e.getMessage());
        }
        Vista.redirigir(req, resp, "cargos?dep=" + URLEncoder.encode(dep, StandardCharsets.UTF_8));
    }

    private void mostrar(HttpServletRequest req, HttpServletResponse resp, String dep, String q)
            throws ServletException, IOException, SQLException {
        req.setAttribute("dep", Validaciones.codigoDepartamento(dep) ? dep : "");
        req.setAttribute("q", q);
        req.setAttribute("departamentos", cargos.departamentos());
        req.setAttribute("lista", cargos.listar(Validaciones.codigoDepartamento(dep) ? dep : "", q));
        Vista.mostrar(req, resp, "frmcargos");
    }
}
