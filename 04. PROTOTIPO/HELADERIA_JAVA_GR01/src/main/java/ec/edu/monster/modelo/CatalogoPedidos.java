package ec.edu.monster.modelo;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Optional;
import java.util.Set;

/** CU-13 Registrar pedido y CU-14 Consultar / anular pedidos (DS_ECUD_13 y 14). */
public class CatalogoPedidos {

    /**
     * Registra el pedido en una transacción (RF-PED-001).
     * Los precios se leen de la base, nunca del navegador (RF-PED-002 / RN-009).
     *
     * @return número del pedido generado
     */
    public int registrar(String cedula, String sabor, String cono, List<String> complementos, String login)
            throws SQLException, ReglaNegocioException {
        // RN-006: sin complementos repetidos
        Set<String> unicos = new LinkedHashSet<>(complementos);
        if (unicos.size() != complementos.size()) {
            throw new ReglaNegocioException("Un complemento no puede repetirse en el mismo pedido.");
        }
        try (Connection cn = ConexionBD.obtener()) {
            cn.setAutoCommit(false);
            try {
                if (!existe(cn, "SELECT 1 FROM vecli_clien WHERE VECLI_CEDULA = ?", cedula)) {
                    throw new ReglaNegocioException("El cliente no está registrado.");
                }
                BigDecimal precioSabor = precioActivo(cn, "hesab_sabor", "HESAB", sabor)
                        .orElseThrow(() -> new ReglaNegocioException("El sabor elegido no está disponible."));
                BigDecimal precioCono = precioActivo(cn, "hetco_tipco", "HETCO", cono)
                        .orElseThrow(() -> new ReglaNegocioException("El tipo de cono elegido no está disponible."));
                List<BigDecimal> preciosComp = new ArrayList<>();
                for (String c : unicos) {
                    preciosComp.add(precioActivo(cn, "hecom_compl", "HECOM", c)
                            .orElseThrow(() -> new ReglaNegocioException("Uno de los complementos ya no está disponible.")));
                }
                Importes imp = Importes.calcular(precioSabor, precioCono, preciosComp, Configuracion.iva());

                int codigo;
                try (PreparedStatement ps = cn.prepareStatement(
                        "INSERT INTO veped_pedid (VECLI_CEDULA, HESAB_CODIGO, HETCO_CODIGO, XEUSU_LOGIN, VEPED_FECHA, "
                        + "VEPED_PRESAB, VEPED_PRECON, VEPED_SUBTOT, VEPED_IVA, VEPED_TOTAL, XEEST_CODIGO) "
                        + "VALUES (?, ?, ?, ?, NOW(), ?, ?, ?, ?, ?, 'A')", Statement.RETURN_GENERATED_KEYS)) {
                    ps.setString(1, cedula);
                    ps.setString(2, sabor);
                    ps.setString(3, cono);
                    ps.setString(4, login);
                    ps.setBigDecimal(5, precioSabor);
                    ps.setBigDecimal(6, precioCono);
                    ps.setBigDecimal(7, imp.subtotal());
                    ps.setBigDecimal(8, imp.iva());
                    ps.setBigDecimal(9, imp.total());
                    ps.executeUpdate();
                    try (ResultSet rs = ps.getGeneratedKeys()) {
                        rs.next();
                        codigo = rs.getInt(1);
                    }
                }
                try (PreparedStatement ps = cn.prepareStatement(
                        "INSERT INTO vedpc_detco (VEPED_CODIGO, HECOM_CODIGO, VEDPC_PRECIO) VALUES (?, ?, ?)")) {
                    int i = 0;
                    for (String c : unicos) {
                        ps.setInt(1, codigo);
                        ps.setString(2, c);
                        ps.setBigDecimal(3, preciosComp.get(i++));
                        ps.addBatch();
                    }
                    ps.executeBatch();
                }
                cn.commit();
                return codigo;
            } catch (SQLException | ReglaNegocioException | RuntimeException e) {
                cn.rollback(); // si falla el detalle se revierte todo el pedido
                throw e;
            }
        }
    }

