package ec.edu.monster.controlador;

import ec.edu.monster.modelo.CatalogoClientes;
import ec.edu.monster.modelo.Cliente;
import ec.edu.monster.modelo.Configuracion;
import ec.edu.monster.modelo.ReglaNegocioException;
import ec.edu.monster.modelo.TipoDocumento;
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

/**
 * CU-12 Gestionar clientes (ECUD-12). Siempre se muestran todos los clientes; la búsqueda solo filtra.
 * GET /clientes?doc=&nombre=&estado= | ?nuevo | ?editar=CLI-000001      POST accion=guardar (multipart) | estado
 */
@WebServlet("/clientes")
@MultipartConfig(maxFileSize = 10 * 1024 * 1024, maxRequestSize = 12 * 1024 * 1024)
public class ClientesServlet extends HttpServlet {

    private final CatalogoClientes clientes = new CatalogoClientes();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setAttribute("volver", Vista.param(req, "volver"));
            String editar = Vista.param(req, "editar");
            if (!editar.isEmpty()) {
                Optional<Cliente> c = editar.matches("CLI-\\d{6}") ? clientes.buscar(editar) : Optional.empty();
                if (c.isPresent()) {
                    req.setAttribute("cliente", c.get());
                } else {
                    req.setAttribute("errores", List.of("El cliente «" + editar + "» no existe."));
                }
            } else if (req.getParameter("nuevo") != null) {
                req.setAttribute("nuevo", true);
            }
            mostrar(req, resp, Vista.param(req, "doc"), Vista.param(req, "nombre"), Vista.param(req, "estado"));
        } catch (SQLException e) {
            throw Vista.errorBD(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            if ("estado".equals(req.getParameter("accion"))) {
                cambiarEstado(req, resp);
            } else {
                guardar(req, resp);
            }
        } catch (SQLException e) {
            throw Vista.errorBD(e);
        }
    }

    // ---------------------------------------------------------------- guardar

    private void guardar(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException, SQLException {
        boolean nuevo = "true".equals(req.getParameter("esNuevo"));
        String codigo = Vista.param(req, "codigo");
        String tipo = Vista.param(req, "tipoDocumento");
        String numero = Vista.param(req, "numeroDocumento").toUpperCase();
        String nombres = Validaciones.limpiar(req.getParameter("nombres"));
        String apellidos = Validaciones.limpiar(req.getParameter("apellidos"));
        String email = Vista.param(req, "email").toLowerCase();
        String volver = Vista.param(req, "volver");

        List<String> errores = new ArrayList<>();
        TipoDocumento td = TipoDocumento.de(tipo);
        if (td == null) {
            errores.add("Seleccione el tipo de documento.");
        } else if (td != TipoDocumento.NINGUNO) {
            String problema = td.validar(numero);
            if (problema != null) {
                errores.add(problema);
            }
        }
        if (td == TipoDocumento.NINGUNO) {
            numero = "";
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

        Optional<Cliente> existente = Optional.empty();
        if (!nuevo) {
            existente = codigo.matches("CLI-\\d{6}") ? clientes.buscar(codigo) : Optional.empty();
            if (existente.isEmpty()) {
                errores.add("El cliente ya no existe.");
            }
        } else if (!traeFoto) {
            errores.add("La fotografía es obligatoria al registrar un cliente nuevo.");
        }
        String fotoActual = existente.map(Cliente::foto).orElse("default.png");
        String estado = existente.map(Cliente::estado).orElse("A");
        String tipoGuardado = td == null ? TipoDocumento.NINGUNO.codigo() : td.codigo();

        if (errores.isEmpty()) {
            String nombreFoto = fotoActual;
            Path archivo = null;
            if (traeFoto) {
                nombreFoto = Imagenes.guardar(foto, Configuracion.carpetaFotos(), nuevo ? "CLI" : codigo);
                archivo = Configuracion.carpetaFotos().resolve(nombreFoto);
            }
            Cliente c = new Cliente(codigo, tipoGuardado, numero, nombres, apellidos, email, nombreFoto, estado);
            try {
                String codigoFinal = codigo;
                if (nuevo) {
                    codigoFinal = clientes.crear(c);
                    Vista.avisar(req, "Cliente registrado con el código " + codigoFinal + ".");
                } else {
                    clientes.actualizar(c);
                    Vista.avisar(req, "Cliente actualizado.");
                }
                if (traeFoto && !fotoActual.equals("default.png")) {
                    Files.deleteIfExists(Configuracion.carpetaFotos().resolve(fotoActual));
                }
                if ("pedido".equals(volver)) {
                    Vista.redirigir(req, resp, "pedidos?nuevo&cliente=" + URLEncoder.encode(codigoFinal, StandardCharsets.UTF_8));
                } else {
                    Vista.redirigir(req, resp, "clientes");
                }
                return;
            } catch (ReglaNegocioException e) {
                errores.add(e.getMessage());
                if (archivo != null) {
                    Files.deleteIfExists(archivo);
                }
            } catch (SQLException e) {
                if (archivo != null) {
                    Files.deleteIfExists(archivo);
                }
                throw e;
            }
        }
        req.setAttribute("errores", errores);
        req.setAttribute("nuevo", nuevo);
        req.setAttribute("volver", volver);
        req.setAttribute("cliente", new Cliente(codigo, tipoGuardado, numero, nombres, apellidos, email, fotoActual, estado));
        mostrar(req, resp, "", "", "");
    }

    /** ECUD-12 flujo alterno: inactivar o reactivar sin borrar el registro. */
    private void cambiarEstado(HttpServletRequest req, HttpServletResponse resp) throws IOException, SQLException {
        if (!Vista.sesion(req).puede("2B1")) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Su perfil no puede inactivar clientes.");
            return;
        }
        String codigo = Vista.param(req, "codigo");
        String estado = Vista.param(req, "estado");
        if (!codigo.matches("CLI-\\d{6}") || !(estado.equals("A") || estado.equals("I"))) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }
        if (clientes.cambiarEstado(codigo, estado)) {
            Vista.avisar(req, estado.equals("I") ? "Cliente " + codigo + " inactivado." : "Cliente " + codigo + " reactivado.");
        }
        Vista.redirigir(req, resp, "clientes");
    }

    private void mostrar(HttpServletRequest req, HttpServletResponse resp, String doc, String nombre, String estado)
            throws ServletException, IOException, SQLException {
        req.setAttribute("doc", doc);
        req.setAttribute("nombre", nombre);
        req.setAttribute("estado", estado.matches("[AI]?") ? estado : "");
        req.setAttribute("lista", clientes.listar(doc, nombre, estado));
        req.setAttribute("tiposDocumento", TipoDocumento.opciones());
        Vista.mostrar(req, resp, "frmclientes");
    }
}
