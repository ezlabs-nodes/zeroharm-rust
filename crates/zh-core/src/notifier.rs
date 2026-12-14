use std::env;

#[derive(Debug, Clone)]
pub struct NotifierConfig {
    pub smtp_host: String,
    pub smtp_port: u16,
    pub smtp_from: String,
    pub whatsapp_api_url: String,
}

impl NotifierConfig {
    pub fn from_env() -> Self {
        Self {
            smtp_host: env::var("SMTP_HOST").unwrap_or_default(),
            smtp_port: env::var("SMTP_PORT")
                .ok()
                .and_then(|v| v.parse().ok())
                .unwrap_or(587),
            smtp_from: env::var("SMTP_FROM").unwrap_or_else(|_| "noreply@zeroharm.tech".into()),
            whatsapp_api_url: env::var("WHATSAPP_API_URL").unwrap_or_default(),
        }
    }

    pub fn smtp_configured(&self) -> bool {
        !self.smtp_host.trim().is_empty()
    }

    pub fn whatsapp_configured(&self) -> bool {
        !self.whatsapp_api_url.trim().is_empty()
    }
}
