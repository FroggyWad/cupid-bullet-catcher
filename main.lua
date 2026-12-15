local cupid = require("cupid")
local WIDTH, HEIGHT = 800, 600
local player = { x = 384, y = 284, w = 32, h = 32, speed = 150, moving = false, dashing = false, dashSpeed = 600, dashTimer = 0, dashCooldown = 0, dashDy = 0, dashDy = 0, hp = 3, hurtTimer = 0}
local gun = { x = 0, y = 0, w = 32, h = 32, angle = 0, has_ammo = true}
local player_bullet = { x = 0, y = 0, w = 22, h = 22, speed = 200, dx = 0, dy = 0, active = false,}
--local cover = { x= 0, y = 0, w = 800, h = 600}
local spawner = { x = 0, y = 0, w = 32, h = 32, timer = 0, active = false}
local enemies = {}
local enemy_bullets = {}
local coins_list = {}

local walls = {
  { x = 0, y = 0, w = WIDTH, h = 40 },
  { x = 0, y = HEIGHT - 40, w = WIDTH, h = 40 },
  { x = 0, y = 0, w = 40, h = HEIGHT },
  { x = WIDTH - 40, y = 0, w = 40, h = HEIGHT },
}
local images = {}
local sounds = {}
local muscic = {}
local time = 0
local menu = true
local gameOver = false
local coins = 0
local shake = 0

--scale image
local function drawSprite(image, box)
    local scaleX = box.w / image:getWidth()
    local scaleY = box.h / image:getHeight()
    local originX = image:getWidth() / 2
    local originY = image:getHeight() / 2

    love.graphics.draw(image, box.x + box.w / 2, box.y + box.h / 2, box.angle or 0, scaleX, scaleY, originX, originY)
end

--animation
local function drawAnimated(sprite, box)
  local frame = 1
  if box.moving then
    frame = math.floor(time * sprite.fps) % sprite.frames + 1
  end
  local scaleX = box.w / sprite.width
  local scaleY = box.h / sprite.height
  love.graphics.draw(sprite.image, sprite.quads[frame], box.x, box.y, 0, scaleX, scaleY)
end

local function play(sound)
  sound:stop()
  sound:play()
end

function love.load()
  love.graphics.setDefaultFilter("nearest", "nearest")
  math.randomseed(os.time())

  --text
  smallFont = love.graphics.newFont(20)
  bigFont = love.graphics.newFont(100)

  -- player stuff
  images.player = cupid.sprite("sprites/player.png")
  images.player_gun = love.graphics.newImage("sprites/gun.png")

  --bullets
  images.player_bullet = love.graphics.newImage("sprites/player_bullet.png")
  images.enemy_bullet = love.graphics.newImage("sprites/enemy_bullet.png")

  --images.cover = love.graphics.newImage("sprites/thumbnail.png")

  images.spawner = love.graphics.newImage("sprites/spawner.png")
  --enemy sprites
  images.enemy = cupid.sprite("sprites/enemy.png")
  images.fast_enemy = cupid.sprite("sprites/fast_enemy.png")
  images.buff_enemy = cupid.sprite("sprites/buff_enemy.png")
  images.shooter_enemy = cupid.sprite("sprites/shooter_enemy.png")
  images.splitter_big = love.graphics.newImage("sprites/splitter_big.png")
  images.splitter_small = love.graphics.newImage("sprites/splitter_small.png")
  images.dasher = love.graphics.newImage("sprites/dasher.png")
  images.pulse_beam = love.graphics.newImage("sprites/pulse_beam.png")

  images.heart = love.graphics.newImage("sprites/heart.png")
  images.coins = love.graphics.newImage("sprites/coin.png")

  --menu
  images.menu = love.graphics.newImage("sprites/menu.png")

  --sounds
  sounds.shoot = love.audio.newSource("sfx/shoot.wav", "static")
  sounds.bounce = love.audio.newSource("sfx/bounce.wav", "static")
  sounds.dash = love.audio.newSource("sfx/dash.wav", "static")
  sounds.hurt = love.audio.newSource("sfx/hurt.wav", "static")
  sounds.enemy_killed = love.audio.newSource("sfx/enemy_killed.wav", "static")
  sounds.start_game = love.audio.newSource("sfx/start_game.wav", "static")
  sounds.coin_pickup = love.audio.newSource("sfx/coin_pickup.wav", "static")

  --muscic
  music = love.audio.newSource("music/game_music.wav", "stream")
  music:setLooping(true)
  music:setVolume(3)
  music:play()
