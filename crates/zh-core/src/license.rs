use base64::{engine::general_purpose::STANDARD as B64, Engine};
use chrono::{DateTime, Duration, Utc};
use ed25519_dalek::{Signature, Signer, SigningKey, Verifier, VerifyingKey};
use rand::rngs::OsRng;
use serde::{Deserialize, Serialize};
use thiserror::Error;

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "SCREAMING_SNAKE_CASE")]
pub enum LicenseType {
    Trial,
    Subscription,
    Perpetual,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct LicensePayload {
    pub license_id: String,
    pub client_name: String,
    pub license_type: LicenseType,
    pub bound_domains: Vec<String>,
    pub bound_machine_hash: Option<String>,
    pub enabled_modules: Vec<String>,
    pub max_sites: u32,
    pub issued_at: DateTime<Utc>,
    pub expires_at: Option<DateTime<Utc>>,
    pub amc_expires_at: Option<DateTime<Utc>>,
    pub grace_period_days: i64,
    pub offline_tolerant: bool,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct LicenseEnvelope {
    pub payload: LicensePayload,
    pub signature_ed25519: String,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum LicenseStatus {
    /// Fully active with > 30 days remaining (or Perpetual).
    Active,
    /// Active, within 30 days of expiration — show polite Admin-only renewal notice.
    RenewalSoon { days_remaining: i64 },
    /// Expired within grace period (e.g. 7 days) — full operation continues for frontline safety.
    GracePeriod { days_overdue: i64, grace_days_left: i64 },
    /// Past grace period — read-only & full SQL/CSV/PDF export allowed, new writes paused.
    ReadOnlyLock { days_overdue: i64 },
    /// Missing or unconfigured license (development/unactivated mode).
    Unactivated,
}

#[derive(Debug, Error)]
pub enum LicenseError {
    #[error("Invalid Ed25519 public key")]
    InvalidPublicKey,
    #[error("Invalid license JSON format: {0}")]
    InvalidFormat(String),
    #[error("Cryptographic signature verification failed (license tampered or untrusted)")]
    InvalidSignature,
    #[error("Domain '{0}' is not authorized by this license")]
    DomainMismatch(String),
    #[error("Machine fingerprint mismatch for On-Premise license")]
    MachineMismatch,
}

#[derive(Debug, Clone)]
pub struct LicenseVerifier {
    public_key: VerifyingKey,
}

impl LicenseVerifier {
    pub fn from_base64(pub_b64: &str) -> Result<Self, LicenseError> {
        let bytes = B64
            .decode(pub_b64.trim())
            .map_err(|_| LicenseError::InvalidPublicKey)?;
        let arr: [u8; 32] = bytes
            .try_into()
            .map_err(|_| LicenseError::InvalidPublicKey)?;
        let public_key =
            VerifyingKey::from_bytes(&arr).map_err(|_| LicenseError::InvalidPublicKey)?;
        Ok(Self { public_key })
    }

    pub fn verify_envelope(
        &self,
        raw_json: &str,
        current_domain: &str,
        current_machine_hash: Option<&str>,
        now: DateTime<Utc>,
    ) -> Result<(LicensePayload, LicenseStatus), LicenseError> {
        let clean_json = raw_json.trim_start_matches('\u{feff}').trim();
        let envelope: LicenseEnvelope = serde_json::from_str(clean_json)
            .map_err(|e| LicenseError::InvalidFormat(e.to_string()))?;

        let canonical_payload = serde_json::to_vec(&envelope.payload)
            .map_err(|e| LicenseError::InvalidFormat(e.to_string()))?;
        let sig_bytes = B64
            .decode(envelope.signature_ed25519.trim())
            .map_err(|_| LicenseError::InvalidSignature)?;
        let sig_arr: [u8; 64] = sig_bytes
            .try_into()
            .map_err(|_| LicenseError::InvalidSignature)?;
        let signature = Signature::from_bytes(&sig_arr);

        self.public_key
            .verify(&canonical_payload, &signature)
            .map_err(|_| LicenseError::InvalidSignature)?;

        // Domain Lock verification (localhost allowed only if explicitly bound)
        let domain_norm = current_domain.trim().to_ascii_lowercase();
        let domain_ok = envelope
            .payload
            .bound_domains
            .iter()
            .any(|d| d.trim().eq_ignore_ascii_case(&domain_norm));
        if !domain_ok {
            return Err(LicenseError::DomainMismatch(domain_norm));
        }

        // Optional On-Premise Machine Fingerprint verification
        if let Some(expected_hash) = &envelope.payload.bound_machine_hash {
            if !expected_hash.trim().is_empty() {
                match current_machine_hash {
                    Some(actual) if actual.eq_ignore_ascii_case(expected_hash.trim()) => {}
                    _ => return Err(LicenseError::MachineMismatch),
                }
            }
        }

        let status = evaluate_lifecycle(&envelope.payload, now);
        Ok((envelope.payload, status))
    }
}

pub fn evaluate_lifecycle(payload: &LicensePayload, now: DateTime<Utc>) -> LicenseStatus {
    let Some(expires_at) = payload.expires_at else {
        return LicenseStatus::Active; // Perpetual license
    };

    if now <= expires_at {
        let days_remaining = (expires_at - now).num_days();
        if days_remaining <= 30 {
            return LicenseStatus::RenewalSoon { days_remaining };
        }
        return LicenseStatus::Active;
    }

    let grace_days = payload.grace_period_days.max(0);
    let grace_deadline = expires_at + Duration::days(grace_days);
    let days_overdue = (now - expires_at).num_days().max(1);

    if now <= grace_deadline {
        let grace_days_left = (grace_deadline - now).num_days().max(0);
        LicenseStatus::GracePeriod {
            days_overdue,
            grace_days_left,
        }
    } else {
        LicenseStatus::ReadOnlyLock { days_overdue }
    }
}

/// Generate a fresh Ed25519 keypair (private_b64, public_b64) for ZeroHarmTech License Issuer.
pub fn generate_keypair_b64() -> (String, String) {
    let mut csprng = OsRng;
    let signing = SigningKey::generate(&mut csprng);
    let verifying = signing.verifying_key();
    (
        B64.encode(signing.to_bytes()),
        B64.encode(verifying.to_bytes()),
    )
}

/// Sign a LicensePayload with ZeroHarmTech's Ed25519 private key.
pub fn sign_license(payload: LicensePayload, private_b64: &str) -> Result<LicenseEnvelope, LicenseError> {
    let bytes = B64
        .decode(private_b64.trim())
        .map_err(|_| LicenseError::InvalidPublicKey)?;
    let arr: [u8; 32] = bytes
        .try_into()
        .map_err(|_| LicenseError::InvalidPublicKey)?;
    let signing = SigningKey::from_bytes(&arr);
    let canonical = serde_json::to_vec(&payload)
        .map_err(|e| LicenseError::InvalidFormat(e.to_string()))?;
    let sig = signing.sign(&canonical);
    Ok(LicenseEnvelope {
        payload,
        signature_ed25519: B64.encode(sig.to_bytes()),
    })
}

impl LicensePayload {
    pub fn has_module(&self, module_slug: &str) -> bool {
        self.enabled_modules
            .iter()
            .any(|m| m.eq_ignore_ascii_case(module_slug))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn ed25519_sign_verify_and_tamper_detection() {
        let (priv_b64, pub_b64) = generate_keypair_b64();
        let now = Utc::now();
        let payload = LicensePayload {
            license_id: "ZH-LIC-2026-0001".into(),
            client_name: "PT Tambang Nusantara Tbk".into(),
            license_type: LicenseType::Subscription,
            bound_domains: vec!["ohs.tambang.co.id".into(), "localhost".into()],
            bound_machine_hash: None,
            enabled_modules: vec!["ohs".into(), "hrms".into(), "csms".into()],
            max_sites: 5,
            issued_at: now,
            expires_at: Some(now + Duration::days(365)),
            amc_expires_at: Some(now + Duration::days(365)),
            grace_period_days: 7,
            offline_tolerant: true,
        };

        let env = sign_license(payload, &priv_b64).expect("sign");
        let raw = serde_json::to_string(&env).expect("json");
        let verifier = LicenseVerifier::from_base64(&pub_b64).expect("verifier");

        let (verified, status) = verifier
            .verify_envelope(&raw, "ohs.tambang.co.id", None, now)
            .expect("valid");
        assert_eq!(status, LicenseStatus::Active);
        assert!(verified.has_module("ohs"));
        assert!(!verified.has_module("ops"));

        // Tamper 1 character -> MUST fail
        let tampered = raw.replace("PT Tambang Nusantara Tbk", "PT Bajakan Nusantara Tbk");
        assert!(matches!(
            verifier.verify_envelope(&tampered, "ohs.tambang.co.id", None, now),
            Err(LicenseError::InvalidSignature)
        ));

        // Wrong domain -> MUST fail
        assert!(matches!(
            verifier.verify_envelope(&raw, "evil.example.com", None, now),
            Err(LicenseError::DomainMismatch(_))
        ));

        // Grace period (3 days past expiry) -> GracePeriod
        let (_, grace) = verifier
            .verify_envelope(&raw, "ohs.tambang.co.id", None, now + Duration::days(368))
            .expect("grace");
        assert!(matches!(grace, LicenseStatus::GracePeriod { .. }));

        // Past grace period (10 days past expiry) -> ReadOnlyLock
        let (_, locked) = verifier
            .verify_envelope(&raw, "ohs.tambang.co.id", None, now + Duration::days(375))
            .expect("readonly");
        assert!(matches!(locked, LicenseStatus::ReadOnlyLock { .. }));
    }
}
