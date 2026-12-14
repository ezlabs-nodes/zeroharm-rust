use base64::{engine::general_purpose::URL_SAFE_NO_PAD, Engine};
use rand::Rng;
use serde::Deserialize;
use sha2::{Digest, Sha256};
use std::env;

#[derive(Debug, Clone)]
pub struct OAuthProviderConfig {
    pub google_client_id: String,
    pub google_client_secret: String,
    pub google_redirect_uri: String,
    pub microsoft_client_id: String,
    pub microsoft_client_secret: String,
    pub microsoft_tenant_id: String,
    pub microsoft_redirect_uri: String,
}

#[derive(Debug, Clone)]
pub struct OAuthUserProfile {
    pub email: String,
    pub full_name: String,
    pub provider: &'static str,
}

#[derive(Deserialize)]
struct TokenEndpointResponse {
    id_token: Option<String>,
    error_description: Option<String>,
    error: Option<String>,
}

#[derive(Deserialize)]
struct OidcIdClaims {
    email: Option<String>,
    preferred_username: Option<String>,
    upn: Option<String>,
    name: Option<String>,
}

impl OAuthProviderConfig {
    pub fn from_env() -> Self {
        Self {
            google_client_id: env::var("GOOGLE_CLIENT_ID").unwrap_or_default(),
            google_client_secret: env::var("GOOGLE_CLIENT_SECRET").unwrap_or_default(),
            google_redirect_uri: env::var("GOOGLE_REDIRECT_URI")
                .unwrap_or_else(|_| "http://127.0.0.1:8080/auth/google/callback".into()),
            microsoft_client_id: env::var("MICROSOFT_CLIENT_ID").unwrap_or_default(),
            microsoft_client_secret: env::var("MICROSOFT_CLIENT_SECRET").unwrap_or_default(),
            microsoft_tenant_id: env::var("MICROSOFT_TENANT_ID")
                .unwrap_or_else(|_| "common".into()),
            microsoft_redirect_uri: env::var("MICROSOFT_REDIRECT_URI")
                .unwrap_or_else(|_| "http://127.0.0.1:8080/auth/microsoft/callback".into()),
        }
    }

    pub fn google_auth_url(&self, state: &str) -> Option<String> {
        if self.google_client_id.trim().is_empty() || self.google_redirect_uri.trim().is_empty() {
            return None;
        }
        Some(format!(
            "https://accounts.google.com/o/oauth2/v2/auth?client_id={}&redirect_uri={}&response_type=code&scope=openid%20email%20profile&prompt=select_account&state={}",
            url_encode(&self.google_client_id),
            url_encode(&self.google_redirect_uri),
            url_encode(state)
        ))
    }

    pub fn microsoft_auth_url(&self, state: &str) -> Option<String> {
        if self.microsoft_client_id.trim().is_empty()
            || self.microsoft_redirect_uri.trim().is_empty()
        {
            return None;
        }
        Some(format!(
            "https://login.microsoftonline.com/{}/oauth2/v2.0/authorize?client_id={}&redirect_uri={}&response_type=code&scope=openid%20email%20profile&response_mode=query&state={}",
            url_encode(&self.microsoft_tenant_id),
            url_encode(&self.microsoft_client_id),
            url_encode(&self.microsoft_redirect_uri),
            url_encode(state)
        ))
    }

    /// Exchange Google OAuth2 authorization code for verified user email & name via OIDC id_token.
    pub async fn exchange_google_code(&self, code: &str) -> Result<OAuthUserProfile, String> {
        if self.google_client_id.trim().is_empty() || self.google_client_secret.trim().is_empty() {
            return Err("GOOGLE_CLIENT_ID / GOOGLE_CLIENT_SECRET belum diisi di .env".into());
        }
        let client = reqwest::Client::new();
        let resp = client
            .post("https://oauth2.googleapis.com/token")
            .form(&[
                ("code", code),
                ("client_id", self.google_client_id.trim()),
                ("client_secret", self.google_client_secret.trim()),
                ("redirect_uri", self.google_redirect_uri.trim()),
                ("grant_type", "authorization_code"),
            ])
            .send()
            .await
            .map_err(|e| format!("Gagal menghubungi Google OAuth: {e}"))?;

        let parsed: TokenEndpointResponse = resp
            .json()
            .await
            .map_err(|e| format!("Respons token Google tidak valid: {e}"))?;
        let id_token = parsed.id_token.ok_or_else(|| {
            parsed
                .error_description
                .or(parsed.error)
                .unwrap_or_else(|| "Google tidak mengembalikan id_token".into())
        })?;
        decode_oidc_profile(&id_token, "google")
    }

