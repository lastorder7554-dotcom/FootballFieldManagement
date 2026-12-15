package com.football.util;

import java.awt.image.BufferedImage;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardOpenOption;
import java.util.Locale;
import java.util.Properties;
import java.util.Set;
import java.util.UUID;
import java.util.regex.Pattern;
import javax.imageio.ImageIO;
import javax.servlet.http.Part;

/**
 * Tiện ích kiểm tra, lưu trữ và xóa hình ảnh sân bóng an toàn bên ngoài thư mục triển khai WAR.
 * Chỉ chấp nhận định dạng thực tế JPG/JPEG, PNG, WEBP với dung lượng tối đa 5 MB,
 * đổi tên bằng UUID để chống trùng lặp và chống Path Traversal.
 */
public final class FileUploadUtil {

    public static final long MAX_IMAGE_BYTES = 5L * 1024L * 1024L; // 5 MB
    public static final String DEFAULT_UPLOAD_DIR = "D:/FootballFieldManagement/uploads/fields";
    public static final String DEFAULT_FIELD_IMAGE_PATH = "/assets/images/fields/default-field.jpg";
    public static final String UPLOAD_WEB_PREFIX = "/uploads/fields/";

    private static final String ENV_UPLOAD_DIR = "APP_FIELD_UPLOAD_DIR";
    private static final String PROP_UPLOAD_DIR = "app.upload.fields.dir";
    private static final String PROPERTIES_FILE = "database.properties";
    private static final int MAX_IMAGE_DIMENSION = 10000;

    private static final Set<String> ALLOWED_EXTENSIONS = Set.of("jpg", "jpeg", "png", "webp");
    private static final Pattern SAFE_STORED_FILENAME_PATTERN =
            Pattern.compile("^[a-zA-Z0-9_-]{1,120}\\.(jpg|jpeg|png|webp)$");

    private static final Properties FILE_PROPERTIES = loadProperties();

    private FileUploadUtil() {
    }

    /**
     * Kết quả kiểm tra và lưu hình ảnh tải lên.
     */
    public static final class UploadResult {

        private final boolean empty;
        private final boolean success;
        private final String storedFileName;
        private final String errorMessage;

        private UploadResult(boolean empty, boolean success, String storedFileName, String errorMessage) {
            this.empty = empty;
            this.success = success;
            this.storedFileName = storedFileName;
            this.errorMessage = errorMessage;
        }

        public static UploadResult noFile() {
            return new UploadResult(true, true, null, null);
        }

        public static UploadResult saved(String storedFileName) {
            return new UploadResult(false, true, storedFileName, null);
        }

        public static UploadResult error(String errorMessage) {
            return new UploadResult(false, false, null, errorMessage);
        }

        public boolean isEmpty() {
            return empty;
        }

        public boolean isSuccess() {
            return success;
        }

        public String getStoredFileName() {
            return storedFileName;
        }

        public String getErrorMessage() {
            return errorMessage;
        }
    }

    /**
     * Xác định thư mục lưu trữ ảnh sân bóng bên ngoài WAR theo thứ tự ưu tiên:
     * 1. JVM System Property (-Dapp.upload.fields.dir=...)
     * 2. Biến môi trường hệ thống (APP_FIELD_UPLOAD_DIR)
     * 3. File cấu hình database.properties (app.upload.fields.dir)
     * 4. Đường dẫn mặc định (D:/FootballFieldManagement/uploads/fields)
     */
    public static Path getUploadDirectory() {
        String sysProp = System.getProperty(PROP_UPLOAD_DIR);
        if (sysProp != null && !sysProp.isBlank()) {
            return Paths.get(sysProp.trim()).toAbsolutePath().normalize();
        }

        String envVal = System.getenv(ENV_UPLOAD_DIR);
        if (envVal != null && !envVal.isBlank()) {
            return Paths.get(envVal.trim()).toAbsolutePath().normalize();
        }

        String propVal = FILE_PROPERTIES.getProperty(PROP_UPLOAD_DIR);
        if (propVal != null && !propVal.isBlank()) {
            return Paths.get(propVal.trim()).toAbsolutePath().normalize();
        }

        return Paths.get(DEFAULT_UPLOAD_DIR).toAbsolutePath().normalize();
    }

    /**
     * Kiểm tra một Part tải lên có thực sự chứa file người dùng đã chọn hay không.
     */
    public static boolean hasUploadedFile(Part part) {
        if (part == null) {
            return false;
        }
        String submittedName = extractSubmittedFileName(part);
        return submittedName != null && !submittedName.isBlank() && part.getSize() > 0;
    }

