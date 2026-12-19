local boss = {}

boss.active = false
boss.x = 350
boss.y = 120
boss.w = 100
boss.h = 100
boss.hp = 100
boss.speed = 125
boss.hitTimer = 0
boss.actionTimer = 1.1
boss.dashing = false
boss.dashTimer = 0
boss.dashDx = 0
boss.dashDy = 0
boss.lasers = {}

function boss.load()
  boss.sprite = love.graphics.newImage("sprites/BOSS.png")
  boss.laserSprite = love.graphics.newImage("sprites/laser_beam.png")
  boss.warningSprite = love.graphics.newImage("sprites/laser_beam_warning.png")
end

function boss.spawn()
  boss.active = true
  boss.x = 350
  boss.y = 120
  boss.hp = 100
  boss.hitTimer = 0
  boss.actionTimer = 1.1
  boss.dashing = false
  boss.dashTimer = 0
  boss.lasers = {}
end

function boss.reset()
  boss.active = false
  boss.lasers = {}
end

function boss.damage(amount, sounds, shakeRef)
  if not boss.active or boss.hitTimer > 0 then
    return shakeRef
  end

  boss.hp = boss.hp - amount
  boss.hitTimer = 0.25
  if sounds and sounds.enemy_killed then
    sounds.enemy_killed:stop()
    sounds.enemy_killed:play()
  end
  if boss.hp <= 0 then
    boss.reset()
    return 0.3
  end
  return shakeRef
end

function boss.update(dt, player, enemy_bullets, hitsWall, hurtPlayer)
  if not boss.active then
    return
  end

  if boss.hitTimer > 0 then
    boss.hitTimer = boss.hitTimer - dt
  end

  local bx = boss.x + boss.w / 2
  local by = boss.y + boss.h / 2
  local px = player.x + player.w / 2
  local py = player.y + player.h / 2

  -- dash or walk
  if boss.dashing == true then
    boss.x = boss.x + boss.dashDx * dt
    boss.y = boss.y + boss.dashDy * dt
    if hitsWall(boss) then
      boss.x = boss.x - boss.dashDx * dt
      boss.y = boss.y - boss.dashDy * dt
      boss.dashing = false
    end
    boss.dashTimer = boss.dashTimer - dt
    if boss.dashTimer <= 0 then
      boss.dashing = false
    end
  else
    local angle = math.atan2(py - by, px - bx)
    if #boss.lasers == 0 then
      boss.x = boss.x + math.cos(angle) * boss.speed * dt
      boss.y = boss.y + math.sin(angle) * boss.speed * dt
    end

    --pick action
    boss.actionTimer = boss.actionTimer - dt
    if boss.actionTimer <= 0 then
      local choice = math.random(1, 4)

      if choice == 1 then
        boss.actionTimer = 0.9

      elseif choice == 2 then
        boss.dashing = true
        boss.dashTimer = 0.3
        boss.dashDx = math.cos(angle) * 580
        boss.dashDy = math.sin(angle) * 580
        boss.actionTimer = 1.1

      elseif choice == 3 then
        for k = 1, 16 do
          local ringAngle = (k / 16) * math.pi * 2
          table.insert(enemy_bullets, { x = bx - 11, y = by - 11, w = 22, h = 22, dx = math.cos(ringAngle) * 240, dy = math.sin(ringAngle) * 240 })
        end
        boss.actionTimer = 1.2

      elseif choice == 4 then
        local dirs = { "up", "down", "left", "right" }
        local dir = dirs[math.random(1, 4)]
        local lx, ly, lw, lh, rot = 0, 0, 0, 0, 0

        if dir == "up" then
          lx, ly, lw, lh, rot = bx - 50, 40, 100, by - 40, -math.pi / 2
        elseif dir == "down" then
          lx, ly, lw, lh, rot = bx - 50, by, 100, 560 - by, math.pi / 2
        elseif dir == "left" then
          lx, ly, lw, lh, rot = 40, by - 50, bx - 40, 100, math.pi
        elseif dir == "right" then
          lx, ly, lw, lh, rot = bx, by - 50, 760 - bx, 100, 0
        end

        table.insert(boss.lasers, { x = lx, y = ly, w = lw, h = lh, rot = rot, warningTimer = 0.55, activeTimer = 0.3 })
        boss.actionTimer = 1.2
      end
    end
  end

  --hurt player(touching)
  if math.abs(bx - px) < 55 and math.abs(by - py) < 55 then
    hurtPlayer()
  end

  --lasers
  for i = #boss.lasers, 1, -1 do
    local l = boss.lasers[i]
    if l.warningTimer > 0 then
      l.warningTimer = l.warningTimer - dt
    else
      l.activeTimer = l.activeTimer - dt
      if player.x < l.x + l.w and player.x + player.w > l.x and player.y < l.y + l.h and player.y + player.h > l.y then
        hurtPlayer()
      end
      if l.activeTimer <= 0 then
        table.remove(boss.lasers, i)
      end
    end
  end
end

function boss.draw()
  if not boss.active then
    return
  end

  --draw laser stuff
  for _, l in ipairs(boss.lasers) do
    local img = (l.warningTimer > 0) and boss.warningSprite or boss.laserSprite
    local beamLen = math.max(l.w, l.h)
    local cx = l.x + l.w / 2
    local cy = l.y + l.h / 2

    if l.warningTimer > 0 then
      love.graphics.setColor(1, 1, 1, 0.3)
    else
      love.graphics.setColor(1, 1, 1, 1)
    end

    love.graphics.draw(img, cx, cy, l.rot, beamLen / 850, 1, 850 / 2, 100 / 2)
  end

  if boss.hitTimer > 0 then
    love.graphics.setColor(1, 0.3, 0.3, 1)
  else
    love.graphics.setColor(1, 1, 1, 1)
  end
  love.graphics.draw(boss.sprite, boss.x, boss.y, 0, boss.w / boss.sprite:getWidth(), boss.h / boss.sprite:getHeight())

  love.graphics.setColor(1, 1, 1, 1)
end

return boss

