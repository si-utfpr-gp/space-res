# frozen_string_literal: true

class Reservations::ScheduleForm < BaseForm
  RESERVATION_TYPES = %w[unica recorrente].freeze
  FREQUENCIES = %w[weekly biweekly monthly].freeze
  WEEK_DAYS = %w[monday tuesday wednesday thursday friday saturday].freeze

  attr_accessor :tipo_reserva, :datas, :data_inicio, :data_fim, :frequencia, :dias, :horarios

  validates :tipo_reserva, presence: true, inclusion: { in: RESERVATION_TYPES, allow_blank: true }
  validates :data_inicio, :data_fim, :frequencia, presence: true, if: :recurring?
  validate :single_date_is_present, if: :single?
  validate :week_days_are_present, if: :recurring?
  validate :time_slots_are_present, if: :known_reservation_type?

  def attributes
    {
      tipo_reserva: tipo_reserva,
      datas: datas,
      data_inicio: data_inicio,
      data_fim: data_fim,
      frequencia: frequencia,
      dias: dias,
      horarios: horarios
    }
  end

  def params
    [ :tipo_reserva, :data_inicio, :data_fim, :frequencia, datas: [], dias: [], horarios: [] ]
  end

  def reservation_types = RESERVATION_TYPES
  def frequencies = FREQUENCIES
  def week_days = WEEK_DAYS
  def time_slots = ClassPeriod::SHIFTS

  def single? = tipo_reserva == "unica"
  def recurring? = tipo_reserva == "recorrente"

  private

  def known_reservation_type?
    RESERVATION_TYPES.include?(tipo_reserva)
  end

  def single_date_is_present
    add_blank_collection_error(:datas)
  end

  def week_days_are_present
    add_blank_collection_error(:dias)
  end

  def time_slots_are_present
    add_blank_collection_error(:horarios)
  end

  def add_blank_collection_error(attribute)
    errors.add(attribute, :blank) if Array(public_send(attribute)).all?(&:blank?)
  end
end