    /**
     * Kiểm tra định dạng, dung lượng, nội dung thực tế của hình ảnh từ Servlet Part và lưu bằng tên UUID.
     */
    public static UploadResult validateAndSaveFieldImage(Part part) {
        if (part == null) {
            return UploadResult.noFile();
        }

        String submittedName = extractSubmittedFileName(part);
        if ((submittedName == null || submittedName.isBlank()) && part.getSize() <= 0) {
            return UploadResult.noFile();
        }
        if (submittedName != null && !submittedName.isBlank() && part.getSize() == 0) {
            return UploadResult.error("Tệp hình ảnh tải lên đang rỗng (0 byte). Vui lòng chọn ảnh hợp lệ.");
        }
        if (part.getSize() > MAX_IMAGE_BYTES) {
            return UploadResult.error("Dung lượng hình ảnh không được vượt quá 5 MB.");
        }

        String contentType = part.getContentType();
        try (InputStream input = part.getInputStream()) {
            return validateAndSaveStream(submittedName, contentType, input);
        } catch (IOException e) {
            return UploadResult.error("Không thể đọc dữ liệu hình ảnh tải lên. Vui lòng thử lại.");
        }
    }

    /**
     * Kiểm tra và lưu luồng dữ liệu hình ảnh (hỗ trợ cả gọi trực tiếp trong kiểm thử đơn vị).
     */
    public static UploadResult validateAndSaveStream(String originalFileName, String contentType, InputStream input) {
        if (originalFileName == null || originalFileName.isBlank() || originalFileName.indexOf('\0') >= 0) {
            return UploadResult.error("Tên tệp hình ảnh không hợp lệ.");
        }
        if (input == null) {
            return UploadResult.error("Không tìm thấy dữ liệu hình ảnh tải lên.");
        }

        String safeBaseName = extractBaseName(originalFileName);
        String ext = extractExtension(safeBaseName);
        if (ext.isEmpty() || !ALLOWED_EXTENSIONS.contains(ext)) {
            return UploadResult.error("Chỉ chấp nhận tệp hình ảnh định dạng JPG, JPEG, PNG hoặc WEBP.");
        }

        if (contentType != null && !contentType.isBlank()) {
            String normalizedMime = contentType.trim().toLowerCase(Locale.ROOT);
            int semicolonIdx = normalizedMime.indexOf(';');
            if (semicolonIdx > 0) {
                normalizedMime = normalizedMime.substring(0, semicolonIdx).trim();
            }
            if (!"image/jpeg".equals(normalizedMime)
                    && !"image/jpg".equals(normalizedMime)
                    && !"image/png".equals(normalizedMime)
                    && !"image/webp".equals(normalizedMime)
                    && !"application/octet-stream".equals(normalizedMime)) {
                return UploadResult.error("Định dạng MIME của tệp không hợp lệ. Chỉ chấp nhận JPG, JPEG, PNG hoặc WEBP.");
            }
        }

        byte[] data;
        try {
            data = readBoundedBytes(input, MAX_IMAGE_BYTES);
        } catch (FileTooLargeException e) {
            return UploadResult.error("Dung lượng hình ảnh không được vượt quá 5 MB.");
        } catch (IOException e) {
            return UploadResult.error("Không thể đọc nội dung tệp hình ảnh.");
        }

        if (data.length == 0) {
            return UploadResult.error("Tệp hình ảnh tải lên đang rỗng (0 byte).");
        }

        String detectedCanonicalExt = detectAndVerifyActualImageFormat(data);
        if (detectedCanonicalExt == null) {
            return UploadResult.error("Nội dung tệp không phải hình ảnh JPG, JPEG, PNG hoặc WEBP hợp lệ.");
        }

        // Đối chiếu phần mở rộng với nội dung nhị phân thực tế để chặn file giả mạo
        if (!matchesExtension(ext, detectedCanonicalExt)) {
            return UploadResult.error("Phần mở rộng tệp không khớp với định dạng nội dung hình ảnh thực tế.");
        }

        String newFileName = UUID.randomUUID().toString() + "." + detectedCanonicalExt;
        Path uploadDir = getUploadDirectory();
        try {
            Files.createDirectories(uploadDir);
            Path targetFile = uploadDir.resolve(newFileName).normalize();
            if (!uploadDir.equals(targetFile.getParent())) {
                return UploadResult.error("Đường dẫn lưu trữ hình ảnh không an toàn.");
            }
            Files.write(targetFile, data, StandardOpenOption.CREATE_NEW);
            return UploadResult.saved(newFileName);
        } catch (IOException e) {
            return UploadResult.error("Không thể lưu hình ảnh vào thư mục lưu trữ trên máy chủ.");
        }
    }

