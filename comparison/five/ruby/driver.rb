# frozen_string_literal: true
require_relative "ink"
id,w,h,first,count,total = ARGV.map { |a| Integer(a) }
raise ArgumentError unless (1..5).include?(id) && [w,h,total].min>0 && first>=0 && count>=0 && first+count<=total
require_relative %w[_ courser monsoon butterfly offshore rose][id]
STDOUT.binmode
Backend.start(w,h)
film=Film.new
(first...first+count).each do |frame|
  film.make_frame(frame*6.0/total)
end
