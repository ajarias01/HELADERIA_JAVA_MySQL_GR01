package ec.edu.monster.controlador;

import ec.edu.monster.modelo.CatalogoCarta;
import ec.edu.monster.modelo.CatalogoHeladeria;
import ec.edu.monster.modelo.Configuracion;
import ec.edu.monster.modelo.Opcion;
import ec.edu.monster.modelo.Producto;
import ec.edu.monster.modelo.ReglaNegocioException;
import ec.edu.monster.modelo.TipoCarta;
import ec.edu.monster.modelo.Validaciones;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;
import java.io.IOException;
import java.math.BigDecimal;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

/**
 * CU-09 Sabores (/sabores), CU-10 Tipos de cono (/conos) y CU-11 Complementos (/complementos).
 * Un solo servlet atiende los tres porque la estructura es idéntica.
 * GET ?q=texto | ?nuevo | ?editar=COD     POST accion=guardar (multipart) | accion=estado
 */
@WebServlet(urlPatterns = {"/sabores", "/conos", "/complementos"})
@MultipartConfig(maxFileSize = 10 * 1024 * 1024, maxRequestSize = 12 * 1024 * 1024)
public class CartaServlet extends HttpServlet {

    private final CatalogoCarta carta = new CatalogoCarta();
    private final CatalogoHeladeria heladeria = new CatalogoHeladeria();

    private static TipoCarta tipo(HttpServletRequest req) {
        return TipoCarta.porRuta(req.getServletPath().substring(1));
    }