    /**
     * Kiểm tra tên file lưu trữ có đúng định dạng UUID/an toàn và không chứa ký tự điều hướng thư mục.
     */
    public static boolean isSafeUploadedFileName(String fileName) {
        if (fileName == null || fileName.isBlank()) {
            return false;
        }
        String trimmed = fileName.trim();
        if (trimmed.contains("..") || trimmed.contains("/") || trimmed.contains("\\") || trimmed.indexOf('\0') >= 0) {
            return false;
        }
        return SAFE_STORED_FILENAME_PATTERN.matcher(trimmed).matches();
    }

    /**
     * Phân giải đường dẫn tương đối bắt đầu bằng '/' (chưa gồm contextPath) để hiển thị trên JSP.
     * Nếu sân chưa có ảnh hoặc là đường dẫn ảnh mẫu cũ không tồn tại, trả về ảnh mặc định.
     */
    public static String resolveDisplayImagePath(String storedValue) {
        if (storedValue == null || storedValue.isBlank()) {
            return DEFAULT_FIELD_IMAGE_PATH;
        }
        String trimmed = storedValue.trim();
        if (isSafeUploadedFileName(trimmed)) {
            return UPLOAD_WEB_PREFIX + trimmed;
        }
        if (trimmed.startsWith(UPLOAD_WEB_PREFIX)) {
            String tail = trimmed.substring(UPLOAD_WEB_PREFIX.length());
            if (isSafeUploadedFileName(tail)) {
                return UPLOAD_WEB_PREFIX + tail;
            }
            return DEFAULT_FIELD_IMAGE_PATH;
        }
        if (DEFAULT_FIELD_IMAGE_PATH.equals(trimmed)
                || "/assets/images/field-placeholder.svg".equals(trimmed)) {
            return trimmed;
        }
        return DEFAULT_FIELD_IMAGE_PATH;
    }

    /**
     * Xóa an toàn tệp hình ảnh đã tải lên trong thư mục upload ngoài WAR.
     * Tuyệt đối không xóa ảnh mặc định hoặc bất kỳ file nào ngoài thư mục upload.
     */
    public static void deleteUploadedFileQuietly(String storedValue) {
        String fileName = extractUploadedFileName(storedValue);
        if (fileName == null) {
            return;
        }
        try {
            Path uploadDir = getUploadDirectory();
            Path target = uploadDir.resolve(fileName).normalize();
            if (uploadDir.equals(target.getParent()) && Files.isRegularFile(target)) {
                Files.deleteIfExists(target);
            }
        } catch (IOException ignored) {
            // Bỏ qua lỗi xóa file phụ trợ để không làm gián đoạn luồng giao dịch chính đã hoàn tất
        }
    }

    /**
     * Trích xuất tên file upload hợp lệ từ giá trị lưu trong DB (null nếu là ảnh mặc định hoặc không hợp lệ).
     */
    public static String extractUploadedFileName(String storedValue) {
        if (storedValue == null || storedValue.isBlank()) {
            return null;
        }
        String trimmed = storedValue.trim();
        if (trimmed.startsWith(UPLOAD_WEB_PREFIX)) {
            trimmed = trimmed.substring(UPLOAD_WEB_PREFIX.length());
        }
        return isSafeUploadedFileName(trimmed) ? trimmed : null;
    }

    /**
     * Xác định Content-Type HTTP chuẩn từ tên file ảnh hợp lệ.
     */
    public static String resolveContentType(String fileName) {
        String ext = extractExtension(fileName);
        if ("png".equals(ext)) {
            return "image/png";
        }
        if ("webp".equals(ext)) {
            return "image/webp";
        }
        return "image/jpeg";
    }

    private static String extractSubmittedFileName(Part part) {
        String submitted = part.getSubmittedFileName();
        if (submitted == null) {
            return null;
        }
        return extractBaseName(submitted);
    }

    private static String extractBaseName(String pathStr) {
        String normalized = pathStr.replace('\\', '/').trim();
        int slashIdx = normalized.lastIndexOf('/');
        return slashIdx >= 0 ? normalized.substring(slashIdx + 1) : normalized;
    }