end

function love.draw()
  --menu
  if menu == true then
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(images.menu, 0, 0, 0)
    return
  end

  --screen shake
  if shake > 0 then
    love.graphics.translate(math.random(-2, 2), math.random(-2, 2))
  end

  --makes the floor
  love.graphics.clear(0.55, 0.5, 0.7)

  --spawner
  if spawner.active == true then
    if spawner.timer > 0.35 or (spawner.timer < 0.25 and spawner.timer > 0.1) then
      drawSprite(images.spawner, spawner)
    end
  end

  --walls
  love.graphics.setColor(0.25, 0.2, 0.35)
  for _, wall in ipairs(walls) do
    love.graphics.rectangle("fill", wall.x, wall.y, wall.w, wall.h)
  end

  love.graphics.setColor(1, 1, 1)
  for _, c in ipairs(coins_list) do
    drawSprite(images.coins, c)
  end

  --player art
  love.graphics.setColor(1, 1, 1)
  drawAnimated(images.player, player)
  drawSprite(images.player_gun, gun)
  --drawSprite(images.cover, cover)

  --enemies
  for _, e in ipairs(enemies) do
    if e.hitTimer > 0 then
      love.graphics.setColor(1, 0.3, 0.3)
    else
      love.graphics.setColor(1, 1, 1)
    end

    if e.static == true then
      e.angle = math.sin(time * 10) * 0.1
      drawSprite(e.sprite, e)
    else
      drawAnimated(e.sprite, e)
    end
  end
  love.graphics.setColor(1, 1, 1)

  if player_bullet.active == true then -- thats cool :) more unique than {} or :
    love.graphics.setColor(1, 1, 1)
    drawSprite(images.player_bullet, player_bullet)
  end

  love.graphics.setColor(1, 1, 1)
  for _, b in ipairs(enemy_bullets) do
    drawSprite(images.enemy_bullet, b)
  end

  --hearts
  love.graphics.setColor(1, 1, 1)
  for i = 1, player.hp do
    love.graphics.draw(images.heart, 10 + (i - 1) * 60, 10, 0, 1.5, 1.5)
  end

  --hurt flash
  if player.hurtTimer > 0.8 then
    love.graphics.setColor(1, 0, 0, 0.3)
    love.graphics.rectangle("fill", 0, 0, 800, 600)
  end

  --score
  love.graphics.setColor(1, 1, 1)
  love.graphics.setFont(smallFont)
  love.graphics.printf("Coins: " .. coins, 0, 565, WIDTH, "center")

  if gameOver == true then
    love.graphics.setColor(1, 1, 1)
    love.graphics.setFont(bigFont)
    love.graphics.printf("GAME OVER", 0, HEIGHT / 2 - 100, WIDTH, "center")
    love.graphics.setFont(smallFont)
    love.graphics.printf("press R to retry", 0, HEIGHT / 2 + 25, WIDTH, "center")

  end

end

local function hitsWall(box)
  for _, wall in ipairs(walls) do
    if box.x < wall.x + wall.w and wall.x < box.x + box.w
        and box.y < wall.y + wall.h and wall.y < box.y + box.h then
      return true
    end
  end
  return false

end