    /** Defensa adicional al FiltroAcceso: el perfil debe tener la opción de este mantenimiento. */
    private static boolean permitido(HttpServletRequest req, HttpServletResponse resp, TipoCarta t) throws IOException {
        if (!Vista.sesion(req).puede(t.opcion())) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Su perfil no tiene acceso a esta opción.");
            return false;
        }
        return true;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        TipoCarta t = tipo(req);
        if (!permitido(req, resp, t)) {
            return;
        }
        try {
            String editar = Vista.param(req, "editar");
            if (!editar.isEmpty()) {
                Optional<Producto> p = Validaciones.codigoCarta(editar) ? carta.buscar(t, editar) : Optional.empty();
                if (p.isPresent()) {
                    req.setAttribute("producto", p.get());
                } else {
                    req.setAttribute("errores", List.of("El registro " + editar + " no existe."));
                }
            } else if (req.getParameter("nuevo") != null) {
                req.setAttribute("nuevo", true);
            }
            mostrar(req, resp, t, Vista.param(req, "q"));
        } catch (SQLException e) {
            throw Vista.errorBD(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        TipoCarta t = tipo(req);
        if (!permitido(req, resp, t)) {
            return;
        }
        try {
            if ("estado".equals(req.getParameter("accion"))) {
                cambiarEstado(req, resp, t);
            } else {
                guardar(req, resp, t);
            }
        } catch (SQLException e) {
            throw Vista.errorBD(e);
        }
    }

    // ---------------------------------------------------------------- guardar

    private void guardar(HttpServletRequest req, HttpServletResponse resp, TipoCarta t)
            throws ServletException, IOException, SQLException {
        boolean nuevo = "true".equals(req.getParameter("esNuevo"));
        String codigo = Vista.param(req, "codigo").toUpperCase();
        String descripcion = Validaciones.limpiar(req.getParameter("descripcion"));
        String textoPrecio = Vista.param(req, "precio");
        String estado = Vista.param(req, "estado");

        List<String> errores = new ArrayList<>();
        if (!Validaciones.codigoCarta(codigo)) {
            errores.add("El código debe tener exactamente 3 letras mayúsculas (sin tildes ni números).");
        }
        if (!Validaciones.descripcionProducto(descripcion)) {
            errores.add("La descripción es obligatoria (2 a 50 caracteres: letras, números y signos simples).");
        }
        BigDecimal precio = Validaciones.precio(textoPrecio);
        if (precio == null) {
            errores.add("El precio debe ser mayor que 0, con máximo 2 decimales y no superar 9999,99.");
        }
        if (!estado.equals("A") && !estado.equals("I")) {
            errores.add("Seleccione el estado.");
        }

        Part imagen = req.getPart("imagen");
        boolean traeImagen = imagen != null && imagen.getSize() > 0;
        if (traeImagen) {
            String problema = Imagenes.validar(imagen, "La imagen");
            if (problema != null) {
                errores.add(problema);
            }
        }

        Optional<Producto> existente = Validaciones.codigoCarta(codigo) ? carta.buscar(t, codigo) : Optional.empty();
        if (!nuevo && existente.isEmpty()) {
            errores.add("El registro " + codigo + " ya no existe.");
        }
        String imagenActual = existente.map(Producto::imagen).orElse("default.png");
        Producto enviado = new Producto(codigo, descripcion, precio == null ? BigDecimal.ZERO : precio, imagenActual, estado);

        if (!errores.isEmpty()) {
            req.setAttribute("errores", errores);
            req.setAttribute("producto", enviado);
            req.setAttribute("precioTexto", textoPrecio);
            req.setAttribute("nuevo", nuevo);
            mostrar(req, resp, t, "");
            return;
        }

        String nombreImagen = imagenActual;
        Path archivo = null;
        if (traeImagen) {
            Path carpeta = Configuracion.carpetaCarta().resolve(t.ruta());
            nombreImagen = Imagenes.guardar(imagen, carpeta, codigo.toLowerCase());
            archivo = carpeta.resolve(nombreImagen);
        }
        Producto pr = new Producto(codigo, descripcion, precio, nombreImagen, estado);
        try {
            if (nuevo) {
                carta.crear(t, pr);
            } else {
                carta.actualizar(t, pr);
            }
        } catch (SQLException | ReglaNegocioException e) {
            if (archivo != null) {
                Files.deleteIfExists(archivo);
            }
            if (e instanceof ReglaNegocioException) {
                req.setAttribute("errores", List.of(e.getMessage()));
                req.setAttribute("producto", enviado);
                req.setAttribute("precioTexto", textoPrecio);
                req.setAttribute("nuevo", nuevo);
                mostrar(req, resp, t, "");
                return;
            }
            throw (SQLException) e;
        }
        Vista.avisar(req, "Registro guardado correctamente.");
        Vista.redirigir(req, resp, t.ruta());
    }

    private void cambiarEstado(HttpServletRequest req, HttpServletResponse resp, TipoCarta t)
            throws IOException, SQLException {
        String codigo = Vista.param(req, "codigo");
        String estado = Vista.param(req, "estado");
        if (!Validaciones.codigoCarta(codigo) || !(estado.equals("A") || estado.equals("I"))) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }
        if (carta.cambiarEstado(t, codigo, estado)) {
            Vista.avisar(req, estado.equals("I")
                    ? t.singular() + " " + codigo + " inactivado: ya no aparece en los pedidos."
                    : t.singular() + " " + codigo + " reactivado.");
        }
        String q = Vista.param(req, "q");
        Vista.redirigir(req, resp, t.ruta() + (q.isEmpty() ? "" : "?q=" + URLEncoder.encode(q, StandardCharsets.UTF_8)));
    }

    // ---------------------------------------------------------------- vista

    private void mostrar(HttpServletRequest req, HttpServletResponse resp, TipoCarta t, String q)
            throws ServletException, IOException, SQLException {
        req.setAttribute("tituloPlural", t.plural());
        req.setAttribute("singular", t.singular());
        req.setAttribute("ruta", t.ruta());
        req.setAttribute("q", q);
        req.setAttribute("lista", carta.listar(t, q));
        // ECUD-09: el combobox de estado sale de la base (XEEST_ESTAD); «Bloqueado» solo aplica a usuarios
        List<Opcion> estados = heladeria.estados().stream().filter(e -> !e.codigo().equals("B")).toList();
        req.setAttribute("estados", estados);
        Vista.mostrar(req, resp, "frmcarta");
    }
}
