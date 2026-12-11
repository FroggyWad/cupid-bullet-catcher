local WIDTH, HEIGHT = 800, 600
local player = { x = 384, y = 284, w = 32, h = 32, speed = 150 }
local gun = { x = 0, y = 0, w = 32, h = 32, angle = 0, has_ammo = true}
local player_bullet = { x = 0, y = 0, w = 11, h = 11, speed = 300, angle = 0, active = false}

local walls = {
  { x = 0, y = 0, w = WIDTH, h = 40 },
  { x = 0, y = HEIGHT - 40, w = WIDTH, h = 40 },
  { x = 0, y = 0, w = 40, h = HEIGHT },
  { x = WIDTH - 40, y = 0, w = 40, h = HEIGHT },
}
local images = {}

--scale image
local function drawSprite(image, box)
    local scaleX = box.w / image:getWidth()
    local scaleY = box.h / image:getHeight()
    local originX = image:getWidth() / 2
    local originY = image:getHeight() / 2

    love.graphics.draw(image, box.x + box.w / 2, box.y + box.h / 2, box.angle or 0, scaleX, scaleY, originX, originY)
end


function love.load()
  love.graphics.setDefaultFilter("nearest", "nearest")

  images.player = love.graphics.newImage("sprites/player.png")
  images.player_gun = love.graphics.newImage("sprites/gun.png")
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
  drawSprite(images.player, player)
  drawSprite(images.player_gun, gun)

  if player_bullet.active == true then -- thats cool :) more unique than {} or :
    love.graphics.setColor(1, 1, 1)
    love.graphics.rectangle("fill", player_bullet.x, player_bullet.y, player_bullet.w, player_bullet.h)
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
    gun.has_ammo = false
    player_bullet.active = true
    player_bullet.y = (gun.y + gun.h / 2) - player_bullet.w / 2
    player_bullet.x = (gun.x + gun.w / 2) - player_bullet.h / 2
    player_bullet.angle = gun.angle
  end
end

function love.update(dt)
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

  local mx, my = love.mouse.getPosition()
  gun.angle = math.atan2(my - playerCenterY, mx - playerCenterX)

  gun.x = (playerCenterX + math.cos(gun.angle) * 25) - gun.w /2 -- https://love2d.org/forums/viewtopic.php?t=81063 this saved so much work, could reuse later.
  gun.y = (playerCenterY + math.sin(gun.angle) * 25) - gun.h /2
  --player_bullet.angle = gun.angle | could be usefull for later

  if player_bullet.active == true then
    player_bullet.x = player_bullet.x + math.cos(player_bullet.angle) * player_bullet.speed * dt
    player_bullet.y = player_bullet.y + math.sin(player_bullet.angle) * player_bullet.speed * dt

    if hitsWall(player_bullet) then
      player_bullet.active = false
      print("hit wall")
    end
  end

end
