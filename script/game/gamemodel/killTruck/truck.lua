--运钞车
local killTruckMath = G_requireLua("game/gamemodel/killTruck/killTruckMath")
local enemy = G_requireLua("game/gamemodel/killTruck/enemy")
local truck = class("truck", enemy)

local marchdust = {
	{s = 0.75, pos = {ccp(10, 80), ccp(73, 80)}, pos2 = {ccp(12.5, 82), ccp(71.5, 82)}},
	{s = 1, pos = {ccp(17, 116), ccp(170, 116)}, pos = {ccp(17, 116), ccp(170, 116)}},
} --坦克或运钞车移动灰尘的配置

function truck:ctor(kind, hp, row, col, data)
	self.super.ctor(self, 1, kind, row, col, data)

	self.hp = hp --运钞车血量
	self.maxHp = hp

	self.size = killTruckMath:getEnemySize(self.kind) --占用几列

	self:updateTex()
end

--获取运钞车的图片，根据kind来区分
function truck:getPic()
	return string.format("acHhjs_enemy%d.png", self.kind)
	-- if self.kind == 1 then
	-- 	if self.col >= 2 and self.col <= 4 then
	-- 		return "acHczb_truck1_1.png"
	-- 	else
	-- 		return "acHczb_truck1_2.png"
	-- 	end
	-- else
	-- 	return string.format("acHczb_truck%d.png", self.kind)
	-- end
end


function truck:updateTex()
	self.sprite = CCSprite:createWithSpriteFrameName(self:getPic())
	self.sprite:setTag(self.kind)
	self.sprite:setFlipX(self:isFlip())
	
	self.hpSprite = G_addSp(self.sprite, ccp(G_getW(self.sprite) - 40, G_getH(self.sprite) - 40), "acHhjs_hpNumBg.png", {anchorCcp = Anchor.MiddleLeft})
	self.hpLabel = G_addLb(self.hpSprite, getCenterPoint(self.hpSprite), self.hp, 18, {anchorCcp = Anchor.MiddleCenter, fColor = G_ColorRed, bold = true})
	if self.kind == 1 then
		if self.col >= 2 and self.col <= 4 then
			G_setP(self.hpSprite, ccp(G_getW(self.sprite) - 20, G_getH(self.sprite) - 10))
		else
			G_setP(self.hpSprite, ccp(G_getW(self.sprite) - 32, G_getH(self.sprite) - 10))
		end
	else
		G_setP(self.hpSprite, ccp(G_getW(self.sprite) - 56, G_getH(self.sprite) - 30))
	end
end

--受到攻击
function truck:beAttacked(dmg, fromTank)
	self.super.beAttacked(self, fromTank)
	if dmg > self.hp then
		dmg = dmg - self.hp --计算剩余伤害
		self.hp = 0
	else
		self.hp = self.hp - dmg
		dmg = 0
	end
	if self.hp <= 0 then
		--死亡
		self:die()
		return true, dmg
	else
		--更新血量
		self:updateHp()
	end
	return false, dmg
end

--移动
function truck:moveForward()
	self.super.moveForward(self)
	self:playMarchDust()
end

--行军烟尘
function truck:playMarchDust()
	local parent = self.sprite:getParent()
	local dustParentSp = G_addSp(parent, ccp(self.sprite:getPosition()), "td_ship_water1.png", {opacity=0, anchorCcp = Anchor.MiddleCenter, size = CCSize(G_getW(self.sprite), G_getH(self.sprite)), childNum = self.row - 1, scale = self:getScale(self.row - 1)})

	local dt = 0.5
	local dustSp = G_addSp(dustParentSp, ccp(G_getW(dustParentSp)/2, G_getH(dustParentSp)/2), "td_ship_water1.png", {anchorCcp = ccp(0.5,0.5)})
    dustSp:setRotation(90)
    if self.kind == 1 then
    	dustSp:setScaleY(0.75)
    else
    	dustSp:setScaleY(1.8)
    	dustSp:setPositionY(dustSp:getPositionY()-25)
    end
    G_playFrame(dustSp, {frmn = 10, perdelay = 0.07, frname = "td_ship_water", forever = {0}})

    local arr = CCArray:create()
    arr:addObject(CCDelayTime:create(0.3))
    arr:addObject(CCFadeTo:create(0.4, 0))
    arr:addObject(CCCallFunc:create(function ( ... )
    	dustSp:stopAllActions()
    	dustSp:removeFromParentAndCleanup(true)
    	dustSp = nil
    end))
    dustSp:runAction(CCSequence:create(arr))

	local targetPos = killTruckMath:getEnemyGridPos(self.row, self.col, self.kind, true, self.tag)
	local arr = CCArray:create()
	arr:addObject(CCMoveTo:create(dt, targetPos))
	arr:addObject(CCScaleTo:create(dt, self:getScale()))
	local spwanAnim = CCSpawn:create(arr)
	dustParentSp:runAction(CCSequence:createWithTwoActions(spwanAnim, CCCallFunc:create(function ( ... )
		
	end)))
end

function truck:updateHp()
	if self.hpLabel and tolua.cast(self.hpLabel, "CCLabelTTF") then
		self.hpLabel = tolua.cast(self.hpLabel, "CCLabelTTF")
		self.hpLabel:setString(self.hp)
	end
end

function truck:isFlip()
	if self.kind == 1 and self.col == 1 then
		return true
	end
	return false
end

--运钞车死亡
function truck:die()

	-- 掉落宝箱奖励
	self:showRewardBoxGet()

	self.super.die(self)

	killTruckVoApi:updateKillTruckNum()
	killTruckVoApi:subEnemyNum()

	self.hpSprite = nil
	self.hpLabel = nil
	self.hp = nil
	self = nil
end

function truck:getMaxHp()
	return self.maxHp
end

function truck:beforeDestroy()
	acHhjsVoApi:updateSyncData(self)
end

-- 显示宝箱奖励掉落
function truck:showRewardBoxGet()
	local boxKey = acHhjsVoApi:getEnemyRewardBox(self:getFloor(), self.kind)
	local propData = {hhjs={{[boxKey]=1,index=1}}}
	FormatItem2(propData,false,true)
	acHhjsVoApi:updateRewardBoxNum(boxKey)
end

return truck