use hmac::{Hmac, Mac};
use rand::RngCore;
use sha1::Sha1;

type HmacSha1 = Hmac<Sha1>;

const BASE32_ALPHABET: &[u8; 32] = b"ABCDEFGHIJKLMNOPQRSTUVWXYZ234567";

pub fn base32_encode(data: &[u8]) -> String {
    let mut out = String::new();
    let mut buffer: u32 = 0;
    let mut bits_left: u8 = 0;
    for &b in data {
        buffer = (buffer << 8) | (b as u32);
        bits_left += 8;
        while bits_left >= 5 {
            bits_left -= 5;
            let idx = ((buffer >> bits_left) & 0x1F) as usize;
            out.push(BASE32_ALPHABET[idx] as char);
        }
    }
    if bits_left > 0 {
        let idx = ((buffer << (5 - bits_left)) & 0x1F) as usize;
        out.push(BASE32_ALPHABET[idx] as char);
    }
    out
}

pub fn base32_decode(input: &str) -> Option<Vec<u8>> {
    let mut out = Vec::new();
    let mut buffer: u32 = 0;
    let mut bits_left: u8 = 0;
    for ch in input.chars() {
        if ch == '=' || ch.is_ascii_whitespace() || ch == '-' {
            continue;
        }
        let val = match ch.to_ascii_uppercase() {
            'A'..='Z' => (ch.to_ascii_uppercase() as u8 - b'A') as u32,
            '2'..='7' => (ch as u8 - b'2' + 26) as u32,
            _ => return None,
        };
        buffer = (buffer << 5) | val;
        bits_left += 5;
        if bits_left >= 8 {
            bits_left -= 8;
            out.push(((buffer >> bits_left) & 0xFF) as u8);
        }
    }
    Some(out)
}

/// Generate a 160-bit CSPRNG Base32 TOTP secret compatible with Google/Microsoft Authenticator.
pub fn generate_totp_secret() -> String {
    let mut bytes = [0u8; 20];
    rand::rngs::OsRng.fill_bytes(&mut bytes);
    base32_encode(&bytes)
}

/// Build an `otpauth://totp/...` URI for QR code provisioning.
pub fn build_otpauth_uri(issuer: &str, account_email: &str, secret_b32: &str) -> String {
    let iss = issuer.replace(' ', "%20");
    let acc = account_email.replace(' ', "%20");
    format!(
        "otpauth://totp/{iss}:{acc}?secret={secret_b32}&issuer={iss}&algorithm=SHA1&digits=6&period=30"
    )
}

/// Compute a 6-digit RFC 6238 TOTP code for a given 30-second counter step.
pub fn totp_at_step(secret_bytes: &[u8], step: u64) -> Option<String> {
    let mut mac = HmacSha1::new_from_slice(secret_bytes).ok()?;
    mac.update(&step.to_be_bytes());
    let digest = mac.finalize().into_bytes();
    let offset = (digest[19] & 0x0f) as usize;
    let code_u32 = (((digest[offset] & 0x7f) as u32) << 24)
        | ((digest[offset + 1] as u32) << 16)
        | ((digest[offset + 2] as u32) << 8)
        | (digest[offset + 3] as u32);
    Some(format!("{:06}", code_u32 % 1_000_000))
}

/// Verify a 6-digit TOTP code with +/- `skew_steps` (default 1 = +/- 30s tolerance).
pub fn verify_totp(secret_b32: &str, code: &str, unix_secs: u64, skew_steps: i64) -> bool {
    let clean = code.trim();
    if clean.len() != 6 || !clean.bytes().all(|b| b.is_ascii_digit()) {
        return false;
    }
    let Some(secret_bytes) = base32_decode(secret_b32) else {
        return false;
    };
    let current_step = (unix_secs / 30) as i64;
    for delta in -skew_steps..=skew_steps {
        let step = current_step + delta;
        if step < 0 {
            continue;
        }
        if let Some(expected) = totp_at_step(&secret_bytes, step as u64) {
            if constant_time_eq(expected.as_bytes(), clean.as_bytes()) {
                return true;
            }
        }
    }
    false
}

fn constant_time_eq(a: &[u8], b: &[u8]) -> bool {
    if a.len() != b.len() {
        return false;
    }
    let mut diff = 0u8;
    for (x, y) in a.iter().zip(b.iter()) {
        diff |= x ^ y;
    }
    diff == 0
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn totp_roundtrip_and_skew_verification() {
        let secret = generate_totp_secret();
        let bytes = base32_decode(&secret).expect("decode");
        assert_eq!(bytes.len(), 20);

        let ts: u64 = 1_765_000_000;
        let code = totp_at_step(&bytes, ts / 30).expect("code");
        assert!(verify_totp(&secret, &code, ts, 1));
        assert!(verify_totp(&secret, &code, ts + 29, 1));
        assert!(!verify_totp(&secret, "000000", ts, 0) || code == "000000");
    }
}
