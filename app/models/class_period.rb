# The class periods of the UTFPR (RN16), 50 minutes each. The only list of them in the system.
module ClassPeriod
  SHIFTS = {
    morning: [
      [ "M1", "07:30 – 08:20" ].freeze,
      [ "M2", "08:20 – 09:10" ].freeze,
      [ "M3", "09:10 – 10:00" ].freeze,
      [ "M4", "10:20 – 11:10" ].freeze,
      [ "M5", "11:10 – 12:00" ].freeze,
      [ "M6", "12:00 – 12:50" ].freeze
    ].freeze,
    afternoon: [
      [ "T1", "13:00 – 13:50" ].freeze,
      [ "T2", "13:50 – 14:40" ].freeze,
      [ "T3", "14:40 – 15:30" ].freeze,
      [ "T4", "15:50 – 16:40" ].freeze,
      [ "T5", "16:40 – 17:30" ].freeze,
      [ "T6", "17:30 – 18:20" ].freeze
    ].freeze,
    evening: [
      [ "N1", "18:40 – 19:30" ].freeze,
      [ "N2", "19:30 – 20:20" ].freeze,
      [ "N3", "20:30 – 21:20" ].freeze,
      [ "N4", "21:20 – 22:10" ].freeze,
      [ "N5", "22:10 – 23:00" ].freeze
    ].freeze
  }.freeze

  CODES = SHIFTS.values.flatten(1).map(&:first).freeze
end