function love.keypressed(key)
  --reset
  if key == "r" and gameOver == true then
    player.x = 384
    player.y = 284
    player.hp = 3
    player.hurtTimer = 0
    player.dashing = false
    player.dashCooldown = 0
    player_bullet.active = false
    gun.has_ammo = true
    spawner.active = false
    enemies = {}
    enemy_bullets = {}
    coins = 0
    coins_list = {}
    gameOver = false
  end

  --dashing
  if key == "space" and not player.dashing and player.dashCooldown <=0 and not menu == true then
    play(sounds.dash)
    shake = 0.1
    player.dashing = true
    player.dashTimer = 0.15
    player.dashCooldown = 0.5
    player.dashDx = math.cos(gun.angle) * player.dashSpeed
    player.dashDy = math.sin(gun.angle) * player.dashSpeed
    print(player.dashDx)
    print(player.dashDy)
    print("space")

  elseif menu == true and key == "space" then
    play(sounds.start_game)
    menu = false
    return
  end

end

-- shooting
function love.mousepressed(x, y, button, istouch, presses)
  if button == 1 and gun.has_ammo and not menu == true and not gameOver == true then -- only LMB
    play(sounds.shoot)
    shake = 0.1
    player_bullet.active = true
    gun.has_ammo = false
    player_bullet.y = (gun.y + gun.h / 2) - player_bullet.w / 2
    player_bullet.x = (gun.x + gun.w / 2) - player_bullet.h / 2

    player_bullet.dx = math.cos(gun.angle) * player_bullet.speed
    player_bullet.dy = math.sin(gun.angle) * player_bullet.speed

  end
end

