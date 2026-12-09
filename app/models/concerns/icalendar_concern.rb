# frozen_string_literal: true

require 'icalendar/tzinfo'

module IcalendarConcern
  extend ActiveSupport::Concern

  included do
    class_attribute :ical_attrs, instance_writer: false, default: {}
    class_attribute :ical_tz, instance_writer: false, default: -> { TZInfo::Timezone.get('UTC') }
  end

  class_methods do
    def ical_attr(name, value, options = {})
      self.ical_attrs = ical_attrs.merge(name => [value, options])
    end

    def ical_timezone(timezone)
      self.ical_tz = timezone
    end
  end

  def to_ical
    Icalendar::Event.new.tap do |event|
      self.class.ical_attrs.each do |attribute, (value, options)|
        next if options[:if] && !instance_exec(&options[:if])

        event.public_send("#{attribute}=", instance_exec(&value))
      end
    end
  end

  private

  def ical_timezone
    instance_exec(&self.class.ical_tz)
  end

  def ical_time(time)
    zone = ical_timezone
    Icalendar::Values::DateTime.new(time.in_time_zone(zone), 'tzid' => zone)
  end

  def ical_address(venue)
    [
      venue.street,
      [venue.postalcode, venue.city].compact_blank.join(' ').presence,
      venue.country_name
    ].compact_blank.join(', ')
  end
end