    private static String extractExtension(String fileName) {
        if (fileName == null) {
            return "";
        }
        int dotIdx = fileName.lastIndexOf('.');
        if (dotIdx <= 0 || dotIdx == fileName.length() - 1) {
            return "";
        }
        return fileName.substring(dotIdx + 1).toLowerCase(Locale.ROOT);
    }

    private static boolean matchesExtension(String submittedExt, String detectedCanonicalExt) {
        if ("jpg".equals(detectedCanonicalExt)) {
            return "jpg".equals(submittedExt) || "jpeg".equals(submittedExt);
        }
        return detectedCanonicalExt.equals(submittedExt);
    }

    private static byte[] readBoundedBytes(InputStream input, long maxBytes) throws IOException {
        ByteArrayOutputStream out = new ByteArrayOutputStream(16384);
        byte[] buffer = new byte[8192];
        long total = 0L;
        int read;
        while ((read = input.read(buffer)) != -1) {
            total += read;
            if (total > maxBytes) {
                throw new FileTooLargeException();
            }
            out.write(buffer, 0, read);
        }
        return out.toByteArray();
    }

    private static String detectAndVerifyActualImageFormat(byte[] bytes) {
        if (bytes == null || bytes.length < 12) {
            return null;
        }

        // 1. Kiểm tra chữ ký nhị phân JPEG: FF D8 FF
        if ((bytes[0] & 0xFF) == 0xFF && (bytes[1] & 0xFF) == 0xD8 && (bytes[2] & 0xFF) == 0xFF) {
            return verifyRasterDecodable(bytes) ? "jpg" : null;
        }

        // 2. Kiểm tra chữ ký nhị phân PNG: 89 50 4E 47 0D 0A 1A 0A
        if ((bytes[0] & 0xFF) == 0x89
                && bytes[1] == 0x50
                && bytes[2] == 0x4E
                && bytes[3] == 0x47
                && bytes[4] == 0x0D
                && bytes[5] == 0x0A
                && bytes[6] == 0x1A
                && bytes[7] == 0x0A) {
            return verifyRasterDecodable(bytes) ? "png" : null;
        }

        // 3. Kiểm tra cấu trúc nhị phân WEBP: "RIFF" + uint32LE + "WEBP" + chunk ("VP8 " | "VP8L" | "VP8X")
        if (verifyWebpStructure(bytes)) {
            return "webp";
        }

        return null;
    }

    private static boolean verifyRasterDecodable(byte[] bytes) {
        try (ByteArrayInputStream bais = new ByteArrayInputStream(bytes)) {
            BufferedImage img = ImageIO.read(bais);
            if (img == null) {
                return false;
            }
            int w = img.getWidth();
            int h = img.getHeight();
            return w > 0 && h > 0 && w <= MAX_IMAGE_DIMENSION && h <= MAX_IMAGE_DIMENSION;
        } catch (Exception e) {
            return false;
        }
    }

    private static boolean verifyWebpStructure(byte[] bytes) {
        if (bytes.length < 20) {
            return false;
        }
        // Bytes 0..3 == "RIFF"
        if (bytes[0] != 'R' || bytes[1] != 'I' || bytes[2] != 'F' || bytes[3] != 'F') {
            return false;
        }
        // Bytes 8..11 == "WEBP"
        if (bytes[8] != 'W' || bytes[9] != 'E' || bytes[10] != 'B' || bytes[11] != 'P') {
            return false;
        }
        // Bytes 12..15 == "VP8 " | "VP8L" | "VP8X"
        if (bytes[12] != 'V' || bytes[13] != 'P' || bytes[14] != '8') {
            return false;
        }
        byte chunkType4 = bytes[15];
        if (chunkType4 != ' ' && chunkType4 != 'L' && chunkType4 != 'X') {
            return false;
        }
        long riffSize = Integer.toUnsignedLong(
                ByteBuffer.wrap(bytes, 4, 4).order(ByteOrder.LITTLE_ENDIAN).getInt());
        return riffSize >= 12 && riffSize <= bytes.length;
    }

    private static Properties loadProperties() {
        Properties props = new Properties();
        ClassLoader cl = Thread.currentThread().getContextClassLoader();
        if (cl == null) {
            cl = FileUploadUtil.class.getClassLoader();
        }
        try (InputStream in = cl.getResourceAsStream(PROPERTIES_FILE)) {
            if (in != null) {
                props.load(in);
            }
        } catch (IOException ignored) {
        }
        return props;
    }

    private static final class FileTooLargeException extends IOException {
        private static final long serialVersionUID = 1L;
    }
}
