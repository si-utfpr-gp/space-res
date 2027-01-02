# The weekdays (Date#wday) as the class schedule of the UTFPR names them: Monday is 2. Sunday, which that
# schedule does not have, goes without a number.
module WeekdaysHelper
  def weekday_name(weekday)
    t("weekdays")[weekday]
  end

  def weekday_label(weekday, short: false)
    name = short ? weekday_name(weekday).first(3) : weekday_name(weekday)
    weekday.zero? ? name : "#{name} [#{weekday + 1}]"
  end
end
