require 'tmpdir'
load File.join(__dir__, 'nosleep-helper')

class Fake < NoSleep
  def puts(*)
    # Suppress simulated power settings during installation.
  end
  attr_accessor :id, :charge, :flag, :ready, :fail
  def boot; @id || 'initial'; end
  def read(*args)
    raise 'Unexpected real command' unless args == ['/usr/bin/pmset','-g','batt']
    @charge || "Now drawing from 'AC Power'"
  end
  def disabled?; !!@flag; end
  def set(v)
    @flag = v
    raise 'write failed' if v && @fail
  end
  def ready!; raise 'daemon unavailable' if @ready == false; end
end

def reject(msg)
  yield
  raise 'Expected rejection'
rescue RuntimeError => e
  raise unless e.message.include?(msg)
end

Dir.mktmpdir do |dir|
  tool = Fake.new(dir)
  t = Time.local(2026, 12, 20, 22, 30)
  raise unless tool.deadline(['until','01:30'], t) == t.to_i + 10800
  raise unless tool.deadline(['1h30m'], t) == t.to_i + 5400
  %w[0m -2h 30 2hours].each { |s| reject('Usage'){ tool.run([s], t) } }
  reject('Usage'){ tool.run(['until','25:30'], t) }
  tool.ready = false
  reject('daemon'){ tool.run(['1h'], t) }
  raise if tool.flag
  tool.ready = true
  tool.flag = true
  reject('outside'){ tool.run(['1h'], t) }
  tool.flag = false
  tool.fail = true
  reject('write failed'){ tool.run(['1m'], t) }
  raise if tool.flag || File.exist?("#{dir}/session.json")
  tool.fail = false
  tool.run(['1m'], t)
  tool.run(['2m'], t+1)
  tool.run(['tick'], t+60)
  raise unless tool.flag
  tool.run(['tick'], t+121)
  raise if tool.flag
  tool.run(['on'], t)
  tool.id = 'reboot'
  tool.run(['tick'], t)
  raise if tool.flag
  tool.run(['on'], t)
  tool.charge = "Now drawing from 'Battery Power' 15%"
  tool.run(['tick'], t)
  raise unless tool.flag
  tool.charge = "Now drawing from 'Battery Power' 14%"
  tool.run(['tick'], t)
  raise if tool.flag
  reject('Battery'){ tool.run(['on'], t) }
  tool.charge = nil
  tool.run(['30m'], t)
  tool.run(['off'], t)
  raise if tool.flag
  puts 'PASS (simulation only, no power settings changed)'
end
