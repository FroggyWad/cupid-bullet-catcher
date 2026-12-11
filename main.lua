local cupid = require("cupid")
local WIDTH, HEIGHT = 800, 600
local player = { x = 384, y = 284, w = 32, h = 32, speed = 150, moving = false}
local gun = { x = 0, y = 0, w = 32, h = 32, angle = 0, has_ammo = true}
local player_bullet = { x = 0, y = 0, w = 22, h = 22, speed = 200, dx = 0, dy = 0, active = false,}

local walls = {
  { x = 0, y = 0, w = WIDTH, h = 40 },
  { x = 0, y = HEIGHT - 40, w = WIDTH, h = 40 },
  { x = 0, y = 0, w = 40, h = HEIGHT },
  { x = WIDTH - 40, y = 0, w = 40, h = HEIGHT },
}
local images = {}
local time = 0

--scale image
local function drawSprite(image, box)
    local scaleX = box.w / image:getWidth()
    local scaleY = box.h / image:getHeight()
    local originX = image:getWidth() / 2
    local originY = image:getHeight() / 2

    love.graphics.draw(image, box.x + box.w / 2, box.y + box.h / 2, box.angle or 0, scaleX, scaleY, originX, originY)
end

local function drawAnimated(sprite, box)
  local frame = 1
  if love.keyboard.isDown("w", "a", "s", "d") then
    frame = math.floor(time * sprite.fps) % sprite.frames + 1
  end
  local scaleX = box.w / sprite.width
  local scaleY = box.h / sprite.height
  love.graphics.draw(sprite.image, sprite.quads[frame], box.x, box.y, 0, scaleX, scaleY)
end

function love.load()
  love.graphics.setDefaultFilter("nearest", "nearest")

  images.player = cupid.sprite("sprites/player.png")
  images.player_gun = love.graphics.newImage("sprites/gun.png")
  images.player_bullet = love.graphics.newImage("sprites/player_bullet.png")
end

function love.draw()
  --makes the floor
  love.graphics.clear(0.55, 0.5, 0.7)

  love.graphics.setColor(0.25, 0.2, 0.35)
  for _, wall in ipairs(walls) do
    love.graphics.rectangle("fill", wall.x, wall.y, wall.w, wall.h)
  end

  --player art
  love.graphics.setColor(1, 1, 1)
  drawAnimated(images.player, player)
  drawSprite(images.player_gun, gun)



  if player_bullet.active == true then -- thats cool :) more unique than {} or :
    love.graphics.setColor(1, 1, 1)
    drawSprite(images.player_bullet, player_bullet)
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

function love.mousepressed(x, y, button, istouch, presses)
  if button == 1 and gun.has_ammo then -- only LMB
    player_bullet.active = true
    gun.has_ammo = false
    player_bullet.y = (gun.y + gun.h / 2) - player_bullet.w / 2
    player_bullet.x = (gun.x + gun.w / 2) - player_bullet.h / 2

    player_bullet.dx = math.cos(gun.angle) * player_bullet.speed
    player_bullet.dy = math.sin(gun.angle) * player_bullet.speed

  end
end

function love.update(dt)
  time = time + dt
  local dx, dy = 0, 0
  --player input
  if love.keyboard.isDown("a") then dx = -player.speed * dt end
  if love.keyboard.isDown("d") then dx = player.speed * dt end
  if love.keyboard.isDown("w") then dy = -player.speed * dt end
  if love.keyboard.isDown("s") then dy = player.speed * dt end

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
  --player_bullet.angle = gun.angle | could be usefull for later

  if player_bullet.active == true then
    player_bullet.x = player_bullet.x + player_bullet.dx * dt * 2
    if hitsWall(player_bullet) then
      player_bullet.x = player_bullet.x - player_bullet.dx * dt * 2
      player_bullet.dx = -player_bullet.dx
    end
      player_bullet.y = player_bullet.y + player_bullet.dy * dt * 2
    if hitsWall(player_bullet) then
      player_bullet.y = player_bullet.y - player_bullet.dy * dt * 2
      player_bullet.dy = -player_bullet.dy
    end
    if math.abs(player.x - player_bullet.x) < 20 and math.abs(player.y - player_bullet.y) < 20 then
      player_bullet.active = false
      gun.has_ammo = true
    end

  end

end
