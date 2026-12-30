//! Read-only hardware inventory abstractions; no probing or mutation yet.
#![forbid(unsafe_code)]

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct PciId {
    pub vendor: u16,
    pub device: u16,
}

impl PciId {
    pub const fn new(vendor: u16, device: u16) -> Self {
        Self { vendor, device }
    }
}

#[cfg(test)]
mod tests {
    use super::PciId;

    #[test]
    fn preserves_identifiers() {
        assert_eq!(
            PciId::new(0x8086, 0x24fd),
            PciId {
                vendor: 0x8086,
                device: 0x24fd
            }
        );
    }
}