    private boolean existe(Connection cn, String sql, String valor) throws SQLException {
        try (PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setString(1, valor);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /** tabla y prefijo vienen de constantes internas, nunca del usuario. */
    private Optional<BigDecimal> precioActivo(Connection cn, String tabla, String prefijo, String codigo) throws SQLException {
        String sql = "SELECT " + prefijo + "_PRECIO FROM " + tabla + " WHERE " + prefijo + "_CODIGO = ? AND XEEST_CODIGO = 'A'";
        try (PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setString(1, codigo);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? Optional.of(rs.getBigDecimal(1)) : Optional.empty();
            }
        }
    }

    /** RF-PED-003: resumen con cliente, sabor, cono y complementos con los precios cobrados. */
    public Optional<ResumenPedido> obtener(int codigo) throws SQLException {
        String sql = "SELECT p.VEPED_CODIGO, p.VECLI_CEDULA, p.XEUSU_LOGIN, p.VEPED_FECHA, p.VEPED_PRESAB, p.VEPED_PRECON, "
                + "p.VEPED_SUBTOT, p.VEPED_IVA, p.VEPED_TOTAL, p.XEEST_CODIGO, "
                + "c.VECLI_NOMBRE, c.VECLI_APELLI, c.VECLI_EMAIL, c.VECLI_FOTO, "
                + "s.HESAB_CODIGO, s.HESAB_DESCRI, s.HESAB_PRECIO, s.HESAB_IMAGEN, s.XEEST_CODIGO, "
                + "t.HETCO_CODIGO, t.HETCO_DESCRI, t.HETCO_PRECIO, t.HETCO_IMAGEN, t.XEEST_CODIGO "
                + "FROM veped_pedid p "
                + "JOIN vecli_clien c ON c.VECLI_CEDULA = p.VECLI_CEDULA "
                + "JOIN hesab_sabor s ON s.HESAB_CODIGO = p.HESAB_CODIGO "
                + "JOIN hetco_tipco t ON t.HETCO_CODIGO = p.HETCO_CODIGO "
                + "WHERE p.VEPED_CODIGO = ?";
        List<ResumenPedido> r = ConexionBD.consultar(sql, rs -> {
            Cliente cli = new Cliente(rs.getString(2), rs.getString(11), rs.getString(12), rs.getString(13), rs.getString(14));
            Sabor sab = new Sabor(rs.getString(15), rs.getString(16), rs.getBigDecimal(17), rs.getString(18), rs.getString(19));
            TipoCono con = new TipoCono(rs.getString(20), rs.getString(21), rs.getBigDecimal(22), rs.getString(23), rs.getString(24));
            Pedido ped = new Pedido(rs.getInt(1), cli.cedula(), cli.nombreCompleto(), sab.descripcion(), con.descripcion(),
                    rs.getString(3), rs.getObject(4, LocalDateTime.class),
                    rs.getBigDecimal(7), rs.getBigDecimal(8), rs.getBigDecimal(9), rs.getString(10));
            return new ResumenPedido(ped, cli, sab, rs.getBigDecimal(5), con, rs.getBigDecimal(6), List.of());
        }, codigo);
        if (r.isEmpty()) {
            return Optional.empty();
        }
        List<DetalleComplemento> det = ConexionBD.consultar(
                "SELECT d.VEPED_CODIGO, m.HECOM_CODIGO, m.HECOM_DESCRI, m.HECOM_PRECIO, m.HECOM_IMAGEN, m.XEEST_CODIGO, d.VEDPC_PRECIO "
                + "FROM vedpc_detco d JOIN hecom_compl m ON m.HECOM_CODIGO = d.HECOM_CODIGO "
                + "WHERE d.VEPED_CODIGO = ? ORDER BY m.HECOM_DESCRI",
                rs -> new DetalleComplemento(rs.getInt(1),
                        new Complemento(rs.getString(2), rs.getString(3), rs.getBigDecimal(4), rs.getString(5), rs.getString(6)),
                        rs.getBigDecimal(7)), codigo);
        ResumenPedido base = r.get(0);
        return Optional.of(new ResumenPedido(base.pedido(), base.cliente(), base.sabor(), base.precioSabor(),
                base.tipoCono(), base.precioCono(), det));
    }

    /**
     * RF-PED-004. Si login no es null solo devuelve los pedidos de ese vendedor.
     * estado: "A", "I" o vacío para todos.
     */
    public List<Pedido> buscar(LocalDate desde, LocalDate hasta, String cedula, String estado, String login)
            throws SQLException {
        StringBuilder sql = new StringBuilder(
                "SELECT p.VEPED_CODIGO, p.VECLI_CEDULA, CONCAT(c.VECLI_NOMBRE, ' ', c.VECLI_APELLI), "
                + "s.HESAB_DESCRI, t.HETCO_DESCRI, p.XEUSU_LOGIN, p.VEPED_FECHA, "
                + "p.VEPED_SUBTOT, p.VEPED_IVA, p.VEPED_TOTAL, p.XEEST_CODIGO "
                + "FROM veped_pedid p "
                + "JOIN vecli_clien c ON c.VECLI_CEDULA = p.VECLI_CEDULA "
                + "JOIN hesab_sabor s ON s.HESAB_CODIGO = p.HESAB_CODIGO "
                + "JOIN hetco_tipco t ON t.HETCO_CODIGO = p.HETCO_CODIGO "
                + "WHERE p.VEPED_FECHA >= ? AND p.VEPED_FECHA < ? ");
        List<Object> params = new ArrayList<>();
        params.add(desde.atStartOfDay());
        params.add(hasta.plusDays(1).atStartOfDay());
        if (cedula != null && !cedula.isBlank()) {
            sql.append("AND p.VECLI_CEDULA = ? ");
            params.add(cedula);
        }
        if (estado != null && !estado.isBlank()) {
            sql.append("AND p.XEEST_CODIGO = ? ");
            params.add(estado);
        }
        if (login != null) {
            sql.append("AND p.XEUSU_LOGIN = ? ");
            params.add(login);
        }
        sql.append("ORDER BY p.VEPED_FECHA DESC");
        return ConexionBD.consultar(sql.toString(), rs -> new Pedido(rs.getInt(1), rs.getString(2), rs.getString(3),
                rs.getString(4), rs.getString(5), rs.getString(6), rs.getObject(7, LocalDateTime.class),
                rs.getBigDecimal(8), rs.getBigDecimal(9), rs.getBigDecimal(10), rs.getString(11)), params.toArray());
    }

    /** RN-011: un pedido no se elimina, se anula (estado I). */
    public boolean anular(int codigo) throws SQLException {
        return ConexionBD.ejecutar("UPDATE veped_pedid SET XEEST_CODIGO = 'I' WHERE VEPED_CODIGO = ? AND XEEST_CODIGO = 'A'",
                codigo) == 1;
    }
}