function love.update(dt)

  if gameOver == true or menu == true then
    return
  end

  if player.hurtTimer > 0 then
      player.hurtTimer = player.hurtTimer - dt
  end

  --screen shake
  if shake > 0 then
    shake = shake - dt
  end


  if player.dashCooldown > 0 then
    player.dashCooldown = player.dashCooldown - dt
  end

  time = time + dt
  local dx, dy = 0, 0

  if player.dashing == true then
    dx = player.dashDx * dt
    dy = player.dashDy * dt
    player.dashTimer = player.dashTimer - dt

    if player.dashTimer <= 0 then
      player.dashing = false
    end
  else

  --player input
  if love.keyboard.isDown("a") then dx = -player.speed * dt end
  if love.keyboard.isDown("d") then dx = player.speed * dt end
  if love.keyboard.isDown("w") then dy = -player.speed * dt end
  if love.keyboard.isDown("s") then dy = player.speed * dt end
  end

  player.x = player.x + dx
  if hitsWall(player) then
    player.x = player.x - dx
  end
  player.y = player.y + dy
  if hitsWall(player) then
    player.y = player.y - dy
  end
  --movement
  local playerCenterX = player.x + player.w / 2
  local playerCenterY = player.y + player.h / 2

  if dx ~= 0 or dy ~= 0 then
    player.moving = true
  else
    player.moving = false
  end

  local mx, my = love.mouse.getPosition()
  gun.angle = math.atan2(my - playerCenterY, mx - playerCenterX)

  gun.x = (playerCenterX + math.cos(gun.angle) * 25) - gun.w /2 -- https://love2d.org/forums/viewtopic.php?t=81063 this saved so much work, could reuse later.
  gun.y = (playerCenterY + math.sin(gun.angle) * 25) - gun.h /2

  if player_bullet.active == true then
    player_bullet.x = player_bullet.x + player_bullet.dx * dt * 2
    if hitsWall(player_bullet) then
      play(sounds.bounce)
      player_bullet.x = player_bullet.x - player_bullet.dx * dt * 2
      player_bullet.dx = -player_bullet.dx
    end
      player_bullet.y = player_bullet.y + player_bullet.dy * dt * 2
    if hitsWall(player_bullet) then
      play(sounds.bounce)
      player_bullet.y = player_bullet.y - player_bullet.dy * dt * 2
      player_bullet.dy = -player_bullet.dy
    end
    if math.abs(player.x - player_bullet.x) < 20 and math.abs(player.y - player_bullet.y) < 20 then
      player_bullet.active = false
      gun.has_ammo = true
    end

    --kill enemies
    for i, e in ipairs(enemies) do
      if math.abs(e.x - player_bullet.x) < 25 and math.abs(e.y - player_bullet.y) < 25 then
         if e.hitTimer <= 0  then
          e.hp = e.hp - 1
          e.hitTimer = 0.2
          play(sounds.enemy_killed)
            if e.hp <= 0 then
              if e.split == true then
                table.insert(enemies, { x = e.x - 12, y = e.y, w = 32, h = 32, speed = 90, hp = 1, hitTimer = 0.25, coins = 1, static = true, sprite = images.splitter_small})
                table.insert(enemies, { x = e.x + 12, y = e.y, w = 32, h = 32, speed = 90, hp = 1, hitTimer = 0.25, coins = 1, static = true, sprite = images.splitter_small})
              end
                for c = 1, e.coins do
                  table.insert(coins_list, { x = e.x + math.random(-10, 10), y = e.y + math.random(-10, 10), w = 12, h = 12})
                end
              table.remove(enemies, i)
            end
            break
        end
      end
    end

  end

  --spawner
  if spawner.active == false then
    spawner.x = math.random(60, 700)
    spawner.y  = math.random(60, 500)
    spawner.timer = 2
    spawner.active = true
  else
    spawner.timer = spawner.timer - dt
    if spawner.timer <= 0 then
      local pick = math.random(1, 7)
      if pick == 1 then
       table.insert(enemies, { x = spawner.x, y = spawner.y, w = 32, h = 32, speed = 70, hp = 2, hitTimer = 0, coins = 2, moving = true, sprite = images.enemy})
      elseif pick == 2 then
        table.insert(enemies, { x = spawner.x, y = spawner.y, w = 32, h = 32, speed = 140, hp = 1, hitTimer = 0, coins = 1, moving = true, sprite = images.fast_enemy})
      elseif pick == 3 then
        table.insert(enemies, { x = spawner.x, y = spawner.y, w = 32, h = 32, speed = 35, hp = 3, hitTimer = 0, coins = 3, moving = true, sprite = images.buff_enemy})
      elseif pick == 4 then
        table.insert(enemies, { x = spawner.x, y = spawner.y, w = 32, h = 32, speed = 35, hp = 1, hitTimer = 0, coins = 2, shootTimer = 2, moving = true, sprite = images.shooter_enemy})
      elseif pick == 5 then
        table.insert(enemies, { x = spawner.x, y = spawner.y, w = 32, h = 32, speed = 35, hp = 1, hitTimer = 0, coins = 2, split = true, static = true, sprite = images.splitter_big})
      elseif pick == 6 then
        table.insert(enemies, { x = spawner.x, y = spawner.y, w = 32, h = 32, speed = 500, hp = 2, hitTimer = 0, coins = 2, dasher = true, dashing = false, dashTimer = 0, dashCooldown = 1, dashDx = 0, dashDy = 0, static = true, sprite = images.dasher})
      else
        table.insert(enemies, { x = spawner.x, y = spawner.y, w = 32, h = 32, speed = 0, hp = 2, hitTimer = 0, coins = 3, pulseTimer = 1.0, fired = false, static = true, sprite = images.pulse_beam})
      end
      spawner.active = false
    end
  end

  for _, e in ipairs(enemies) do

    --pulse beam
    if e.pulseTimer then
      e.pulseTimer = e.pulseTimer - dt

      if e.pulseTimer <= 0.5 and e.fired == false then
        e.fired = true
        for j = 1, 8 do
          local ringAngle = (j / 8) * math.pi * 2
          table.insert(enemy_bullets, { x = e.x + 8, y = e.y + 8, w = 22, h = 22, dx = math.cos(ringAngle) * 160, dy = math.sin(ringAngle) * 160 })
        end
      end

      if e.pulseTimer <= 0 then
        table.remove(enemies, i)
        break
      end
    end

    --dasher
    if e.dasher == true then
      if e.dashCooldown > 0 then
        e.dashCooldown = e.dashCooldown - dt
      end

    if e.dashing == true then
      e.x = e.x + e.dashDx * dt
      e.y = e.y + e.dashDy * dt
      e.dashTimer = e.dashTimer - dt
      if e.dashTimer <= 0 then
        e.dashing = false
      end
    elseif e.dashCooldown <= 0 then
      local angle = math.atan2(player.y - e.y, player.x - e.x)
      e.dashing = true
      e.dashTimer = 0.2
      e.dashCooldown = 1.0
      e.dashDx = math.cos(angle) * e.speed
      e.dashDy = math.sin(angle) * e.speed
    end
    else
      local angle = math.atan2(player.y - e.y, player.x - e.x)
      e.x = e.x + math.cos(angle) * e.speed * dt
      e.y = e.y + math.sin(angle) * e.speed * dt
    end

    if e.hitTimer > 0 then
      e.hitTimer = e.hitTimer - dt
    end

    if e.shootTimer then
      e.shootTimer = e.shootTimer - dt
      if e.shootTimer <= 0 then
        e.shootTimer = 2.5
        local bulletAngle = math.atan2(player.y - e.y, player.x - e.x)
        table.insert(enemy_bullets, {
          x = e.x + 8,
          y = e.y + 8,
          w = 22,
          h = 22,
          dx = math.cos(bulletAngle) * 180,
          dy = math.sin(bulletAngle) * 180,
        })
      end
    end

    --stop grouping
    for _, other in ipairs(enemies) do
      if e ~= other then
        if math.abs(e.x - other.x) < 20 and math.abs(e.y - other.y) < 20 then
          if e.x < other.x then e.x = e.x -1 else e.x = e.x + 1 end
          if e.y < other.y then e.y = e.y - 1 else e.y = e.y + 1 end
        end
      end
    end

    --enemy hits
    if math.abs(e.x - player.x) < 20 and math.abs(e.y - player.y) < 20 then
      if player.hurtTimer <= 0 and not player.dashing then
        shake = 0.1
        player.hp = player.hp - 1
        player.hurtTimer = 1
        play(sounds.hurt)

        --game over
        if player.hp <= 0 then
          gameOver = true
          shake = 0
          print("game over")
        end
      end
    end
  end

  --enemy bullets
  for i, b in ipairs(enemy_bullets) do
    b.x = b.x + b.dx * dt
    b.y = b.y + b.dy * dt

    if hitsWall(b) then
      table.remove(enemy_bullets, i)
      break
    end

    if math.abs(b.x - player.x) < 20 and math.abs(b.y - player.y) < 20 then
      if player.hurtTimer <= 0 and not player.dashing then
        shake = 0.1
        player.hp = player.hp - 1
        player.hurtTimer = 1
        play(sounds.hurt)
        if player.hp <= 0 then
          gameOver = true
          shake = 0
        end
      end
      table.remove(enemy_bullets, i)
      break
    end
  end

  --pick up coins
  for i, c in ipairs(coins_list) do
    --moves coins
    if math.abs(c.x - player.x) < 60 and math.abs(c.y - player.y) < 60 then
      local angle = math.atan2(player.y - c.y, player.x - c.x)
      c.x = c.x + math.cos(angle) * 250 * dt
      c.y = c.y + math.sin(angle) * 250 * dt
    end


    if math.abs(c.x - player.x) < 20 and math.abs(c.y - player.y) < 20 then
      coins = coins + 1
      play(sounds.coin_pickup)
      table.remove(coins_list, i)
      break
    end
  end
end
