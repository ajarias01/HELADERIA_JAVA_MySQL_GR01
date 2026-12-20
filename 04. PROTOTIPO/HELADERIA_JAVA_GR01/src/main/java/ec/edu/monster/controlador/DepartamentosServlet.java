package ec.edu.monster.controlador;

import ec.edu.monster.modelo.CatalogoDepartamentos;
import ec.edu.monster.modelo.Departamento;
import ec.edu.monster.modelo.ReglaNegocioException;
import ec.edu.monster.modelo.Validaciones;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

/**
 * CU-06 Gestionar departamentos (ECUD-06.1). Opción 1B1.
 * GET /departamentos?q | ?nuevo | ?editar=COD     POST accion=guardar | eliminar
 */
@WebServlet("/departamentos")
public class DepartamentosServlet extends HttpServlet {

    private final CatalogoDepartamentos departamentos = new CatalogoDepartamentos();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            String editar = Vista.param(req, "editar");
            if (!editar.isEmpty()) {
                Optional<Departamento> d = Validaciones.codigoDepartamento(editar) ? departamentos.buscar(editar) : Optional.empty();
                if (d.isPresent()) {
                    req.setAttribute("departamento", d.get());
                } else {
                    req.setAttribute("errores", List.of("El departamento «" + editar + "» no existe."));
                }
            } else if (req.getParameter("nuevo") != null) {
                req.setAttribute("nuevo", true);
            }
            mostrar(req, resp, Vista.param(req, "q"));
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
        String codigo = Vista.param(req, "codigo").toUpperCase();
        String descripcion = Validaciones.limpiar(req.getParameter("descripcion"));

        List<String> errores = new ArrayList<>();
        if (!Validaciones.descripcionCorta(descripcion)) {
            errores.add("La descripción es obligatoria (2 a 50 caracteres).");
        }
        if (errores.isEmpty()) {
            try {
                if (nuevo) {
                    String generado = departamentos.crear(descripcion);
                    Vista.avisar(req, "Departamento registrado con el código " + generado + ".");
                } else if (Validaciones.codigoDepartamento(codigo) && departamentos.buscar(codigo).isPresent()) {
                    departamentos.actualizar(codigo, descripcion);
                    Vista.avisar(req, "Registro guardado correctamente.");
                } else {
                    throw new ReglaNegocioException("El departamento ya no existe.");
                }
                Vista.redirigir(req, resp, "departamentos");
                return;
            } catch (ReglaNegocioException e) {
                errores.add(e.getMessage());
            }
        }
        req.setAttribute("errores", errores);
        req.setAttribute("nuevo", nuevo);
        req.setAttribute("departamento", new Departamento(codigo, descripcion, 0));
        mostrar(req, resp, "");
    }

    private void eliminar(HttpServletRequest req, HttpServletResponse resp) throws IOException, SQLException {
        String codigo = Vista.param(req, "codigo");
        try {
            if (!Validaciones.codigoDepartamento(codigo)) {
                throw new ReglaNegocioException("Código de departamento no válido.");
            }
            departamentos.eliminar(codigo);
            Vista.avisar(req, "Departamento " + codigo + " eliminado.");
        } catch (ReglaNegocioException e) {
            Vista.avisar(req, e.getMessage());
        }
        Vista.redirigir(req, resp, "departamentos");
    }

    private void mostrar(HttpServletRequest req, HttpServletResponse resp, String q)
            throws ServletException, IOException, SQLException {
        req.setAttribute("q", q);
        req.setAttribute("lista", departamentos.listar(q));
        Vista.mostrar(req, resp, "frmdepar");
    }
}
