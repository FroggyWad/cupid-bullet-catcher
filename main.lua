local cupid = require("cupid")
local boss = require("boss")
local WIDTH, HEIGHT = 800, 600
local player = { x = 384, y = 284, w = 32, h = 32, speed = 150, moving = false, dashing = false, dashSpeed = 600, dashTimer = 0, dashCooldown = 0, dashDy = 0, dashDy = 0, hp = 3, hurtTimer = 0}
local gun = { x = 0, y = 0, w = 32, h = 32, angle = 0, ammo = 1, maxAmmo = 1}
local player_bullet = { x = 0, y = 0, w = 22, h = 22, speed = 200, dx = 0, dy = 0, active = false,}
--local cover = { x= 0, y = 0, w = 800, h = 600}
local spawner = { x = 0, y = 0, w = 32, h = 32, timer = 0, active = false}
local enemies = {}
local enemy_bullets = {}
local player_bullets = {}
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
local wave = 1
local waveTimer = 15
local win = false
local shake = 0

local shop = false
local hoveredButton = false
local shopStep = 1
local roundPower = "none"
local superShotReady = false
local shockwave_bullets = {}
local powerChoices = {}
local allPowers = {}

local bulletSize = 22
local bulletMagnet = 0
local ammoCost = 4
local sizeCost = 4
local magnetCost = 4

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

local function drawOutlinedText(text, x, y, width, align, scale)
  local s = scale or 1
  love.graphics.setColor(0, 0, 0)
  love.graphics.printf(text, x - 2, y, width / s, align, 0, s, s)
  love.graphics.printf(text, x + 2, y, width / s, align, 0, s, s)
  love.graphics.printf(text, x, y - 2, width / s, align, 0, s, s)
  love.graphics.printf(text, x, y + 2, width / s, align, 0, s, s)
  love.graphics.setColor(1, 1, 1)
  love.graphics.printf(text, x, y, width / s, align, 0, s, s)
end

--mouse hover
local function mouseOver(mx, my, x, y, w, h)
    return mx >= x and mx <= x + w and my >= y and my <= y + h
end

local function drawCard(sprite, x, y, w, h, title, desc, priceText)
  local mx, my = love.mouse.getPosition()
  local grow = 0
  if mouseOver(mx, my, x, y, w, h) then
    grow = 12
  end

  local cx = x - grow / 2
  local cy = y - grow / 2
  local cw = w + grow
  local ch = h + grow
  local scale = cw / w

  love.graphics.setColor(1, 1, 1)
  love.graphics.draw(sprite, cx, cy, 0, cw / sprite:getWidth(), ch / sprite:getHeight())
  --name text
  love.graphics.setFont(smallFont)
  drawOutlinedText(title, cx + 8, cy + (132 * (ch / h)), cw - 16, "center", scale)

  --desc text
  love.graphics.setFont(tinyFont)
  drawOutlinedText(desc, cx + 12, cy + (174 * (ch / h)), cw - 24, "center", scale)

  --prices
  if priceText then
    love.graphics.setFont(smallFont)
    drawOutlinedText(priceText, x, y + h, w, "center")
  end
end

