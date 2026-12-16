import Foundation
import CoreGraphics
import TimerCore

func check(_ condition: Bool, line: Int = #line) {
    precondition(condition, "Check failed at line \(line)")
}

checkDragSwing()

let now = Date(timeIntervalSince1970: 1_800_000_000)
var timer = Countdown()
timer.setDuration(5)
timer.start(at: now)
timer.pause(at: now + 2.25)
check(timer.remaining(at: now + 60) == 2.75)
timer.start(at: now + 60)
check(!timer.update(at: now + 62.7))
check(timer.update(at: now + 62.75))
check(timer.phase == .finished)
check(!timer.update(at: now + 70))
timer.start(at: now + 70)
check(timer.remaining(at: now + 70) == 5)
print("Passed pause, resume, completion and repeat")

let stored = try JSONEncoder().encode(timer)
var restored = try JSONDecoder().decode(Countdown.self, from: stored)
check(restored.update(at: now + 3600))
check(!restored.update(at: now + 3601))
restored.reset()
check(restored.phase == .ready)
check(restored.duration == 5)
print("Passed recovery after sleeping past the deadline")

timer.reset()
timer.setDuration(-1)
timer.start(at: now)
check(timer.phase == .ready)
timer.setDuration(400_000)
timer.start(at: now)
timer.setDuration(90)
check(timer.duration == 359_999)
timer.reset()
check(!timer.update(at: now + 6000))
check(timer.remaining(at: now + 6000) == 359_999)
print("Passed duration limits and reset")

var multiHour = TimeField.hours.replacing(in: 25 * 60, with: 2)
multiHour = TimeField.minutes.replacing(in: multiHour, with: 3)
multiHour = TimeField.seconds.replacing(in: multiHour, with: 4)
check(multiHour == 7384)
check(TimeField.clock(multiHour) == "02:03:04")
check(TimeField.clock(Countdown.maximum) == "99:59:59")
check(TimeField.clock(5999) == "01:39:59")
check(TimeField.seconds.stepping(in: 3600, by: -1) == 3659)
check(TimeField.minutes.stepping(in: 7199, by: 1) == 3659)
check(TimeField.hours.stepping(in: 359999, by: 1) == 3599)
check(TimeField.minutes.replacing(in: 7204, with: 98) == 10744)
timer.setDuration(multiHour)
timer.start(at: now)
timer.pause(at: now + 3784)
check(TimeField.clock(Int(timer.remaining(at: now + 4000))) == "01:00:00")
timer.start(at: now + 4000)
check(TimeField.clock(Int(timer.remaining(at: now + 4001))) == "00:59:59")
check(timer.update(at: now + 7600))
timer.reset()
check(timer.duration == multiHour)
print("Passed hour entry, display, field limits and countdown across one hour")

for xOffset in [-1440.0, 0, 1440] {
    let screen = CGRect(x: xOffset, y: 64, width: 1440, height: 820)
    for x in [screen.minX, screen.midX, screen.maxX] {
        for y in [screen.minY, screen.midY, screen.maxY] {
            let placement = Placement.drop(center: CGPoint(x: x, y: y), in: screen)
            let pet = placement.frame(in: screen)
            let panel = placement.panel(in: screen)
            check(screen.contains(pet))
            check(screen.contains(panel))
            check(!pet.intersects(panel))
            if x == screen.midX {
                check(placement.side == nil)
                check(pet.size == Placement.animalSize)
            } else {
                check(placement.side == (x == screen.minX ? .left : .right))
                check(pet.size == Placement.peekSize)
                var free = placement
                free.side = nil
                check(free.frame(in: screen).size == Placement.animalSize)
                check(screen.contains(free.frame(in: screen)))
            }
        }
    }
}
print("Passed placement, tucking and panel bounds on three display layouts")

let desktop = CGRect(x: 0, y: 64, width: 1440, height: 820)
let start = CGPoint(x: 1300, y: 200)
let cursor = CGPoint(x: 400, y: 520)
var walk = FinishWalk(from: start, cursor: cursor, in: desktop)
check(walk.frame.midX == start.x && !walk.facingRight)
walk.advance(to: walk.duration / 2, cursor: cursor, in: desktop)
check(!walk.arrived && walk.stride > 0)
check(walk.frame.midX < start.x && walk.frame.midX > cursor.x)
let moved = CGPoint(x: 1200, y: 730)
let midway = walk.frame
walk.advance(to: walk.duration * 0.51, cursor: moved, in: desktop)
check(walk.facingRight && walk.frame.midX > midway.midX && walk.frame.midX < moved.x - 100)
walk.advance(to: walk.duration, cursor: moved, in: desktop)
check(walk.arrived && walk.frame.maxX == moved.x - 16)
let stopped = walk.frame
walk.advance(to: walk.duration + 1, cursor: cursor, in: desktop)
check(walk.frame == stopped)
print("Passed motion, retargeting and stopping beside the cursor")

for area in [desktop, CGRect(x: -1920, y: -150, width: 1920, height: 1080),
             CGRect(x: 1440, y: 0, width: 800, height: 600)] {
    for x in [area.minX, area.midX, area.maxX] {
        for y in [area.minY, area.midY, area.maxY] {
            let pointer = CGPoint(x: x, y: y)
            var trip = FinishWalk(from: start, cursor: cursor, in: desktop)
            // A single update covers both Reduce Motion and a delayed final frame.
            trip.advance(to: trip.duration + 1, cursor: pointer, in: area)
            check(trip.arrived && trip.frame.size == Placement.animalSize)
            check(area.contains(trip.frame) && area.contains(trip.panel))
            check(!trip.frame.intersects(trip.panel))
            check(!trip.frame.contains(pointer) && !trip.panel.contains(pointer))
            check(hypot(trip.frame.midX - x, trip.frame.midY - y) < 100)
        }
    }
}
print("Passed instant arrival and cursor clearance across displays")
