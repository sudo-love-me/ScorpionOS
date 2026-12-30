//! Shared, dependency-light primitives for ScorpionOS.
#![forbid(unsafe_code)]

/// Project version.
pub const SCORPIONOS_VERSION: &str = env!("CARGO_PKG_VERSION");

/// A validated non-empty identifier for configuration keys.
#[derive(Clone, Debug, Eq, PartialEq, Hash)]
pub struct Identifier(String);

impl Identifier {
    /// Accepts 1-64 ASCII letters, digits, hyphens, or underscores.
    pub fn parse(value: &str) -> Result<Self, IdentifierError> {
        if value.is_empty() {
            return Err(IdentifierError::Empty);
        }
        if value.len() > 64 {
            return Err(IdentifierError::TooLong);
        }
        if !value
            .bytes()
            .all(|b| b.is_ascii_alphanumeric() || b == b'-' || b == b'_')
        {
            return Err(IdentifierError::InvalidCharacter);
        }
        Ok(Self(value.to_owned()))
    }

    pub fn as_str(&self) -> &str {
        &self.0
    }
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum IdentifierError {
    Empty,
    TooLong,
    InvalidCharacter,
}

#[cfg(test)]
mod tests {
    use super::{Identifier, IdentifierError};

    #[test]
    fn accepts_valid_identifier() {
        assert_eq!(
            Identifier::parse("network_profile-1").unwrap().as_str(),
            "network_profile-1"
        );
    }

    #[test]
    fn rejects_empty_identifier() {
        assert_eq!(Identifier::parse(""), Err(IdentifierError::Empty));
    }

    #[test]
    fn rejects_long_identifier() {
        assert_eq!(
            Identifier::parse(&"a".repeat(65)),
            Err(IdentifierError::TooLong)
        );
    }

    #[test]
    fn rejects_path_like_identifier() {
        assert_eq!(
            Identifier::parse("../etc/passwd"),
            Err(IdentifierError::InvalidCharacter)
        );
    }
}
