//! Logging policy primitives. No logger is initialized by this crate.
#![forbid(unsafe_code)]

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum EventCategory {
    Startup,
    Shutdown,
    Configuration,
    HardwareInventory,
    Update,
    Security,
}

pub const fn category_name(category: EventCategory) -> &'static str {
    match category {
        EventCategory::Startup => "startup",
        EventCategory::Shutdown => "shutdown",
        EventCategory::Configuration => "configuration",
        EventCategory::HardwareInventory => "hardware_inventory",
        EventCategory::Update => "update",
        EventCategory::Security => "security",
    }
}

#[cfg(test)]
mod tests {
    use super::{category_name, EventCategory};

    #[test]
    fn names_are_stable() {
        assert_eq!(category_name(EventCategory::Security), "security");
        assert_eq!(
            category_name(EventCategory::HardwareInventory),
            "hardware_inventory"
        );
    }
}