local function rollPowerChoices()
  local first = math.random(1, #allPowers)
  local second = math.random(1, #allPowers)
  while second == first do
    second = math.random(1, #allPowers)
  end
  powerChoices = { allPowers[first], allPowers[second]}
end


function love.load()
  boss.load()
  love.graphics.setDefaultFilter("nearest", "nearest")
  math.randomseed(os.time())

  --text
  tinyFont = love.graphics.newFont(10)
  smallFont = love.graphics.newFont(20)
  medFont = love.graphics.newFont(50)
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

  --menus
  images.menu = love.graphics.newImage("sprites/menu.png")
  images.win = love.graphics.newImage("sprites/you_win.png")
  images.shop_background = love.graphics.newImage("sprites/shop_background.png")
  images.button = love.graphics.newImage("sprites/button.png")

  --cards
  images.extra_bullet = love.graphics.newImage("cards/extra_bullet.png")
  images.bigger_bullet = love.graphics.newImage("cards/bigger_bullets.png")
  images.magnet = love.graphics.newImage("cards/magnet.png")
  images.ghost_split = love.graphics.newImage("cards/ghost_split.png")
  images.speed_up = love.graphics.newImage("cards/speed_up.png")
  images.double_size = love.graphics.newImage("cards/double_size.png")
  images.super_catch = love.graphics.newImage("cards/super_catch.png")
  images.shockwave = love.graphics.newImage("cards/shockwave.png")

  allPowers = {
    {id = "ghost", title = "Ghost Split", desc = "First wall bounce spawns a ghost bullet", sprite = images.ghost_split},
    {id = "speed", title = "Speed up", desc = "Every bounce makes the bullet go faster", sprite = images.speed_up},
    {id = "big", title = "Big bullet", desc = "Makes your bullet bigger", sprite = images.double_size},
    {id = "catch", title = "Super catch", desc = "Catching while catching makes your next bullet bigger and stronger", sprite = images.super_catch},
    {id = "shockwave", title = "Shockwave", desc = "Every time you catch the ball a ring of bullets spawn around you", sprite = images.shockwave}
  }


  --sounds
  sounds.shoot = love.audio.newSource("sfx/shoot.wav", "static")
  sounds.bounce = love.audio.newSource("sfx/bounce.wav", "static")
  sounds.dash = love.audio.newSource("sfx/dash.wav", "static")
  sounds.hurt = love.audio.newSource("sfx/hurt.wav", "static")
  sounds.enemy_killed = love.audio.newSource("sfx/enemy_killed.wav", "static")
  sounds.start_game = love.audio.newSource("sfx/start_game.wav", "static")
  sounds.coin_pickup = love.audio.newSource("sfx/coin_pickup.wav", "static")
  sounds.hover = love.audio.newSource("sfx/hover.wav", "static")
  sounds.click = love.audio.newSource("sfx/click.wav", "static")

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

  if win == true then
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(images.win, 0, 0, 0)
    return
  end

  --shop
  if shop == true then
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(images.shop_background, 0, 0, 0)

    if shopStep == 1 then
      --powerups
      love.graphics.setFont(bigFont)
      drawOutlinedText("Power-ups", 0, 10, WIDTH, "center")
      love.graphics.setFont(smallFont)
      drawOutlinedText("free power up for wave " .. wave, 0, 130, WIDTH, "center")

      local p1 = powerChoices[1]
      local p2 = powerChoices[2]
      drawCard(p1.sprite, 160, 175, 200, 260, p1.title, p1.desc, "FREE")
      drawCard(p2.sprite, 440, 175, 200, 260, p2.title, p2.desc, "FREE")
    else
      --upgrades
      love.graphics.setFont(bigFont)
      drawOutlinedText("shop", 0, 10, WIDTH, "center")
      love.graphics.setFont(smallFont)
      drawOutlinedText("coins: " .. coins, 0, 130, WIDTH, "center")

      local ammoPrice = "cost " .. ammoCost
      if gun.maxAmmo >= 36 then
        ammoPrice = "MAXED"
      end
      drawCard(images.extra_bullet, 65, 175, 200, 250, "+1 bullet", "Add an extra bullet to your gun", ammoPrice)

      local sizePrice = "cost " .. sizeCost
      if sizeCost >= 36 then
        sizePrice = "MAXED"
      end
      drawCard(images.bigger_bullet, 300, 175, 200, 250, "Bigger bullets", "Make your bullet bigger", sizePrice)

      local magnetPrice = "cost " .. magnetCost
      if magnetCost >= 36 then
        magnetPrice = "MAXED"
      end
      drawCard(images.magnet, 535, 175, 200, 250, "Magnet", "Increase coin pick-up range", magnetPrice)

      --mouse hover
      local mx, my = love.mouse.getPosition()
      local btnGrow = 0
      if mouseOver(mx, my, 300, 525, 200, 65) then
        btnGrow = 8
      end

      local bx = 300 - btnGrow / 2
      local by = 525 - btnGrow / 2
      local bw = 200 + btnGrow
      local bh = 65 + btnGrow
      love.graphics.setColor(1, 1, 1)
      love.graphics.draw(images.button, bx, by, 0, bw / images.button:getWidth(), bh / images.button:getHeight())
      love.graphics.setFont(medFont)
      drawOutlinedText("next", bx, by - (4 * (bh / 60)), bw, "center")
    end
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

  boss.draw()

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

  for _, b in ipairs(player_bullets) do
    if b.ghost == true then
      love.graphics.setColor(1, 1, 1, 0.5)
    else
      love.graphics.setColor(1, 1, 1, 1)
    end
    drawSprite(images.player_bullet, b)
  end

  love.graphics.setColor(1, 1, 1, 1)
  for _, sb in ipairs(shockwave_bullets) do
    drawSprite(images.player_bullet, sb)
  end

  love.graphics.setColor(1, 1, 1, 1)
  for _, b in ipairs(enemy_bullets) do
    drawSprite(images.enemy_bullet, b)
  end

  --hearts
  love.graphics.setColor(1, 1, 1)
  for i = 1, player.hp do
    love.graphics.draw(images.heart, 10 + (i - 1) * 60, 10, 0, 1.5, 1.5)
  end

  -- waves and wave timer text
  love.graphics.setFont(smallFont)
  drawOutlinedText("wave " .. wave, 0, 15, WIDTH, "center")
  love.graphics.setFont(medFont)

  if wave == 10 then
    drawOutlinedText("Defeat the BOSS", 0, 30, WIDTH, "center")
  else
    drawOutlinedText(math.ceil(waveTimer), 0, 30, WIDTH, "center")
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
    player_bullets = {}
    gun.ammo = 1
    spawner.active = false
    enemies = {}
    enemy_bullets = {}
    coins = 0
    coins_list = {}
    wave = 1
    waveTimer = 15
    win = false
    gameOver = false
    shop = false

    boss.reset()
    roundPower = "none"
    superShotReady = false
    shockwave_bullets = {}
    bulletSize = 22
    bulletMagnet = 0
    ammoCost = 4
    sizeCost = 4
    magnetCost = 4

  end


  if win == true and key == "space" then
    play(sounds.start_game)
    player.x = 384
    player.y = 284
    player.hp = 3
    player.hurtTimer = 0
    player.dashing = false
    player.dashCooldown = 0
    player_bullets = {}
    gun.ammo = 1
    spawner.active = false
    enemies = {}
    enemy_bullets = {}
    coins = 0
    coins_list = {}
    wave = 1
    waveTimer = 15
    win = false
    gameOver = false
    shop = false

    boss.reset()
    roundPower = "none"
    superShotReady = false
    shockwave_bullets = {}
    bulletSize = 22
    bulletMagnet = 0
    ammoCost = 4
    sizeCost = 4
    magnetCost = 4

  end

  --dashing
  if key == "space" and not player.dashing and player.dashCooldown <=0 and not menu == true and not shop == true then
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
  if not button == 1 then
    return
  end

  --shop mouse pressed stuff
  if shop == true then
    if shopStep == 1 then
      if mouseOver(x, y, 160, 175, 200, 260) then
        roundPower = powerChoices[1].id
        shopStep = 2
        play(sounds.click)
      elseif mouseOver(x, y, 440, 175, 200, 360) then
        roundPower = powerChoices[2].id
        shopStep = 2
        play(sounds.click)
      end
    else
      --buy +1 bullet
      if mouseOver(x, y, 65, 175, 200, 250) and coins >= ammoCost and gun.maxAmmo < 36 then
        coins = coins - ammoCost
        gun.maxAmmo = gun.maxAmmo + 1
        gun.ammo = gun.maxAmmo
        ammoCost = ammoCost + 4
        play(sounds.click)

      -- buy bigger bullets
      elseif mouseOver(x, y, 300, 175, 200, 250) and coins >= sizeCost and sizeCost < 36 then
        coins = coins - sizeCost
        bulletSize = bulletSize + 3
        sizeCost = sizeCost + 4
        play(sounds.click)

      --buy magnet
      elseif mouseOver(x, y, 535, 175, 200, 250)  and coins >= magnetCost and magnetCost < 36 then
        coins = coins - magnetCost
        bulletMagnet = bulletMagnet + 10
        magnetCost = magnetCost + 4
        play(sounds.click)

      elseif mouseOver(x, y, 300, 495, 200, 65) then
        play(sounds.start_game)
        gun.ammo = gun.maxAmmo
        player_bullets = {}
        shop = false
      end
    end
    return
  end

  if button == 1 and gun.ammo > 0 and not menu == true and not gameOver == true and not shop == true then -- only LMB
    play(sounds.shoot)
    shake = 0.1
    gun.ammo = gun.ammo - 1

    local size = bulletSize
    local dmg = 1
    if roundPower == "big" then
      size = size * 2
    end
    if superShotReady == true then
      size = size * 2
      dmg = 2
      superShotReady = false
    end

    table.insert(player_bullets, { x = (gun.x + gun.w / 2) - size / 2, y = (gun.y + gun.h / 2) - size / 2, w = size, h = size, dx = math.cos(gun.angle) * 200, dy = math.sin(gun.angle) * 200, damage = dmg, pickupTimer = 0.25, splitUsed = false, ghost = false, bouncesLeft = 0})
  end
end

function love.update(dt)

  if gameOver == true or menu == true or win == true or shop == true then
    return
  end

  if wave == 10 then
    if boss.active == false then
      win = true
    end
  else
    waveTimer = waveTimer - dt
    if waveTimer <= 0 then
      if wave < 10 then
        wave = wave + 1
        waveTimer = 15 + (wave * 5)
        enemies = {}
        enemy_bullets = {}
        lasers = {}
        spawner.active = false
        superShotReady = false

        player.x = 384
        player.y = 284
        player.hp = 3
        player_bullets = {}
        gun.ammo = 1

        if wave == 10 then
          boss.spawn()
        else
          boss.reset()
        end

        --open the shop
        rollPowerChoices()
        shopStep = 1
        shop = true
      else
        win = true
      end
    end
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

  --player bullets
  for i = #player_bullets, 1, -1 do
    local b = player_bullets[i]
    if b.pickupTimer > 0 then
      b.pickupTimer = b.pickupTimer - dt
    end

    local bounced = false

    b.x = b.x + b.dx * dt * 2
    if hitsWall(b) then
      play(sounds.bounce)
      b.x = b.x - b.dx * dt * 2
      b.dx = -b.dx
      bounced = true
    end

    b.y = b.y + b.dy * dt * 2
    if hitsWall(b) then
      play(sounds.bounce)
      b.y = b.y - b.dy * dt * 2
      b.dy = -b.dy
      bounced = true
    end

    if bounced == true then
      --speed up
      if roundPower == "speed" then
        local currentSpeed = math.sqrt(b.dx * b.dx + b.dy * b.dy)
        if currentSpeed <= 650 then
          b.dx = b.dx * 1.1
          b.dy = b.dy * 1.1
        end
      end

      --ghost split
      if roundPower == "ghost" and not b.ghost == true and not b.splitUsed == true then
        b.splitUsed = true
        table.insert(player_bullets, {x = b.x, y = b.y, w = b.w, h = b.h, dx = -b.dx, dy = -b.dy, damage = 1, pickupTimer = 0.25, splitUsed = true, ghost = true, bouncesLeft = 3})
      end

      --ghost deletes after 3 bounces
      if b.ghost == true then
        b.bouncesLeft = b.bouncesLeft - 1
        if b.bouncesLeft <= 0 then
          table.remove(player_bullets, i)
        end
      end

    end

    local playerCenterX = player.x + player.w / 2
    local playerCenterY = player.y + player.h / 2
    local bulletCenterX = b.x + b.w / 2
    local bulletCenterY = b.y + b.h / 2
    local catchDist = 16 + (b.w / 2)

    if not b.ghost and b.pickupTimer <= 0 and math.abs(playerCenterX - bulletCenterX) < catchDist and math.abs(playerCenterY - bulletCenterY) < catchDist then
      gun.ammo = gun.ammo + 1

      -- Super Catch
      if roundPower == "catch" and player.dashing == true then
        superShotReady = true
      end

      -- Shockwave
      if roundPower == "shockwave" then
        for k = 1, 8 do
          local ringAngle = (k / 8) * math.pi * 2
          table.insert(shockwave_bullets, { x = player.x + 8, y = player.y + 8, w = 22, h = 22, dx = math.cos(ringAngle) * 180, dy = math.sin(ringAngle) * 180 })
        end
      end

      table.remove(player_bullets, i)
    end

    --kill enemies
    for j, e in ipairs(enemies) do
      if math.abs(e.x - b.x) < 25 and math.abs(e.y - b.y) < 25 then
        if e.hitTimer <= 0 then
          e.hp = e.hp - (b.damage or 1)
          e.hitTimer = 0.2
          play(sounds.enemy_killed)
          if e.hp <= 0 then
            if e.split == true then
              table.insert(enemies, { x = e.x - 12, y = e.y, w = 32, h = 32, speed = 90, hp = 1, hitTimer = 0.25, coins = 1, static = true, sprite = images.splitter_small })
              table.insert(enemies, { x = e.x + 12, y = e.y, w = 32, h = 32, speed = 90, hp = 1, hitTimer = 0.25, coins = 1, static = true, sprite = images.splitter_small })
            end
            for c = 1, e.coins do
              table.insert(coins_list, { x = e.x + math.random(-10, 10), y = e.y + math.random(-10, 10), w = 12, h = 12 })
            end
            table.remove(enemies, j)
          end
          break
        end
      end
    end

    if boss.active and math.abs((boss.x + 50) - (b.x + b.w / 2)) < (50 + b.w / 2) and math.abs((boss.y + 50) - (b.y + b.h / 2)) < (50 + b.h / 2) then
      shake = boss.damage(b.damage or 1, sounds, shake)
    end

  end

  --shockwave bullets
  for i = #shockwave_bullets, 1, -1 do
    local sb = shockwave_bullets[i]
    sb.x = sb.x + sb.dx * dt * 2
    sb.y = sb.y + sb.dy * dt * 2

    if hitsWall(sb) then
      table.remove(shockwave_bullets, i)
    else
      --kill enemies
      for j, e in ipairs(enemies) do
        if math.abs(e.x - sb.x) < 25 and math.abs(e.y - sb.y) < 25 and e.hp then
          if e.hitTimer <= 0 then
            e.hp = e.hp - 1
            e.hitTimer = 0.2
            play(sounds.enemy_killed)
            if e.hp <= 0 then
              if e.split == true then
                table.insert(enemies, { x = e.x - 12, y = e.y, w = 32, h = 32, speed = 90, hp = 1, hitTimer = 0.25, coins = 1, static = true, sprite = images.splitter_small })
                table.insert(enemies, { x = e.x + 12, y = e.y, w = 32, h = 32, speed = 90, hp = 1, hitTimer = 0.25, coins = 1, static = true, sprite = images.splitter_small })
              end
              for c = 1, e.coins do
                table.insert(coins_list, { x = e.x + math.random(-10, 10), y = e.y + math.random(-10, 10), w = 12, h = 12 })
              end
              table.remove(enemies, j)
            end
            break
          end
        end
      end

      if Boss.active and math.abs((Boss.x + 50) - (sb.x + sb.w / 2)) < 61 and math.abs((Boss.y + 50) - (sb.y + sb.h / 2)) < 61 then
        shake = Boss.damage(1, sounds, shake)
      end

    end
  end

  --spawner
  if wave < 10 then
    if spawner.active == false then
      spawner.x = math.random(60, 700)
      spawner.y = math.random(60, 500)
      spawner.timer = math.max(0.3, 1.6 - (wave * 0.15))
      spawner.active = true
    else
      spawner.timer = spawner.timer - dt
      if spawner.timer <= 0 then
        local pick = 1
        if wave == 1 then
          pick = 1
        elseif wave == 2 then
          pick = math.random(1, 2)
        elseif wave == 3 then
          pick = math.random(2, 3)
        elseif wave == 4 then
          pick = math.random(1, 4)
        elseif wave == 5 then
          pick = math.random(1, 5)
        elseif wave == 6 then
          pick = math.random(4, 6)
        elseif wave == 7 then
          pick = math.random(3, 7)
        else
          pick = math.random(1, 7)
        end


      --enemies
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
        table.insert(enemies, { x = spawner.x, y = spawner.y, w = 32, h = 32, speed = 0, hp = 2, hitTimer = 0, coins = 4, pulseTimer = 1.0, fired = false, static = true, sprite = images.pulse_beam})
      end
      spawner.active = false
    end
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

  boss.update(dt, player, enemy_bullets, hitsWall, function()
      if player.hurtTimer <= 0 and not player.dashing then
        shake = 0.15
        player.hp = player.hp - 1
        player.hurtTimer = 1
        play(sounds.hurt)
        if player.hp <= 0 then
          gameOver = true
          shake = 0
        end
      end
    end)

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
    if math.abs(c.x - player.x) < (60 + bulletMagnet) and math.abs(c.y - player.y) < (60 + bulletMagnet) then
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
