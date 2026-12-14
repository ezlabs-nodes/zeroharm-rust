use base64::{engine::general_purpose::URL_SAFE_NO_PAD, Engine};
use hmac::{Hmac, Mac};
use serde::{Deserialize, Serialize};
use sha2::Sha256;

type HmacSha256 = Hmac<Sha256>;

/// Signed SSO handoff payload issued by `zeroharm.tech` commercial portal.
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct SsoHandoffClaims {
    pub email: String,
    pub full_name: String,
    pub role: String,
    pub tenant_domain: String,
    pub nonce: String,
    pub exp: i64,
}

pub fn sign_sso_handoff(claims: &SsoHandoffClaims, secret: &str) -> Result<String, String> {
    if secret.trim().is_empty() {
        return Err("SSO_HANDOFF_SECRET is not configured".into());
    }
    let payload_json = serde_json::to_vec(claims).map_err(|e| e.to_string())?;
    let payload_b64 = URL_SAFE_NO_PAD.encode(payload_json);

    let mut mac =
        HmacSha256::new_from_slice(secret.as_bytes()).map_err(|_| "Invalid SSO handoff key")?;
    mac.update(payload_b64.as_bytes());
    let sig_b64 = URL_SAFE_NO_PAD.encode(mac.finalize().into_bytes());
    Ok(format!("{payload_b64}.{sig_b64}"))
}

pub fn verify_sso_handoff(
    token: &str,
    expected_domain: &str,
    secret: &str,
    now_unix: i64,
) -> Result<SsoHandoffClaims, String> {
    if secret.trim().is_empty() {
        return Err("SSO_HANDOFF_SECRET belum dikonfigurasi pada .env".into());
    }
    let (payload_b64, sig_b64) = token
        .trim()
        .split_once('.')
        .ok_or_else(|| "Format token SSO tidak valid".to_string())?;
    let sig = URL_SAFE_NO_PAD
        .decode(sig_b64)
        .map_err(|_| "Signature SSO tidak valid".to_string())?;

    let mut mac = HmacSha256::new_from_slice(secret.as_bytes())
        .map_err(|_| "Kunci SSO tidak valid".to_string())?;
    mac.update(payload_b64.as_bytes());
    mac.verify_slice(&sig)
        .map_err(|_| "Verifikasi tanda tangan SSO gagal".to_string())?;

    let payload_bytes = URL_SAFE_NO_PAD
        .decode(payload_b64)
        .map_err(|_| "Payload SSO tidak valid".to_string())?;
    let claims: SsoHandoffClaims = serde_json::from_slice(&payload_bytes)
        .map_err(|_| "JSON klaim SSO tidak valid".to_string())?;

    if claims.exp < now_unix {
        return Err("Token SSO sudah kedaluwarsa".into());
    }
    if !claims
        .tenant_domain
        .trim()
        .eq_ignore_ascii_case(expected_domain.trim())
    {
        return Err("Domain tenant pada token SSO tidak cocok".into());
    }
    Ok(claims)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn sso_handoff_sign_and_verify() {
        let claims = SsoHandoffClaims {
            email: "hse@tambang.co.id".into(),
            full_name: "Hendra Wijaya".into(),
            role: "HSE Manager".into(),
            tenant_domain: "ohs.tambang.co.id".into(),
            nonce: "n-12345".into(),
            exp: 2_000_000_000,
        };
        let token = sign_sso_handoff(&claims, "shared-secret-key").expect("sign");
        let ok = verify_sso_handoff(&token, "ohs.tambang.co.id", "shared-secret-key", 1_900_000_000)
            .expect("verify");
        assert_eq!(ok.email, "hse@tambang.co.id");

        assert!(verify_sso_handoff(&token, "other.co.id", "shared-secret-key", 1_900_000_000).is_err());
        assert!(verify_sso_handoff(&token, "ohs.tambang.co.id", "shared-secret-key", 2_000_000_001).is_err());
    }
}
