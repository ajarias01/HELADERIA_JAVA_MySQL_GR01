package ec.edu.monster.modelo;

import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.security.spec.InvalidKeySpecException;
import java.util.Base64;
import java.util.HexFormat;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;


public final class Seguridad {

    public static final int ITERACIONES = 210_000;
    public static final int BITS = 256;
    private static final SecureRandom AZAR = new SecureRandom();
    private static final HexFormat HEX = HexFormat.of();

    private Seguridad() {
    }

    public static String nuevoSalt() {
        byte[] salt = new byte[16];
        AZAR.nextBytes(salt);
        return HEX.formatHex(salt);
    }

    public static String derivar(String clave, String saltHex) {
        PBEKeySpec spec = new PBEKeySpec(clave.toCharArray(), HEX.parseHex(saltHex), ITERACIONES, BITS);
        try {
            byte[] hash = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(spec).getEncoded();
            return HEX.formatHex(hash);
        } catch (NoSuchAlgorithmException | InvalidKeySpecException e) {
            throw new IllegalStateException("PBKDF2 no disponible", e);
        } finally {
            spec.clearPassword();
        }
    }

    /** Compara en tiempo constante para no filtrar información por tiempos de respuesta. */
    public static boolean coincide(String clave, String saltHex, String hashHex) {
        String calculado = derivar(clave, saltHex);
        return MessageDigest.isEqual(calculado.getBytes(), hashHex.toLowerCase().getBytes());
    }

    /** Token aleatorio para el anti-CSRF (RN-024). */
    public static String token() {
        byte[] b = new byte[32];
        AZAR.nextBytes(b);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(b);
    }
}

