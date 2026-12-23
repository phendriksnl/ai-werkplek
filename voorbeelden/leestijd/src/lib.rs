fn minuten(woorden: u32, snelheid: u32) -> Option<u32> {
    (snelheid != 0).then(|| woorden.div_ceil(snelheid))
}

// SAFETY: de enige export met deze naam in deze zelfstandige module.
#[unsafe(no_mangle)]
pub extern "C" fn leestijd(woorden: u32, snelheid: u32) -> f64 {
    minuten(woorden, snelheid).map_or(-1.0, f64::from)
}

#[test]
fn rond_alleen_begonnen_minuten_omhoog() {
    assert_eq!(minuten(0, 200), Some(0));
    assert_eq!(minuten(200, 200), Some(1));
    assert_eq!(minuten(201, 200), Some(2));
    assert_eq!(minuten(1200, 200), Some(6));
    assert_eq!(minuten(1, 0), None);
}
