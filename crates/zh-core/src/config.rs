use std::env;

#[derive(Debug, Clone)]
pub struct AppConfig {
    pub app_name: String,
    pub app_env: String,
    pub host: String,
    pub port: u16,
    pub domain: String,
    pub database_url: String,
    pub session_secret: String,
    pub license_public_key_b64: String,
    pub license_file_path: String,
    pub sso_handoff_secret: String,
}

impl AppConfig {
    pub fn from_env() -> Self {
        let _ = dotenvy::dotenv();
        Self {
            app_name: env::var("APP_NAME").unwrap_or_else(|_| "ZeroHarm Enterprise Suite".into()),
            app_env: env::var("APP_ENV").unwrap_or_else(|_| "development".into()),
            host: env::var("APP_HOST").unwrap_or_else(|_| "127.0.0.1".into()),
            port: env::var("APP_PORT")
                .ok()
                .and_then(|v| v.parse().ok())
                .unwrap_or(8080),
            domain: env::var("APP_DOMAIN").unwrap_or_else(|_| "localhost".into()),
            database_url: env::var("DATABASE_URL").unwrap_or_default(),
            session_secret: env::var("SESSION_SECRET")
                .unwrap_or_else(|_| "dev-only-change-before-production-secret-key".into()),
            license_public_key_b64: env::var("LICENSE_PUBLIC_KEY_B64").unwrap_or_default(),
            license_file_path: env::var("LICENSE_FILE_PATH")
                .unwrap_or_else(|_| "./license.zhlic".into()),
            sso_handoff_secret: env::var("SSO_HANDOFF_SECRET").unwrap_or_default(),
        }
    }

    pub fn bind_addr(&self) -> String {
        format!("{}:{}", self.host, self.port)
    }
}
