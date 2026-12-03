local enemy = class("enemy")

local config = G_requireLua("game/tankAdventure/config")
local state = config.state

local bullet = G_requireLua("game/tankAdventure/bullets/bullet")
local ParabolaBullet = G_requireLua("game/tankAdventure/bullets/ParabolaBullet")
local SkillBullet = G_requireLua("game/tankAdventure/bullets/SkillBullet")
local LinearBullet = G_requireLua("game/tankAdventure/bullets/LinearBullet")
local config = G_requireLua("game/tankAdventure/config")

function enemy:getTankPic()
	if self.enemyType == 6 then
		return "enemyType6_1.png"
	else
		return "enemyType"..(self.enemyType)..".png"
	end
end
function enemy:getTankBarrelPic()
	return "enemyType"..(self.enemyType).."_barrel_"
end

function enemy:ctor(parent, pos, id, enemyType,childNum)
	self.id = id
	self.enemyType = enemyType
	self.isDied = false
	self.dirtyHp = 0
	self.sprite = nil
	self.barrelSp = nil
	self.parent = parent
	self.cPos = pos
	self.isMoving = true
	self.isDestory = false
	local childNum = childNum or 5
	local hpBarScaleX = -1
	if self.enemyType == 6 then
		self.sprite = G_addSp(parent, pos, "enemyType6_6.png", {childNum = childNum, anchorCcp = Anchor.MiddleCenter, scale = 1, noTouch = true})
		self.spriteEff = G_addOneEff(self.sprite, getCenterPoint(self.sprite), 13, "enemyType6_", {startIdx=1,isblend=false,scale=1,anchorCcp=Anchor.MiddleCenter,delay=0.1})
		hpBarScaleX = 1
	else
		self.sprite = G_addSp(parent, pos, self:getTankPic(), {childNum = childNum, anchorCcp = Anchor.MiddleCenter, scale = 0.7, scaleX = -0.7, noTouch = true})
	end
	if tankAdventureVoApi:checkTankPicBarrel(2,self.enemyType) == true then
		self.barrelSp = G_addSp(self.sprite, ccp(0,0), self:getTankBarrelPic().."2.png", {anchorCcp = ccp(0,0), scale = 1})
	end

	self.hpbarBg = G_addSp(self.sprite, ccp(G_getW(self.sprite)/2,G_getH(self.sprite)), "tankAdventure_hpBar2Bg.png", {anchorCcp = ccp(0.5,0.5), scale = 1,childNum = 1})
	self.hpbar = AddProgramTimer(self.sprite, ccp(G_getW(self.sprite)/2,G_getH(self.sprite)), 74751, 11, " ", nil, "tankAdventure_hpBar2.png", 11,hpBarScaleX,nil,nil,nil,18,nil,childNum+1)
	self.hpbar:setPercentage(100)
	self.BMSize = 0.6

	self.hpbarBg:setVisible(false)
	self.hpbar:setVisible(false)
end

function enemy:setProperties(properties)
	self.atk = properties.atk
	self.hp = properties.hp
	self.maxhp = self.hp
	self.dirtyHp = self.hp
	self.move_speed = properties.move * config.gridWidth * 1.5 --移动速度
	self.atk_speed = 1 / properties.as --攻击速度
	self.atk_addtime = self.atk_speed --攻击累计时间，用于计算是否到达再次攻击时间
	self.range = properties.range * config.gridWidth * 1.25 + math.random(-10,10) --攻击距离
	if self.id > 3 then
		self.range = self.range * 1.3
	end
end

function enemy:moveForward(dt)
	local x = G_getPx(self.sprite) - dt * self.move_speed
	G_setPx(self.sprite, x)

	self.dis = G_getPx(self.sprite)
end

