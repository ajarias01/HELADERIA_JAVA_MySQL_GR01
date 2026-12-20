package ec.edu.monster.controlador;

import ec.edu.monster.modelo.AsignacionPerfil;
import ec.edu.monster.modelo.CatalogoAsignacion;
import ec.edu.monster.modelo.CatalogoPerfiles;
import ec.edu.monster.modelo.CatalogoUsuarios;
import ec.edu.monster.modelo.Perfil;
import ec.edu.monster.modelo.ReglaNegocioException;
import ec.edu.monster.modelo.ResultadoMasivo;
import ec.edu.monster.modelo.Usuario;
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
import java.util.List;
import java.util.Optional;

/**
 * CU-04 Asignar usuario a perfil (ECUD-04.1). Solo ADMIN001 (lo exige FiltroAcceso, RN-018).
 * GET /asignacion?usuario=login [&perfil=COD]     POST accion=asignar | retirar
 */
@WebServlet("/asignacion")
public class AsignacionServlet extends HttpServlet {

    private final CatalogoAsignacion asignacion = new CatalogoAsignacion();
    private final CatalogoUsuarios usuarios = new CatalogoUsuarios();
    private final CatalogoPerfiles perfiles = new CatalogoPerfiles();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            mostrar(req, resp, Vista.param(req, "usuario"), Vista.param(req, "perfil"));
        } catch (SQLException e) {
            throw Vista.errorBD(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String login = Vista.param(req, "usuario");
        String perfil = Vista.param(req, "perfil");
        String accion = Vista.param(req, "accion");
        try {
            if (accion.equals("asignarSel") || accion.equals("asignarTodos")
                    || accion.equals("retirarSel") || accion.equals("retirarTodos")) {
                masivo(req, resp, accion, perfil);
                return;
            }
            if (!Validaciones.login(login) || !Validaciones.codigoPerfil(perfil)
                    || !(accion.equals("asignar") || accion.equals("retirar"))) {
                resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
                return;
            }
            try {
                if (accion.equals("asignar")) {
                    asignacion.asignar(login, perfil);
                    Vista.avisar(req, "Perfil " + perfil + " asignado a «" + login + "».");
                } else {
                    if (perfil.equals("ADMIN001") && login.equalsIgnoreCase(Vista.sesion(req).login())) {
                        throw new ReglaNegocioException("No puede retirarse a sí mismo el perfil ADMIN001.");
                    }
                    asignacion.retirar(login, perfil);
                    Vista.avisar(req, "Perfil " + perfil + " retirado a «" + login + "».");
                }
            } catch (ReglaNegocioException e) {
                Vista.avisar(req, e.getMessage());
            }
            Vista.redirigir(req, resp, "asignacion?usuario=" + URLEncoder.encode(login, StandardCharsets.UTF_8));
        } catch (SQLException e) {
            throw Vista.errorBD(e);
        }
    }

    /** Asignar o eliminar (retirar) varios usuarios de un perfil a la vez. */
    private void masivo(HttpServletRequest req, HttpServletResponse resp, String accion, String perfil)
            throws IOException, SQLException {
        if (!Validaciones.codigoPerfil(perfil)) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }
        String[] marcados = req.getParameterValues(accion.equals("asignarSel") ? "disp" : "asig");
        List<String> logins = marcados == null ? List.of()
                : java.util.Arrays.stream(marcados).filter(Validaciones::login).toList();
        try {
            if (perfiles.buscar(perfil).isEmpty()) {
                throw new ReglaNegocioException("El perfil no existe.");
            }
            ResultadoMasivo r = switch (accion) {
                case "asignarSel" -> asignacion.asignarVarios(perfil, logins);
                case "asignarTodos" -> asignacion.asignarTodos(perfil);
                case "retirarSel" -> asignacion.retirarVarios(perfil, logins, Vista.sesion(req).login());
                default -> asignacion.retirarTodos(perfil, Vista.sesion(req).login());
            };
            Vista.avisar(req, r.hechos() == 0 && r.omitidos().isEmpty()
                    ? "No había usuarios para procesar."
                    : r.mensaje(perfil, accion.startsWith("asignar")));
        } catch (ReglaNegocioException e) {
            Vista.avisar(req, e.getMessage());
        }
        Vista.redirigir(req, resp, "asignacion?perfil=" + URLEncoder.encode(perfil, StandardCharsets.UTF_8));
    }

    private void mostrar(HttpServletRequest req, HttpServletResponse resp, String login, String perfil)
            throws ServletException, IOException, SQLException {
        List<Usuario> todos = usuarios.listar("");
        req.setAttribute("usuarios", todos);
        List<Perfil> listaPerfiles = perfiles.listar("");
        req.setAttribute("perfilesTodos", listaPerfiles);

        Optional<Usuario> u = Validaciones.login(login) ? usuarios.buscar(login) : Optional.empty();
        if (u.isPresent()) {
            List<AsignacionPerfil> historial = asignacion.deUsuario(login);
            req.setAttribute("seleccionado", u.get());
            req.setAttribute("vigentes", historial.stream().filter(AsignacionPerfil::vigente).toList());
            req.setAttribute("retirados", historial.stream().filter(a -> !a.vigente()).toList());
            req.setAttribute("disponibles", listaPerfiles.stream().filter(p -> historial.stream()
                    .noneMatch(a -> a.vigente() && a.perfil().equals(p.codigo()))).toList());
        } else if (!login.isEmpty()) {
            req.setAttribute("errores", List.of("El usuario «" + login + "» no existe."));
        }
        if (Validaciones.codigoPerfil(perfil) && perfiles.buscar(perfil).isPresent()) {
            req.setAttribute("perfilConsultado", perfil);
            req.setAttribute("usuariosDelPerfil", asignacion.usuariosDelPerfil(perfil));
            req.setAttribute("disponiblesPerfil", asignacion.disponiblesParaPerfil(perfil));
        }
        Vista.mostrar(req, resp, "frmusuper");
    }
}
