use axum::http::{header, HeaderMap};

/// Resolve the 13 native ZeroHarm subdomains (1:1 parity with `zeroharm.conf`)
/// into their target module entry path.
pub fn resolve_root_target_from_host(host_raw: &str, is_authenticated: bool) -> &'static str {
    let host = host_raw
        .split(':')
        .next()
        .unwrap_or("")
        .trim()
        .to_ascii_lowercase();

    let sub = host.split('.').next().unwrap_or("");

    match sub {
        "sso" => {
            if is_authenticated {
                "/summit"
            } else {
                "/login"
            }
        }
        "summit" => "/summit",
        "ecosystem" => "/ecosystem",
        "k3" | "ohs" => "/ohs",
        "hris" | "hrms" => "/hrms",
        "csms" => "/csms",
        "doc" => "/ops?module=doc#doc",
        "elearning" => "/ops?module=elearning#elearning",
        "itdesk" => "/ops?module=itdesk#itdesk",
        "audit" => "/ops?module=audit#audit",
        "logistic" => "/ops?module=logistic#logistic",
        "material" => "/ops?module=material#material",
        "project" => "/ops?module=project#project",
        _ => {
            if is_authenticated {
                "/summit"
            } else {
                "/login"
            }
        }
    }
}

pub fn extract_request_host(headers: &HeaderMap) -> String {
    if let Some(fwd) = headers
        .get("x-forwarded-host")
        .and_then(|v| v.to_str().ok())
    {
        if !fwd.trim().is_empty() {
            return fwd.trim().to_string();
        }
    }
    headers
        .get(header::HOST)
        .and_then(|v| v.to_str().ok())
        .unwrap_or("")
        .trim()
        .to_string()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn all_13_zeroharm_subdomains_resolve_accurately() {
        assert_eq!(resolve_root_target_from_host("sso.zeroharm.localhost", false), "/login");
        assert_eq!(resolve_root_target_from_host("sso.zeroharm.localhost", true), "/summit");
        assert_eq!(resolve_root_target_from_host("summit.zeroharm.localhost", true), "/summit");
        assert_eq!(resolve_root_target_from_host("ecosystem.zeroharm.localhost", true), "/ecosystem");
        assert_eq!(resolve_root_target_from_host("k3.zeroharm.localhost", true), "/ohs");
        assert_eq!(resolve_root_target_from_host("hris.zeroharm.localhost", true), "/hrms");
        assert_eq!(resolve_root_target_from_host("csms.zeroharm.localhost", true), "/csms");
        assert_eq!(resolve_root_target_from_host("doc.zeroharm.localhost", true), "/ops?module=doc#doc");
        assert_eq!(resolve_root_target_from_host("elearning.zeroharm.localhost", true), "/ops?module=elearning#elearning");
        assert_eq!(resolve_root_target_from_host("itdesk.zeroharm.localhost", true), "/ops?module=itdesk#itdesk");
        assert_eq!(resolve_root_target_from_host("audit.zeroharm.localhost", true), "/ops?module=audit#audit");
        assert_eq!(resolve_root_target_from_host("logistic.zeroharm.localhost", true), "/ops?module=logistic#logistic");
        assert_eq!(resolve_root_target_from_host("material.zeroharm.localhost", true), "/ops?module=material#material");
        assert_eq!(resolve_root_target_from_host("project.zeroharm.localhost", true), "/ops?module=project#project");
        assert_eq!(resolve_root_target_from_host("127.0.0.1:8080", false), "/login");
        assert_eq!(resolve_root_target_from_host("127.0.0.1:8080", true), "/summit");
    }
}
