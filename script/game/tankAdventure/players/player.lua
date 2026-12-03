local player = class("player")

local bullet = G_requireLua("game/tankAdventure/bullets/bullet")
local ParabolaBullet = G_requireLua("game/tankAdventure/bullets/ParabolaBullet")
local ParabolaBullet = G_requireLua("game/tankAdventure/bullets/LinearBullet")
local config = G_requireLua("game/tankAdventure/config")
local state = config.state

function player:ctor(id)
	self.id = id
	self.atk = 0
	self.as = 0
	self.fight_pos = ccp(0, 0)
	self.sprite = nil
	self.parent = nil
	self.move_speed = 0
end

function player:initProperties()
	self:resetProperties()
end

function player:resetProperties()
	self.atk = tankAdventureVoApi:getPropertyValue("atk")
	self.as = 1 / tankAdventureVoApi:getPropertyValue("as")
	self.atk_addtime = self.as --攻击累计时间，用于计算是否到达再次攻击时间
end

function player:moveForward(dt)
	local x = G_getPx(self.sprite) + dt * config.forward_speed
	if x >= self.fight_pos.x + config.forward_dis then
		x = self.fight_pos.x + config.forward_dis
	end
	G_setPx(self.sprite, x)
end

function player:moveToStand(dt)
	local x = G_getPx(self.sprite) - config.battlefield_recoverspeed * dt
	if x <= self.fight_pos.x then
		x = self.fight_pos.x
		G_setPx(self.sprite, x)
		return true
	end
	G_setPx(self.sprite, x)
	return false
end

function player:markTarget()
	local meobj = nil
	tankAdventureVoApi:sortEnemies()
	local enemies = tankAdventureVoApi:getEnemies()
	if enemies and next(enemies) then
		for ek, eobj in pairs(enemies) do
			if not eobj:isDirty() then
				meobj = eobj
				do break end
			end
		end
	end
	return meobj
end

function player:attack()
	local eobj = self:markTarget()
	if eobj then
		local bobj = LinearBullet:create(self.parent, ccp(G_getPx(self.sprite) + G_getW(self.sprite, true) * 0.5 - 12, G_getPy(self.sprite) + G_getH(self.sprite, true) * 0.5 - 35), self.atk, tankAdventureVoApi.bulletNum, eobj)
		tankAdventureVoApi:addBullet(bobj)
		local hitPoint = bobj:calculateHitPoint()
		eobj:setTargetPos(hitPoint)

		eobj:setDirtyHp(self.atk)
	end
end

function player:useSkill()
	
end

function player:playAttackAnim(callback)
	if callback then
		callback()
	end
end

function player:update(dt)
	if not self.sprite then
		do return end
	end
	local game_state = tankAdventureVoApi:getGameState()
	if game_state == state.BATTLEFIELD_SEARCHING_ENEMYS then
		self:moveForward(dt)
	elseif game_state == state.BATTLEFIELD_CAMERA_RESTTING then
		self:moveToStand(dt)
	end
	--从发现敌人战场复位开始到战斗结束之前都在攻击
	if game_state == state.BATTLEFIELD_CAMERA_RESTTING or game_state == state.BATTLEFIELD_FIGHTING then
		self.atk_addtime = self.atk_addtime + dt
		if self.atk_addtime >= self.as then
			self:attack()
			self.atk_addtime = 0
		end
	end
end

function player:getPosition()
	return ccp(self.sprite:getPosition())
end

function player:setPosition(pos)
	self.sprite:setPosition(pos)
end

function player:destroy()
	if self.sprite and tolua.cast(self.sprite, "CCSprite") then
		self.sprite:stopAllActions()
		self.sprite:removeFromParentAndCleanup(true)
		self.sprite = nil
	end
	self.atk = nil
	self.id = nil
	self.atk = nil
	self.as = nil
	self.fight_pos = nil

	self = nil
end

return player