    /// Exchange Microsoft Entra ID / M365 authorization code for user email & name via OIDC id_token.
    pub async fn exchange_microsoft_code(&self, code: &str) -> Result<OAuthUserProfile, String> {
        if self.microsoft_client_id.trim().is_empty()
            || self.microsoft_client_secret.trim().is_empty()
        {
            return Err("MICROSOFT_CLIENT_ID / MICROSOFT_CLIENT_SECRET belum diisi di .env".into());
        }
        let token_url = format!(
            "https://login.microsoftonline.com/{}/oauth2/v2.0/token",
            self.microsoft_tenant_id.trim()
        );
        let client = reqwest::Client::new();
        let resp = client
            .post(&token_url)
            .form(&[
                ("code", code),
                ("client_id", self.microsoft_client_id.trim()),
                ("client_secret", self.microsoft_client_secret.trim()),
                ("redirect_uri", self.microsoft_redirect_uri.trim()),
                ("grant_type", "authorization_code"),
                ("scope", "openid email profile"),
            ])
            .send()
            .await
            .map_err(|e| format!("Gagal menghubungi Microsoft Entra ID: {e}"))?;

        let parsed: TokenEndpointResponse = resp
            .json()
            .await
            .map_err(|e| format!("Respons token Microsoft tidak valid: {e}"))?;
        let id_token = parsed.id_token.ok_or_else(|| {
            parsed
                .error_description
                .or(parsed.error)
                .unwrap_or_else(|| "Microsoft tidak mengembalikan id_token".into())
        })?;
        decode_oidc_profile(&id_token, "microsoft")
    }
}

/// Extract email & display name from the OIDC JWT `id_token` payload received directly over TLS from Google/Microsoft.
pub fn decode_oidc_profile(id_token: &str, provider: &'static str) -> Result<OAuthUserProfile, String> {
    let mut parts = id_token.split('.');
    let _header = parts.next();
    let payload_b64 = parts
        .next()
        .ok_or_else(|| "Format id_token OIDC tidak valid".to_string())?;
    let payload_bytes = URL_SAFE_NO_PAD
        .decode(payload_b64)
        .map_err(|_| "Gagal decode payload id_token OIDC".to_string())?;
    let claims: OidcIdClaims = serde_json::from_slice(&payload_bytes)
        .map_err(|_| "JSON klaim id_token OIDC tidak valid".to_string())?;
    let email = claims
        .email
        .or(claims.preferred_username)
        .or(claims.upn)
        .ok_or_else(|| "Akun SSO tidak memiliki alamat email".to_string())?
        .trim()
        .to_ascii_lowercase();
    let full_name = claims
        .name
        .filter(|s| !s.trim().is_empty())
        .unwrap_or_else(|| email.split('@').next().unwrap_or("User").to_string());
    Ok(OAuthUserProfile {
        email,
        full_name,
        provider,
    })
}

/// Generate a 6-digit numeric OTP for Email / WhatsApp delivery and its SHA-256 hash for storage.
pub fn generate_otp_challenge(salt: &str) -> (String, String) {
    let code: u32 = rand::rngs::OsRng.gen_range(100_000..=999_999);
    let plain = format!("{code:06}");
    let hash = hash_otp(&plain, salt);
    (plain, hash)
}

pub fn hash_otp(plain: &str, salt: &str) -> String {
    let mut hasher = Sha256::new();
    hasher.update(salt.as_bytes());
    hasher.update(b":");
    hasher.update(plain.trim().as_bytes());
    format!("{:x}", hasher.finalize())
}

pub fn verify_otp(plain: &str, salt: &str, expected_hash: &str) -> bool {
    let actual = hash_otp(plain, salt);
    if actual.len() != expected_hash.len() {
        return false;
    }
    let mut diff = 0u8;
    for (a, b) in actual.bytes().zip(expected_hash.bytes()) {
        diff |= a ^ b;
    }
    diff == 0
}

fn url_encode(input: &str) -> String {
    let mut out = String::with_capacity(input.len());
    for b in input.bytes() {
        match b {
            b'A'..=b'Z' | b'a'..=b'z' | b'0'..=b'9' | b'-' | b'_' | b'.' | b'~' => {
                out.push(b as char);
            }
            _ => out.push_str(&format!("%{b:02X}")),
        }
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn otp_challenge_verifies_correctly() {
        let (code, hash) = generate_otp_challenge("user-1");
        assert_eq!(code.len(), 6);
        assert!(verify_otp(&code, "user-1", &hash));
        assert!(!verify_otp("000000", "user-1", &hash) || code == "000000");
        assert!(!verify_otp(&code, "user-2", &hash));
    }

    #[test]
    fn oidc_id_token_decodes_email_and_name() {
        let payload = URL_SAFE_NO_PAD.encode(r#"{"email":"indra@zeroharm.tech","name":"Indra Kusuma"}"#);
        let fake_jwt = format!("eyJhbGciOiJSUzI1NiJ9.{payload}.sig");
        let prof = decode_oidc_profile(&fake_jwt, "google").expect("decode");
        assert_eq!(prof.email, "indra@zeroharm.tech");
        assert_eq!(prof.full_name, "Indra Kusuma");
    }
}
