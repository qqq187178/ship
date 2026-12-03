--主角随从攻击单位
local player = G_requireLua("game/tankAdventure/players/player")
local AttendantPlayer = class("AttendantPlayer", player)

local bullet = G_requireLua("game/tankAdventure/bullets/bullet")
local ParabolaBullet = G_requireLua("game/tankAdventure/bullets/ParabolaBullet")
local SkillBullet = G_requireLua("game/tankAdventure/bullets/SkillBullet")
local LinearBullet = G_requireLua("game/tankAdventure/bullets/LinearBullet")
local config = G_requireLua("game/tankAdventure/config")

local state = config.state

function AttendantPlayer:getTankPic()
	return "subTank"..(self.id)..".png"
end
function AttendantPlayer:getTankBarrelPic()
	return "subTank"..(self.id).."_barrel_"
end

function AttendantPlayer:ctor(idx,id, mainPlayer,parent)
	self.super.ctor(self, id)

	self.fight_pos = config.attendant_pos[idx]
	self.mainPlayer = mainPlayer
	self.parent = parent
	self.idx = idx
	self.id = id
	local petList = tankAdventureVoApi:getCfg().petslist
	for k, v in pairs(petList) do
		if v.id == self.id then
			self.petCfg = v
			do break end
		end
	end

	self.barrelSp = nil
	self.sprite = G_addSp(parent, self.fight_pos, self:getTankPic(), {anchorCcp = Anchor.MiddleCenter, scale = 0.6})
	self.smoke1 = G_addOneEff(self.sprite, ccp(G_getW(self.sprite)/2-50,G_getH(self.sprite)-40), 10, "tankAdventure_smokeEff_", {anchorCcp = ccp(0.5,0.5),delay=1/10,startIdx=1,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1.2,childNum=-1})
	self.smoke2 = G_addOneEff(self.sprite, ccp(G_getW(self.sprite)/2-50,20), 10, "tankAdventure_smokeEff_", {anchorCcp = ccp(0.5,0.5),delay=1/10,startIdx=1,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1.2,childNum=1})
	if tankAdventureVoApi:checkTankPicBarrel(1,self.id) == true then
		self.barrelSp = G_addSp(self.sprite, ccp(0,0), self:getTankBarrelPic().."2.png", {anchorCcp = ccp(0,0), scale = 1})
	end
end

function AttendantPlayer:initProperties()
	self:resetProperties()
end

function AttendantPlayer:resetProperties()
	self.atk = tankAdventureVoApi:getPropertyValue("atk")*self.petCfg.atkrate
	self.as = 1 / self.petCfg.as
	self.atk_addtime = self.as --攻击累计时间，用于计算是否到达再次攻击时间
	self.crt = tankAdventureVoApi:getPropertyValue("crt")
	self.cdmg = tankAdventureVoApi:getPropertyValue("cdmg")
end

--是否有敌人进入攻击范围
function AttendantPlayer:isHasEnemyCanAttack()
	local enemies = tankAdventureVoApi:getEnemies()
	if not enemies or not next(enemies) then
		return false
	end
	local epos = ccp(0, 0)
	for ek, eobj in pairs(enemies) do
		epos = eobj:getPosition()--eobj.sprite:getParent():convertToWorldSpace(ccp(eobj.sprite:getPosition()))
		if epos.x >= config.playeratk_area[1] and epos.x <= config.playeratk_area[2] then --敌人进入我方可攻击区域则视为有敌人可以攻击
			return true
		end
	end
	return false
end

--是否已经有敌人进入战场
function AttendantPlayer:isHasEnemyIntoBattlefield()
	local enemies = tankAdventureVoApi:getEnemies()
	if not enemies or not next(enemies) then
		return false
	end
	local epos = ccp(0, 0)
	for ek, eobj in pairs(enemies) do
		epos = eobj:getPosition()--eobj.sprite:getParent():convertToWorldSpace(ccp(eobj.sprite:getPosition()))
		if epos.x <= G_SW then
			return true
		end
	end
	return false
