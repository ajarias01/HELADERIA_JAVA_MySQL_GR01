package ec.edu.monster.controlador;

import ec.edu.monster.modelo.CatalogoClientes;
import ec.edu.monster.modelo.Cliente;
import ec.edu.monster.modelo.Configuracion;
import ec.edu.monster.modelo.ReglaNegocioException;
import ec.edu.monster.modelo.Validaciones;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

/** CU-12 Gestionar clientes (DS_ECUD_12): GET /clientes?cedula, POST /clientes (multipart). */
@WebServlet("/clientes")
@MultipartConfig(maxFileSize = 10 * 1024 * 1024, maxRequestSize = 12 * 1024 * 1024)
public class ClientesServlet extends HttpServlet {

    private final CatalogoClientes clientes = new CatalogoClientes();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String cedula = Vista.param(req, "cedula");
        String apellido = Vista.param(req, "apellido");
        req.setAttribute("volver", Vista.param(req, "volver"));
        try {
            if (!cedula.isEmpty()) {
                req.setAttribute("cedula", cedula);
                if (!Validaciones.cedula(cedula)) {
                    req.setAttribute("errores", List.of("La cédula " + cedula + " no es válida."));
                } else {
                    Optional<Cliente> c = clientes.buscar(cedula);
                    if (c.isPresent()) {
                        req.setAttribute("cliente", c.get());
                    } else {
                        req.setAttribute("nuevo", true);
                    }
                }
            } else if (!apellido.isEmpty()) {
                req.setAttribute("apellido", apellido);
                req.setAttribute("lista", clientes.buscarPorApellido(apellido));
            }
        } catch (SQLException e) {
            throw Vista.errorBD(e);
        }
        Vista.mostrar(req, resp, "frmclientes");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if ("estado".equals(req.getParameter("accion"))) {
            cambiarEstado(req, resp);
            return;
        }
        String cedula = Vista.param(req, "cedula");
        String nombres = Validaciones.limpiar(req.getParameter("nombres"));
        String apellidos = Validaciones.limpiar(req.getParameter("apellidos"));
        String email = Vista.param(req, "email").toLowerCase();
        String volver = Vista.param(req, "volver");

        List<String> errores = new ArrayList<>();
        if (!Validaciones.cedula(cedula)) {
            errores.add("La cédula no es válida (10 dígitos, provincia 01-24 y dígito verificador).");
        }
        if (!Validaciones.nombre(nombres)) {
            errores.add("Los nombres son obligatorios: solo letras y espacios, de 2 a 60 caracteres.");
        }
        if (!Validaciones.nombre(apellidos)) {
            errores.add("Los apellidos son obligatorios: solo letras y espacios, de 2 a 60 caracteres.");
        }
        if (!Validaciones.email(email)) {
            errores.add("El correo electrónico no tiene un formato válido.");
        }

        Part foto = req.getPart("foto");
        boolean traeFoto = foto != null && foto.getSize() > 0;
        if (traeFoto) {
            String problema = Imagenes.validar(foto, "La fotografía");
            if (problema != null) {
                errores.add(problema);
            }
        }

        try {
            Optional<Cliente> existente = Validaciones.cedula(cedula) ? clientes.buscar(cedula) : Optional.empty();
            if (existente.isEmpty() && !traeFoto) {
                errores.add("La fotografía es obligatoria al registrar un cliente nuevo.");
            }
            Cliente enviado = new Cliente(cedula, nombres, apellidos, email,
                    existente.map(Cliente::foto).orElse("default.png"),
                    existente.map(Cliente::estado).orElse("A"));
            if (!errores.isEmpty()) {
                req.setAttribute("errores", errores);
                req.setAttribute("cedula", cedula);
                req.setAttribute("volver", volver);
                req.setAttribute("cliente", enviado);
                req.setAttribute("nuevo", existente.isEmpty());
                Vista.mostrar(req, resp, "frmclientes");
                return;
            }

            String nombreFoto = enviado.foto();
            Path archivo = null;
            if (traeFoto) {
                nombreFoto = Imagenes.guardar(foto, Configuracion.carpetaFotos(), cedula);
                archivo = Configuracion.carpetaFotos().resolve(nombreFoto);
            }
            Cliente c = new Cliente(cedula, nombres, apellidos, email, nombreFoto, existente.map(Cliente::estado).orElse("A"));
            try {
                if (existente.isPresent()) {
                    clientes.actualizar(c);
                } else {
                    clientes.registrar(c);
                }
            } catch (SQLException | ReglaNegocioException e) {
                if (archivo != null) {
                    Files.deleteIfExists(archivo);
                }
                throw e;
            }
            Vista.avisar(req, existente.isPresent() ? "Cliente actualizado." : "Cliente registrado.");
            if ("pedido".equals(volver)) {
                Vista.redirigir(req, resp, "pedidos?nuevo&cedula=" + URLEncoder.encode(cedula, StandardCharsets.UTF_8));
            } else {
                Vista.redirigir(req, resp, "clientes?cedula=" + URLEncoder.encode(cedula, StandardCharsets.UTF_8));
            }
        } catch (ReglaNegocioException e) {
            req.setAttribute("errores", List.of(e.getMessage()));
            req.setAttribute("cedula", cedula);
            Vista.mostrar(req, resp, "frmclientes");
        } catch (SQLException e) {
            throw Vista.errorBD(e);
        }
    }

    /** ECUD-12 flujo alterno 3: inactivar o reactivar sin borrar el registro. */
    private void cambiarEstado(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!Vista.sesion(req).puede("2B1")) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Su perfil no puede inactivar clientes.");
            return;
        }
        String cedula = Vista.param(req, "cedula");
        String estado = Vista.param(req, "estado");
        if (!Validaciones.cedula(cedula) || !(estado.equals("A") || estado.equals("I"))) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }
        try {
            if (clientes.cambiarEstado(cedula, estado)) {
                Vista.avisar(req, estado.equals("I") ? "Cliente inactivado." : "Cliente reactivado.");
            }
        } catch (SQLException e) {
            throw Vista.errorBD(e);
        }
        Vista.redirigir(req, resp, "clientes?cedula=" + cedula);
    }
}
