package ec.edu.monster.controlador;

import ec.edu.monster.modelo.AutenticacionBD;
import ec.edu.monster.modelo.CatalogoHeladeria;
import ec.edu.monster.modelo.CatalogoUsuarios;
import ec.edu.monster.modelo.Credenciales;
import ec.edu.monster.modelo.Opcion;
import ec.edu.monster.modelo.ReglaNegocioException;
import ec.edu.monster.modelo.Usuario;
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
 * CU-02 Gestionar usuarios (ECUD-02.1). Solo ADMIN001 (lo exige FiltroAcceso, RN-018).
 * GET /usuarios?q | ?nuevo | ?editar=login      POST accion=guardar | restablecer
 */
@WebServlet("/usuarios")
public class UsuariosServlet extends HttpServlet {

    private final CatalogoUsuarios usuarios = new CatalogoUsuarios();
    private final CatalogoHeladeria heladeria = new CatalogoHeladeria();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            String editar = Vista.param(req, "editar");
            if (!editar.isEmpty()) {
                Optional<Usuario> u = Validaciones.login(editar) ? usuarios.buscar(editar) : Optional.empty();
                if (u.isPresent()) {
                    req.setAttribute("usuario", u.get());
                } else {
                    req.setAttribute("errores", List.of("El usuario «" + editar + "» no existe."));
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
            if ("restablecer".equals(req.getParameter("accion"))) {
                restablecer(req, resp);
            } else {
                guardar(req, resp);
            }
        } catch (SQLException e) {
            throw Vista.errorBD(e);
        }
    }

    // ---------------------------------------------------------------- crear / editar

    private void guardar(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException, SQLException {
        boolean nuevo = "true".equals(req.getParameter("esNuevo"));
        String yo = Vista.sesion(req).login();
        List<String> errores = new ArrayList<>();

        if (nuevo) {
            // Solo se elige a la persona: el login, la clave temporal y el pie de firma los genera el sistema
            String persona = Vista.param(req, "persona");
            if (persona.isEmpty()) {
                errores.add("Seleccione la persona a la que pertenece el usuario.");
            } else {
                try {
                    Credenciales c = usuarios.crear(persona);
                    req.getSession().setAttribute("credenciales", c);
                    Vista.avisar(req, "Usuario «" + c.login() + "» creado. Entregue las credenciales a su titular y "
                            + "asígnele un perfil en «Asignar usuario a perfil».");
                    Vista.redirigir(req, resp, "usuarios");
                    return;
                } catch (ReglaNegocioException e) {
                    errores.add(e.getMessage());
                }
            }
            req.setAttribute("errores", errores);
            req.setAttribute("nuevo", true);
            req.setAttribute("persona", persona);
            mostrar(req, resp, "");
            return;
        }

        String login = Vista.param(req, "login");
        String estado = Vista.param(req, "estado");
        Optional<Usuario> existente = Validaciones.login(login) ? usuarios.buscar(login) : Optional.empty();
        if (existente.isEmpty()) {
            errores.add("El usuario «" + login + "» no existe.");
        }
        if (!(estado.equals("A") || estado.equals("I") || estado.equals("B"))) {
            errores.add("Seleccione el estado.");
        }
        // No se puede dejar el sistema sin administrador ni bloquearse a sí mismo
        if (errores.isEmpty() && existente.get().activo() && !estado.equals("A")) {
            if (login.equalsIgnoreCase(yo)) {
                errores.add("No puede inactivar ni bloquear su propia cuenta.");
            } else if (usuarios.esAdministradorActivo(login) && usuarios.administradoresActivos() <= 1) {
                errores.add("Es el único administrador activo: no se puede inactivar ni bloquear.");
            }
        }
        if (errores.isEmpty()) {
            usuarios.actualizar(login, estado);
            if (estado.equals("A")) {
                AutenticacionBD.reiniciarIntentos(login);
            }
            Vista.avisar(req, "Usuario «" + login + "» actualizado.");
            Vista.redirigir(req, resp, "usuarios");
            return;
        }
        req.setAttribute("errores", errores);
        existente.ifPresent(u -> req.setAttribute("usuario", u));
        mostrar(req, resp, "");
    }

    // ---------------------------------------------------------------- restablecer clave

    /** El sistema genera la nueva clave temporal y la muestra una sola vez. */
    private void restablecer(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException, SQLException {
        String login = Vista.param(req, "login");
        List<String> errores = new ArrayList<>();
        if (usuarios.buscar(login).isEmpty()) {
            errores.add("El usuario «" + login + "» no existe.");
        } else if (login.equalsIgnoreCase(Vista.sesion(req).login())) {
            errores.add("Para cambiar su propia clave use la opción «Cambiar clave».");
        }
        if (errores.isEmpty()) {
            String nueva = usuarios.restablecerClave(login);
            AutenticacionBD.reiniciarIntentos(login);
            req.getSession().setAttribute("credenciales", new Credenciales(login, nueva));
            Vista.avisar(req, "Clave de «" + login + "» restablecida. Deberá cambiarla en su próximo ingreso.");
            Vista.redirigir(req, resp, "usuarios");
            return;
        }
        req.setAttribute("errores", errores);
        usuarios.buscar(login).ifPresent(u -> req.setAttribute("usuario", u));
        mostrar(req, resp, "");
    }

    // ---------------------------------------------------------------- vista

    private void mostrar(HttpServletRequest req, HttpServletResponse resp, String q)
            throws ServletException, IOException, SQLException {
        req.setAttribute("q", q);
        req.setAttribute("lista", usuarios.listar(q));
        req.setAttribute("estados", heladeria.estados());
        if (Boolean.TRUE.equals(req.getAttribute("nuevo"))) {
            List<Opcion> personas = usuarios.personasSinUsuario();
            req.setAttribute("personas", personas);
        }
        Vista.mostrar(req, resp, "frmusuarios");
    }
}
