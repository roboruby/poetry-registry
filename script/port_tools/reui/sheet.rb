# frozen_string_literal: true

# Builds a contact sheet of PREFIX-N.png files (as shoot_all.rb writes
# them) in index order, magenta between the pictures, with ImageMagick's
# montage. Run from the repository root:
#   ruby script/port_tools/reui/sheet.rb PREFIX OUT.png [COLUMNS]
prefix, out, cols = ARGV
files = Dir["#{prefix}-*.png"].sort_by { |f| f[/-(\d+)\.png\z/, 1].to_i }
abort "no files for #{prefix}" if files.empty?
args = [ "montage", *files, "-tile", "#{(cols || 6).to_i}x", "-geometry", "+4+4", "-background", "#ff00ff", out ]
system(*args) or abort "montage failed"
puts "#{out}: #{files.size} pictures, magenta between them"
