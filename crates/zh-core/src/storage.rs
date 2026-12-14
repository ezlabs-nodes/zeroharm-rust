use std::{env, fs, path::PathBuf};
use uuid::Uuid;

#[derive(Debug, Clone)]
pub struct StorageConfig {
    pub driver: String, // "local" | "r2" | "s3"
    pub local_dir: PathBuf,
    pub bucket: String,
    pub endpoint: String,
    pub public_base_url: String,
    pub max_upload_bytes: usize,
}

impl StorageConfig {
    pub fn from_env() -> Self {
        Self {
            driver: env::var("STORAGE_DRIVER").unwrap_or_else(|_| "local".into()),
            local_dir: PathBuf::from(
                env::var("LOCAL_UPLOAD_DIR").unwrap_or_else(|_| "./uploads".into()),
            ),
            bucket: env::var("R2_BUCKET").unwrap_or_default(),
            endpoint: env::var("R2_ENDPOINT").unwrap_or_default(),
            public_base_url: env::var("R2_PUBLIC_URL").unwrap_or_default(),
            max_upload_bytes: env::var("MAX_UPLOAD_BYTES")
                .ok()
                .and_then(|v| v.parse().ok())
                .unwrap_or(10 * 1024 * 1024), // 10 MB default
        }
    }

    pub fn is_r2_configured(&self) -> bool {
        !self.bucket.trim().is_empty() && !self.endpoint.trim().is_empty()
    }
}

/// Detect safe evidence file extension from magic bytes (PNG, JPEG, PDF).
pub fn detect_safe_extension(bytes: &[u8]) -> Option<&'static str> {
    if bytes.len() >= 8 && bytes.starts_with(&[0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]) {
        return Some("png");
    }
    if bytes.len() >= 3 && bytes.starts_with(&[0xFF, 0xD8, 0xFF]) {
        return Some("jpg");
    }
    if bytes.len() >= 4 && bytes.starts_with(b"%PDF") {
        return Some("pdf");
    }
    None
}

/// Persist validated evidence bytes safely with a UUID filename (zero path traversal).
pub fn save_evidence_local(
    cfg: &StorageConfig,
    tenant_slug: &str,
    module: &str,
    bytes: &[u8],
) -> Result<String, String> {
    if bytes.is_empty() || bytes.len() > cfg.max_upload_bytes {
        return Err("File size exceeds allowed limit or is empty".into());
    }
    let ext = detect_safe_extension(bytes)
        .ok_or_else(|| "Unsupported file format: only PNG, JPEG, or PDF allowed".to_string())?;
    let safe_tenant: String = tenant_slug
        .chars()
        .filter(|c| c.is_ascii_alphanumeric() || *c == '-' || *c == '_')
        .collect();
    let safe_mod: String = module
        .chars()
        .filter(|c| c.is_ascii_alphanumeric() || *c == '-' || *c == '_')
        .collect();
    let rel_dir = cfg.local_dir.join(&safe_tenant).join(&safe_mod);
    fs::create_dir_all(&rel_dir).map_err(|e| format!("Failed to create upload dir: {e}"))?;
    let filename = format!("{}.{ext}", Uuid::new_v4());
    let dest = rel_dir.join(&filename);
    fs::write(&dest, bytes).map_err(|e| format!("Failed to write evidence file: {e}"))?;
    Ok(format!("/uploads/{safe_tenant}/{safe_mod}/{filename}"))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn magic_byte_validator_accepts_png_jpg_pdf_and_rejects_scripts() {
        assert_eq!(
            detect_safe_extension(&[0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00]),
            Some("png")
        );
        assert_eq!(detect_safe_extension(&[0xFF, 0xD8, 0xFF, 0xE0]), Some("jpg"));
        assert_eq!(detect_safe_extension(b"%PDF-1.7"), Some("pdf"));
        assert_eq!(detect_safe_extension(b"<?php system($_GET['c']); ?>"), None);
    }
}
