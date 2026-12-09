# frozen_string_literal: true

require 'icalendar/tzinfo'

module IcalendarTimezones
  extend ActiveSupport::Concern

  private

  def add_vtimezone(calendar, tzid, at)
    return if calendar.timezones.any? { |tz| tz.tzid.to_s == tzid }

    calendar.add_timezone(TZInfo::Timezone.get(tzid).ical_timezone(at))
  end
end
