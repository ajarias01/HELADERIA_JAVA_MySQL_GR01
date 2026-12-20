package ec.edu.monster.controlador;

import ec.edu.monster.modelo.CatalogoPerfiles;
import ec.edu.monster.modelo.OpcionSistema;
import ec.edu.monster.modelo.Perfil;
import ec.edu.monster.modelo.ReglaNegocioException;
import ec.edu.monster.modelo.SesionAcceso;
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
import java.util.Arrays;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;

/**
 * CU-03 Gestionar perfiles y opciones (ECUD-03.1).
 * Opción 3B3 «Perfiles»:           GET /perfiles?q | ?nuevo | ?editar=COD    POST accion=guardar | eliminar
 * Opción 3P3 «Asignar opción a perfil»: GET /perfiles?opciones[&perfil=COD]  POST accion=opciones
 */
@WebServlet("/perfiles")
public class PerfilesServlet extends HttpServlet {

    private final CatalogoPerfiles perfiles = new CatalogoPerfiles();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        SesionAcceso s = Vista.sesion(req);
        try {
            if (req.getParameter("opciones") != null) {
                if (!s.puede("3P3")) {
                    resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Su perfil no tiene acceso a esta opción.");
                    return;
                }
                mostrarOpciones(req, resp, Vista.param(req, "perfil"));
                return;
            }
            if (!s.puede("3B3")) {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Su perfil no tiene acceso a esta opción.");
                return;
            }
            String editar = Vista.param(req, "editar");
            if (!editar.isEmpty()) {
                Optional<Perfil> p = Validaciones.codigoPerfil(editar) ? perfiles.buscar(editar) : Optional.empty();
                if (p.isPresent()) {
                    req.setAttribute("perfil", p.get());
                } else {
                    req.setAttribute("errores", List.of("El perfil «" + editar + "» no existe."));
                }
            } else if (req.getParameter("nuevo") != null) {
                req.setAttribute("nuevo", true);
            }
            mostrarLista(req, resp, Vista.param(req, "q"));
        } catch (SQLException e) {
            throw Vista.errorBD(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        SesionAcceso s = Vista.sesion(req);
        String accion = Vista.param(req, "accion");
        String necesaria = accion.equals("opciones") ? "3P3" : "3B3";
        if (!s.puede(necesaria)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Su perfil no tiene acceso a esta opción.");
            return;
        }
        try {
            switch (accion) {
                case "guardar" -> guardar(req, resp);
                case "eliminar" -> eliminar(req, resp);
                case "opciones" -> guardarOpciones(req, resp);
                default -> resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
            }
        } catch (SQLException e) {
            throw Vista.errorBD(e);
        }
    }

    // ---------------------------------------------------------------- perfiles (3B3)

    private void guardar(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException, SQLException {
        boolean nuevo = "true".equals(req.getParameter("esNuevo"));
        String codigo = Vista.param(req, "codigo").toUpperCase();
        String descripcion = Validaciones.limpiar(req.getParameter("descripcion"));
        String observacion = Validaciones.limpiar(req.getParameter("observacion"));

        List<String> errores = new ArrayList<>();
        if (!Validaciones.codigoPerfil(codigo)) {
            errores.add("El código debe tener exactamente 8 caracteres: letras mayúsculas y números (por ejemplo CAJA0001).");
        }
        if (!Validaciones.textoLibre(descripcion, 3, 100)) {
            errores.add("La descripción es obligatoria (3 a 100 caracteres).");
        }
        if (!observacion.isEmpty() && !Validaciones.textoLibre(observacion, 0, 500)) {
            errores.add("Las observaciones no pueden superar los 500 caracteres.");
        }
        if (errores.isEmpty()) {
            try {
                if (nuevo) {
                    perfiles.crear(codigo, descripcion, observacion);
                    Vista.avisar(req, "Perfil " + codigo + " creado. Ahora asígnele sus opciones en «Asignar opción a perfil».");
                } else if (perfiles.buscar(codigo).isPresent()) {
                    perfiles.actualizar(codigo, descripcion, observacion);
                    Vista.avisar(req, "Perfil " + codigo + " actualizado.");
                } else {
                    throw new ReglaNegocioException("El perfil " + codigo + " ya no existe.");
                }
                Vista.redirigir(req, resp, "perfiles");
                return;
            } catch (ReglaNegocioException e) {
                errores.add(e.getMessage());
            }
        }
        req.setAttribute("errores", errores);
        req.setAttribute("nuevo", nuevo);
        req.setAttribute("perfil", new Perfil(codigo, descripcion, observacion, 0, 0, false));
        mostrarLista(req, resp, "");
    }

    private void eliminar(HttpServletRequest req, HttpServletResponse resp) throws IOException, SQLException {
        String codigo = Vista.param(req, "codigo");
        try {
            if (!Validaciones.codigoPerfil(codigo)) {
                throw new ReglaNegocioException("Código de perfil no válido.");
            }
            perfiles.eliminar(codigo);
            Vista.avisar(req, "Perfil " + codigo + " eliminado.");
        } catch (ReglaNegocioException e) {
            Vista.avisar(req, e.getMessage());
        }
        Vista.redirigir(req, resp, "perfiles");
    }

    private void mostrarLista(HttpServletRequest req, HttpServletResponse resp, String q)
            throws ServletException, IOException, SQLException {
        req.setAttribute("q", q);
        req.setAttribute("lista", perfiles.listar(q));
        Vista.mostrar(req, resp, "frmperfiles");
    }

    // ---------------------------------------------------------------- opciones del perfil (3P3)

    private void guardarOpciones(HttpServletRequest req, HttpServletResponse resp) throws IOException, SQLException {
        String perfil = Vista.param(req, "perfil");
        String[] marcadas = req.getParameterValues("opcion");
        Set<String> set = new HashSet<>(marcadas == null ? List.of() : Arrays.asList(marcadas));
        try {
            if (!Validaciones.codigoPerfil(perfil)) {
                throw new ReglaNegocioException("Código de perfil no válido.");
            }
            perfiles.asignarOpciones(perfil, set);
            Vista.avisar(req, "Opciones del perfil " + perfil + " guardadas. Los usuarios ven el cambio en menos de un minuto.");
        } catch (ReglaNegocioException e) {
            Vista.avisar(req, e.getMessage());
        }
        Vista.redirigir(req, resp, "perfiles?opciones&perfil=" + URLEncoder.encode(perfil, StandardCharsets.UTF_8));
    }

    private void mostrarOpciones(HttpServletRequest req, HttpServletResponse resp, String perfil)
            throws ServletException, IOException, SQLException {
        req.setAttribute("perfilesTodos", perfiles.listar(""));
        Optional<Perfil> p = Validaciones.codigoPerfil(perfil) ? perfiles.buscar(perfil) : Optional.empty();
        if (p.isPresent()) {
            req.setAttribute("perfilSel", p.get());
            req.setAttribute("grupos", CatalogoPerfiles.agrupar(perfiles.catalogoOpciones()));
            req.setAttribute("vigentes", perfiles.opcionesVigentes(perfil));
            req.setAttribute("obligatorias", "ADMIN001".equals(perfil) ? CatalogoPerfiles.OPCIONES_OBLIGATORIAS_ADMIN : Set.of());
        } else if (!perfil.isEmpty()) {
            req.setAttribute("errores", List.of("El perfil «" + perfil + "» no existe."));
        }
        Vista.mostrar(req, resp, "frmperfilopc");
    }
}
