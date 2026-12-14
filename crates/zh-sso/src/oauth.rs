use rand::Rng;
use sha2::{Digest, Sha256};
use std::env;

#[derive(Debug, Clone)]
pub struct OAuthProviderConfig {
    pub google_client_id: String,
    pub google_redirect_uri: String,
    pub microsoft_client_id: String,
    pub microsoft_tenant_id: String,
    pub microsoft_redirect_uri: String,
}

impl OAuthProviderConfig {
    pub fn from_env() -> Self {
        Self {
            google_client_id: env::var("GOOGLE_CLIENT_ID").unwrap_or_default(),
            google_redirect_uri: env::var("GOOGLE_REDIRECT_URI").unwrap_or_default(),
            microsoft_client_id: env::var("MICROSOFT_CLIENT_ID").unwrap_or_default(),
            microsoft_tenant_id: env::var("MICROSOFT_TENANT_ID")
                .unwrap_or_else(|_| "common".into()),
            microsoft_redirect_uri: env::var("MICROSOFT_REDIRECT_URI").unwrap_or_default(),
        }
    }

    pub fn google_auth_url(&self, state: &str) -> Option<String> {
        if self.google_client_id.trim().is_empty() || self.google_redirect_uri.trim().is_empty() {
            return None;
        }
        Some(format!(
            "https://accounts.google.com/o/oauth2/v2/auth?client_id={}&redirect_uri={}&response_type=code&scope=openid%20email%20profile&state={}",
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
            "https://login.microsoftonline.com/{}/oauth2/v2.0/authorize?client_id={}&redirect_uri={}&response_type=code&scope=openid%20email%20profile&state={}",
            url_encode(&self.microsoft_tenant_id),
            url_encode(&self.microsoft_client_id),
            url_encode(&self.microsoft_redirect_uri),
            url_encode(state)
        ))
    }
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
}