function enemy:attack()
	if self:isDirty() == true then
		do return end
	end
	if tankAdventureVoApi:getMainPlayer() ~= nil and tankAdventureVoApi:checkTankPicBarrel(2,self.enemyType) == true then
		local arr = CCArray:create()
		arr:addObject(CCCallFunc:create(function ( ... )
			self.barrelSp:setOpacity(0)
			G_addOneEff(self.sprite, ccp(0,0), 6, self:getTankBarrelPic(), {startIdx=2,isblend=false,scale=1,anchorCcp=ccp(0,0),delay=0.1,isOne=true})
		end))
		arr:addObject(CCDelayTime:create(0.1*5))
		arr:addObject(CCCallFunc:create(function ( ... )
			self.barrelSp:setOpacity(255)
		end))
		self.sprite:runAction(CCSequence:create(arr))
	end
	if tankAdventureVoApi:getMainPlayer() ~= nil then
		local LbStartPos
		if self.enemyType == 6 then
			LbStartPos = ccp(G_getPx(self.sprite) - 80, G_getPy(self.sprite) + G_getH(self.sprite, true) * 0.5 - 55)
		else
			LbStartPos = ccp(G_getPx(self.sprite) + G_getW(self.sprite, true) * 0.5 - 12, G_getPy(self.sprite) + G_getH(self.sprite, true) * 0.5 - 35)
		end
		local bobj = LinearBullet:create(self.parent, LbStartPos, self.atk, tankAdventureVoApi.bulletNum, tankAdventureVoApi:getMainPlayer(), true)
		tankAdventureVoApi:addBullet(bobj)
	end
end

function enemy:beAttacked(dmg)
	self.hp = self.hp - dmg
	self:updateHpBar()
	self:playNumEff(false,dmg)
	if self.hp <= 0 then
		self:destroy()
	end
end

function enemy:setDirtyHp(dmg)
	if self.dirtyHp > 0 and dmg > 0 then
		self.dirtyHp = self.dirtyHp - dmg
	end
end


function enemy:playNumEff(isAdd,dmg)
	if self.sprite and tolua.cast(self.sprite, "CCSprite") then
	else
		do
			return
		end
	end
	local hpStr, fontSrc = "", G_FontSrc
    if isAdd == true then
        hpStr = string.format("+%d", dmg)
        -- fontSrc = G_CrazyBattleGreenFontSrc
    else
        if dmg > 999 then
			hpStr = "-"..FormatNumber(dmg)
			hpStr = string.gsub(hpStr,"%.","x")
		else
			hpStr = "-"..dmg
		end
        fontSrc = G_LhljBattleDmgFontSrc
    end
    local hpLb = G_addBMLb(self.parent, ccp(G_getPx(self.sprite), G_getPy(self.sprite) + G_getH(self.sprite) * 0.5 + 20), hpStr, fontSrc, 24, {anchorCcp = Anchor.MiddleCenter, zorder = 50})
    hpLb:runAction(CCSequence:createWithTwoActions(CCMoveBy:create(0.5 * 1, ccp(0, 50)), CCCallFunc:create(function (...)
        hpLb:removeFromParentAndCleanup(true)
        hpLb = nil
    end)))
    hpLb:setScale(self.BMSize)
end

function enemy:updateHpBar()
	if self and self.hpbar and tolua.cast(self.hpbar, "CCProgressTimer") then
		if self.isDied or not self.sprite then
			do return end
		end
		self.hpbar:setPercentage(self.hp / self.maxhp * 100)
		if self.hp < self.maxhp then
			self.hpbarBg:setVisible(true)
			self.hpbar:setVisible(true)
		else
			self.hpbarBg:setVisible(false)
			self.hpbar:setVisible(false)
		end
	end
end

function enemy:isDirty()
	if self.dirtyHp <= 0 then
		return true
	end
	return false
end

function enemy:die()
	self.hp = 0
	self.isDied = true
	self.dirtyHp = 0
  	tankAdventureVoApi:delEnemy(self.id)
	tankAdventureVoApi:addEnemyCount()
end

--进入自己的攻击区域即可攻击
function enemy:isCanAttack()
	local my_pos = self.sprite:getParent():convertToWorldSpace(ccp(self.sprite:getPosition()))
	local player_pos = tankAdventureVoApi:getMainPlayer():getPosition()
	local disPoint = ccpSub(my_pos, player_pos)
	if disPoint.x > 0 and disPoint.x <= self.range then
		return true
	end
	return false
