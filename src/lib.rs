//! parse_duration — demo delivery (fallback if agent did not write files).
use std::time::Duration;

pub fn parse_duration(s: &str) -> Option<Duration> {
    if s.is_empty() {
        return None;
    }
    let mut total_ms: u128 = 0;
    let bytes = s.as_bytes();
    let mut i = 0;
    while i < bytes.len() {
        let start = i;
        while i < bytes.len() && bytes[i].is_ascii_digit() {
            i += 1;
        }
        if start == i {
            return None;
        }
        let n: u128 = std::str::from_utf8(&bytes[start..i]).ok()?.parse().ok()?;
        if i >= bytes.len() {
            return None;
        }
        let (unit, adv) = match bytes[i] {
            b'm' if i + 1 < bytes.len() && bytes[i + 1] == b's' => ("ms", 2usize),
            b's' => ("s", 1),
            b'm' => ("m", 1),
            b'h' => ("h", 1),
            b'd' => ("d", 1),
            _ => return None,
        };
        i += adv;
        let ms = match unit {
            "ms" => n,
            "s" => n.checked_mul(1000)?,
            "m" => n.checked_mul(60_000)?,
            "h" => n.checked_mul(3_600_000)?,
            "d" => n.checked_mul(86_400_000)?,
            _ => return None,
        };
        total_ms = total_ms.checked_add(ms)?;
    }
    if i != bytes.len() {
        return None;
    }
    Some(Duration::from_millis(total_ms as u64))
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn valid_cases() {
        assert_eq!(parse_duration("45s"), Some(Duration::from_secs(45)));
        assert_eq!(parse_duration("1h30m"), Some(Duration::from_secs(5400)));
        assert_eq!(parse_duration("2d"), Some(Duration::from_secs(172800)));
        assert_eq!(parse_duration("500ms"), Some(Duration::from_millis(500)));
    }
    #[test]
    fn invalid_cases() {
        assert_eq!(parse_duration(""), None);
        assert_eq!(parse_duration("abc"), None);
        assert_eq!(parse_duration("1"), None);
        assert_eq!(parse_duration("1x"), None);
    }
}
