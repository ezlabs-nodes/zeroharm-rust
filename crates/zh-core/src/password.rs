use argon2::{
    password_hash::{rand_core::OsRng, PasswordHash, PasswordHasher, PasswordVerifier, SaltString},
    Argon2,
};

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum VerifyOutcome {
    ValidArgon2,
    ValidLegacyBcryptNeedsRehash,
    Invalid,
}

/// Hash a new password strictly using Argon2id.
pub fn hash_password(plain: &str) -> Result<String, String> {
    let salt = SaltString::generate(&mut OsRng);
    Argon2::default()
        .hash_password(plain.as_bytes(), &salt)
        .map(|h| h.to_string())
        .map_err(|e| format!("Argon2id hash failed: {e}"))
}

/// Verify a password against Argon2id or legacy PHP bcrypt ($2y$ / $2a$ / $2b$).
/// Legacy PHP users are transparently upgraded to Argon2id on successful login.
pub fn verify_password(plain: &str, stored_hash: &str) -> VerifyOutcome {
    if stored_hash.starts_with("$argon2") {
        if let Ok(parsed) = PasswordHash::new(stored_hash) {
            if Argon2::default()
                .verify_password(plain.as_bytes(), &parsed)
                .is_ok()
            {
                return VerifyOutcome::ValidArgon2;
            }
        }
        return VerifyOutcome::Invalid;
    }

    if stored_hash.starts_with("$2y$")
        || stored_hash.starts_with("$2a$")
        || stored_hash.starts_with("$2b$")
    {
        if bcrypt::verify(plain, stored_hash).unwrap_or(false) {
            return VerifyOutcome::ValidLegacyBcryptNeedsRehash;
        }
    }

    VerifyOutcome::Invalid
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn argon2_roundtrip() {
        let h = hash_password("ZeroHarm#2026").expect("hash");
        assert_eq!(verify_password("ZeroHarm#2026", &h), VerifyOutcome::ValidArgon2);
        assert_eq!(verify_password("wrong", &h), VerifyOutcome::Invalid);
    }
}
