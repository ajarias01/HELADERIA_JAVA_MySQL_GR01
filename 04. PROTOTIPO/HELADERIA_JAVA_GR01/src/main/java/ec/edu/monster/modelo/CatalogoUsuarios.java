package ec.edu.monster.modelo;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/** Operaciones sobre XEUSU_USUAR. En esta iteración: CU-05 Cambiar clave. */
public class CatalogoUsuarios {

    /**
     * Cambia la clave con nuevo salt y nuevo hash, y marca FECMOD = NOW() (deja de ser temporal).
     * XEUSU_PASWD es la PK y XEUXP_USUPE la referencia con ON UPDATE CASCADE,
     * así que al actualizar el usuario la asignación de perfiles se actualiza sola.
     *
     * @return false si la clave actual no es correcta
     */
    public boolean cambiarClave(String login, String actual, String nueva) throws SQLException {
        try (Connection cn = ConexionBD.obtener()) {
            cn.setAutoCommit(false);
            try {
                String hash;
                String salt;
                try (PreparedStatement ps = cn.prepareStatement(
                        "SELECT XEUSU_PASWD, XEUSU_SALT FROM xeusu_usuar WHERE XEUSU_LOGIN = ? FOR UPDATE")) {
                    ps.setString(1, login);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            cn.rollback();
                            return false;
                        }
                        hash = rs.getString(1);
                        salt = rs.getString(2);
                    }
                }
                if (!Seguridad.coincide(actual, salt, hash)) {
                    cn.rollback();
                    return false;
                }
                String nuevoSalt = Seguridad.nuevoSalt();
                try (PreparedStatement ps = cn.prepareStatement(
                        "UPDATE xeusu_usuar SET XEUSU_PASWD = ?, XEUSU_SALT = ?, XEUSU_FECMOD = NOW() "
                        + "WHERE XEUSU_LOGIN = ?")) {
                    ps.setString(1, Seguridad.derivar(nueva, nuevoSalt));
                    ps.setString(2, nuevoSalt);
                    ps.setString(3, login);
                    ps.executeUpdate();
                }
                cn.commit();
                return true;
            } catch (SQLException | RuntimeException e) {
                cn.rollback();
                throw e;
            }
        }
    }
}
