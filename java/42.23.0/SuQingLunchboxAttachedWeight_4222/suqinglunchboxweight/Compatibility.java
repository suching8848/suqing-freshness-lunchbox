package suqinglunchboxweight;

import java.io.IOException;
import java.io.InputStream;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.HexFormat;
import zombie.core.Core;

public final class Compatibility {
    private Compatibility() {}

    private static final class Status {
        static final boolean SUPPORTED = verify();
    }

    public static boolean isSupported() {
        return Status.SUPPORTED;
    }

    private static boolean verify() {
        String version = Core.getInstance().getVersionNumber();
        boolean supported = "42.23.0".equals(version)
            && matches("zombie/inventory/InventoryItem.class",
                "c587bc6692e34bbdcd41fdd7b08fa392da84b685e66557602b007f0e41397de5")
            && matches("zombie/inventory/types/InventoryContainer.class",
                "6f3bf14033569202506c7707ccdbe24bf6010136b75d28ae36381e79b9922555");
        System.out.println("[SuQingLunchboxWeight] build=" + version + " verified=" + supported);
        return supported;
    }

    private static boolean matches(String name, String expected) {
        try (InputStream input = Compatibility.class.getClassLoader().getResourceAsStream(name)) {
            if (input == null) return false;
            byte[] digest = MessageDigest.getInstance("SHA-256").digest(input.readAllBytes());
            return expected.equals(HexFormat.of().formatHex(digest));
        } catch (IOException | NoSuchAlgorithmException error) {
            System.err.println("[SuQingLunchboxWeight] class verification failed " + name + " " + error);
            return false;
        }
    }
}