end

function enemy:update(dt)
	if self.isDied or not self.sprite then
		do return end
	end
	
	self.dis = G_getPx(self.sprite)

	--没有到攻击区域则一直移动直到可攻击状态
	if not self:isCanAttack() then
		self:moveForward(dt)
		self.isMoving = true
		if self.enemyType == 6 then
			self.spriteEff:setVisible(true)
			self.sprite:setOpacity(0)
		end
	else
		self.atk_addtime = self.atk_addtime + dt
		if self.atk_addtime >= self.atk_speed then
			self.atk_addtime = 0
			self:attack()
		end
		self.isMoving = false
		if self.enemyType == 6 then
			self.spriteEff:setVisible(false)
			if self.isDestory ~= true then
				self.sprite:setOpacity(255)
			end
		end
	end
end

function enemy:setTargetPos(targetPos)
	self.targetPos = targetPos
end

function enemy:boundingBox()
	local world_pos = self:getWorldPos()
	return CCRect(world_pos.x, world_pos.y, G_getW(self.sprite), G_getH(self.sprite))
end

function enemy:getWorldPos()
	return self.sprite:getParent():convertToWorldSpace(ccp(self.sprite:getPosition()))
end

function enemy:getPosition()
	if self.sprite and tolua.cast(self.sprite, "CCSprite") then
		return ccp(self.sprite:getPosition())
	else
		return self.cPos
	end
end

function enemy:destroy()
	self.isDestory = true
	local effScale = 1.4
	if self.enemyType == 6 then
		effScale = 2.2
	end

	local function trueDestory()
		self:die()
		if self.sprite and tolua.cast(self.sprite, "CCSprite") then
			self.sprite:stopAllActions()
			self.sprite:removeFromParentAndCleanup(true)
			self.sprite = nil
		end
		self.hpbar = nil
		self.atk = 0
		self.hp = 0
		self.dirtyHp = 0
		self.isDied = true
		self.id = -74751
		self.isMoving = false
	end

	local function playDEff()
		G_addOneEff(self.sprite,ccp(G_getW(self.sprite)/2,G_getH(self.sprite)/2-10), 12, "tankAdventure_dieEff_", {childNum=999,startIdx=1,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=effScale,anchorCcp=Anchor.MiddleCenter,delay=0.1})
	end

	local function setVis()
		if self.sprite and tolua.cast(self.sprite, "CCSprite") then
			self.sprite:setOpacity(0)
			self.hpbarBg:setVisible(false)
			self.hpbar:setVisible(false)
			if self.barrelSp then
				self.barrelSp:setOpacity(0)
				self.barrelSp:setVisible(false)
			end
		end
	end

	local ccDelay1 = CCDelayTime:create(0.1)
	local ccDelay2 = CCDelayTime:create(0.4)
	local ccDelay3 = CCDelayTime:create(0.7)
    local ccCallfunc1 = CCCallFunc:create(trueDestory)
    local ccCallfunc2 = CCCallFunc:create(playDEff)
    local ccCallfunc3 = CCCallFunc:create(setVis)

    local arr1 = CCArray:create()
    arr1:addObject(ccDelay1)
    arr1:addObject(ccCallfunc2)
	arr1:addObject(ccDelay2)
    arr1:addObject(ccCallfunc3)
    arr1:addObject(ccDelay3)
    arr1:addObject(ccCallfunc1)
    local seq1 = CCSequence:create(arr1)
	if self.sprite and tolua.cast(self.sprite, "CCSprite") then
		self.sprite:runAction(seq1)
	end

	-- if self.sprite and tolua.cast(self.sprite, "CCSprite") then
	-- 	self.sprite:stopAllActions()
	-- 	self.sprite:removeFromParentAndCleanup(true)
	-- 	self.sprite = nil
	-- end
	-- self.hpbar = nil
	-- self.atk = 0
	-- self.hp = 0
	-- self.dirtyHp = 0
	-- self.isDied = true
	-- self.id = -74751
	-- self.isMoving = false
end

return enemy