end

function AttendantPlayer:attack()
	local eobj = self:markTarget()
	if eobj then
		local realDmg = self:getRealDmg()
		eobj:setDirtyHp(realDmg)
		local bobj = LinearBullet:create(self.parent, ccp(G_getPx(self.sprite) + G_getW(self.sprite, true) * 0.5 - 12, G_getPy(self.sprite) + G_getH(self.sprite, true) * 0.5 - 35), realDmg, tankAdventureVoApi.bulletNum, eobj)
		tankAdventureVoApi:addBullet(bobj)
		local hitPoint = bobj:calculateHitPoint()
		eobj:setTargetPos(hitPoint)
	end
end

function AttendantPlayer:update(dt)
	if self.isDie then
		do return end
	end
	local game_state = tankAdventureVoApi:getGameState()
	if self.smoke1 and self.smoke2 then
		if game_state == state.BATTLEFIELD_SEARCHING_ENEMYS then
			self.smoke1:setVisible(true)
			self.smoke2:setVisible(true)
		else
			self.smoke1:setVisible(false)
			self.smoke2:setVisible(false)
		end
	end 
	if game_state == state.BATTLEFIELD_SEARCHING_ENEMYS then
		self:moveForward(dt)
		if self:isHasEnemyIntoBattlefield() then
			tankAdventureVoApi:setGameState(state.BATTLEFIELD_CAMERA_RESTTING)
		end
	elseif game_state == state.BATTLEFIELD_CAMERA_RESTTING then
		if self:moveToStand(dt) then
			tankAdventureVoApi:setGameState(state.BATTLEFIELD_FIGHTING)
		end
	elseif game_state == state.BATTLEFIELD_FIGHTING then
		if not self:isHasEnemyIntoBattlefield() then
			tankAdventureVoApi:setGameState(state.BATTLEFIELD_SEARCHING_ENEMYS)
		end
	end

	--从发现敌人战场复位开始到战斗结束之前都在攻击
	if game_state == state.BATTLEFIELD_CAMERA_RESTTING or game_state == state.BATTLEFIELD_FIGHTING then
		self.atk_addtime = self.atk_addtime + dt
		if self.atk_addtime >= self.as then

			if self:markTarget() and self.barrelSp then
				local arr = CCArray:create()
				arr:addObject(CCCallFunc:create(function ( ... )
					self.barrelSp:setOpacity(0)
					G_addOneEff(self.sprite, ccp(0,0), 6, self:getTankBarrelPic(), {startIdx=2,isblend=false,scale=1,anchorCcp=ccp(0,0),delay=0.1*self.as,isOne=true})
				end))
				arr:addObject(CCDelayTime:create(0.1*self.as*5))
				arr:addObject(CCCallFunc:create(function ( ... )
					self.barrelSp:setOpacity(255)
				end))
				self.sprite:runAction(CCSequence:create(arr))
			end
			self:attack()

			self.atk_addtime = 0
		end
	end

end

function AttendantPlayer:destroy()
	self.smoke1 = nil
	self.smoke2 = nil
	if self.sprite and tolua.cast(self.sprite, "CCSprite") then
		self.sprite:stopAllActions()
		self.sprite:removeFromParentAndCleanup(true)
		self.sprite = nil
	end
	self.hpbar = nil
	self.atk = 0
	self.hp = 0
	self.isDied = true
end

function AttendantPlayer:getRealDmg()
	local result = self.atk
	local totalTb = tankAdventureVoApi:getTotalTb()
	if totalTb and totalTb.pad then
		result = result + result * totalTb.pad
	end
	local r = tankAdventureVoApi:rand(0, 99)
	if self.crt > 0 and r < (self.crt * 100) then --触发暴击
		result = result * self.cdmg
	end
	return math.ceil(result)
end

return AttendantPlayer