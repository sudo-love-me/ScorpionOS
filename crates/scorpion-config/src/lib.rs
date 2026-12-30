//! Configuration validation primitives. File loading is intentionally not
//! implemented until ownership, permissions, and parser limits are specified.
#![forbid(unsafe_code)]

pub use scorpion_core::{Identifier, IdentifierError};

pub const MAX_CONFIG_BYTES: usize = 64 * 1024;

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum ConfigError {
    TooLarge,
}

pub fn validate_config_size(bytes: &[u8]) -> Result<(), ConfigError> {
    if bytes.len() > MAX_CONFIG_BYTES {
        return Err(ConfigError::TooLarge);
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::{validate_config_size, ConfigError, MAX_CONFIG_BYTES};

    #[test]
    fn accepts_limit() {
        assert_eq!(validate_config_size(&vec![0; MAX_CONFIG_BYTES]), Ok(()));
    }

    #[test]
    fn rejects_over_limit() {
        assert_eq!(
            validate_config_size(&vec![0; MAX_CONFIG_BYTES + 1]),
            Err(ConfigError::TooLarge)
        );
    }
}
