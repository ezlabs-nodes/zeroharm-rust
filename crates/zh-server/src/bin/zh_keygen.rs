use chrono::{Duration, Utc};
use std::env;
use zh_core::license::{generate_keypair_b64, sign_license, LicensePayload, LicenseType};

fn main() {
    let args: Vec<String> = env::args().collect();
    if args.len() < 2 {
        eprintln!("ZeroHarm Ed25519 License Utility (zh-keygen)");
        eprintln!("Usage:");
        eprintln!("  zh-keygen keypair");
        eprintln!("  zh-keygen sign <private_key_b64> <client_name> <domain> <modules_csv> <TRIAL|SUBSCRIPTION|PERPETUAL> <days>");
        std::process::exit(1);
    }

    match args[1].as_str() {
        "keypair" => {
            let (priv_b64, pub_b64) = generate_keypair_b64();
            println!("ED25519_PRIVATE_KEY_B64={priv_b64}");
            println!("LICENSE_PUBLIC_KEY_B64={pub_b64}");
        }
        "sign" => {
            if args.len() < 8 {
                eprintln!("Missing arguments for sign command.");
                std::process::exit(1);
            }
            let priv_b64 = &args[2];
            let client_name = args[3].clone();
            let domains: Vec<String> = args[4]
                .split(',')
                .map(|s| s.trim().to_string())
                .filter(|s| !s.is_empty())
                .collect();
            let modules: Vec<String> = args[5]
                .split(',')
                .map(|s| s.trim().to_string())
                .filter(|s| !s.is_empty())
                .collect();
            let license_type = match args[6].to_uppercase().as_str() {
                "TRIAL" => LicenseType::Trial,
                "PERPETUAL" => LicenseType::Perpetual,
                _ => LicenseType::Subscription,
            };
            let days: i64 = args[7].parse().unwrap_or(365);
            let now = Utc::now();
            let expires_at = if license_type == LicenseType::Perpetual {
                None
            } else {
                Some(now + Duration::days(days))
            };

            let payload = LicensePayload {
                license_id: format!("ZH-LIC-{}", now.format("%Y%m%d%H%M%S")),
                client_name,
                license_type,
                bound_domains: domains,
                bound_machine_hash: None,
                enabled_modules: modules,
                max_sites: 5,
                issued_at: now,
                expires_at,
                amc_expires_at: Some(now + Duration::days(365)),
                grace_period_days: 7,
                offline_tolerant: true,
            };

            match sign_license(payload, priv_b64) {
                Ok(env) => {
                    println!("{}", serde_json::to_string_pretty(&env).unwrap());
                }
                Err(e) => {
                    eprintln!("Signing failed: {e}");
                    std::process::exit(1);
                }
            }
        }
        other => {
            eprintln!("Unknown command: {other}");
            std::process::exit(1);
        }
    }
}
