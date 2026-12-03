local killTruckMath = G_requireLua("game/gamemodel/killTruck/killTruckMath")

--子弹
local bullet = class("bullet")

local speed = 330 --每秒走多少像素

local duration = 0.8

local track = { --弹道配置
	scale = {s1 = 1, s2 = 0.75, s4 = 0.5}, --缩放比例，2条弹道和4条弹道的
	posy = G_SH - 660, --弹道y方向的坐标，每一列都一样
	--每一列的弹道x方向坐标以及旋转角度
	c1 = {p1 = {80}, p2 = {50, 100}, p4 = {40, 60, 90, 110}, rotate = 11.5},
	c2 = {p1 = {200}, p2 = {170, 220}, p4 = {160, 180, 210, 230}, rotate = 6.5},
	c3 = {p1 = {327}, p2 = {307, 347}, p4 = {285, 308, 342, 370}, r4 = {2, 0, 0, -2}, rotate = 0},
	c4 = {p1 = {460}, p2 = {435, 485}, p4 = {420, 445, 470, 495}, rotate = -6.5},
	c5 = {p1 = {580}, p2 = {555, 605}, p4 = {555, 570, 590, 605}, rotate = -11.5},
}

local bscale = {b = 1.4, e = 0.8} --弹道缩放比例

function bullet:ctor(tag, dmg, belongTank)
	self.tag = tag --子弹序列号
	self.dmg = dmg --子弹伤害
	self.belongTank = belongTank --发射子弹的坦克

	local cdd = track["c"..self.belongTank.col]

	self.sprite = CCSprite:createWithSpriteFrameName("newUI_check_1.png")
    G_setP(self.sprite, ccp(cdd.p1[1], track.posy))
    self.sprite:setScale(bscale.b)
    self.sprite:setRotation(cdd.rotate)
    self.sprite:setVisible(false)

    local bn = killTruckMath:getBulletNum(self.belongTank.kind)
	self.ddsp = CCSprite:createWithSpriteFrameName("acHhjs_dandao1.png")
	self.ddsp:setAnchorPoint(ccp(0.5, (545 - 507.5) / 545))
	self.ddsp:setScaleX(track.scale["s"..bn] or 1)
	if cdd["r"..bn] then
		self.ddsp:setRotation(cdd["r"..bn][self.tag])
	else
		self.ddsp:setRotation(cdd.rotate)
	end
	G_setP(self.ddsp, self:pos())
	G_setBlendFunc(self.ddsp, GL_SRC_ALPHA, GL_ONE)
    G_playFrame(self.ddsp, {frmn = 15, perdelay = duration / 15, frname = "acHhjs_dandao", callback = function ( ... )
    	
    	if self.ddsp then
    		self.ddsp:removeFromParentAndCleanup(true)
	    	self.ddsp = nil
    	end
    	
    end})
end

function bullet:setParent(parent)
	if not self.sprite:getParent() then
        parent:addChild(self.sprite, self.belongTank.row * 10)
        parent:addChild(self.ddsp, self.belongTank.row * 9)
    end
end

function bullet:boom()
	if not self.belongTank.booming then
		self.belongTank.booming = true
		--播放爆炸效果
		local boomSp = CCSprite:createWithSpriteFrameName("acHhjs_fboom1.png")
	    G_playFrame(boomSp, {frmn = 8, perdelay = 0.1, frname = "acHhjs_fboom", callback = function ( ... )

	    	if boomSp.belongTank then
	    		boomSp.belongTank.booming = false
	    	end
	    	
	    	boomSp:removeFromParentAndCleanup(true)
	    	boomSp.belongTank = nil
	    	boomSp = nil
			
	    end})
	    boomSp:setScale(0.55)
	    G_setP(boomSp, ccp(G_getPx(self.sprite), G_getPy(self.sprite)))
	    self.sprite:getParent():addChild(boomSp, 8)
	    boomSp.belongTank = self.belongTank
	end

	self:destroy()
end

--检测是否与敌方单位碰撞
function bullet:isEnemyCollision(enemy)
	if (self.sprite:boundingBox():intersectsRect(enemy.sprite:boundingBox())) then
		return true
	end
	return false
end

function bullet:moveForward()
	local targetPos = killTruckMath:getEnemyGridPos(0, self.belongTank.col)

	local spawnArr = CCArray:create()
	spawnArr:addObject(CCMoveTo:create(duration, targetPos))
	spawnArr:addObject(CCScaleTo:create(duration, bscale.e))
	local spawnAnim = CCSpawn:create(spawnArr)

	local arr = CCArray:create()
	arr:addObject(spawnAnim)
	arr:addObject(CCCallFunc:create(function ( ... )
		
		self:boom()

	end))

	self.sprite:runAction(CCSequence:create(arr))
end

function bullet:fastTick(dt)
	for m = killTruckMath.row, 1, -1 do
		local enemy = killTruckVoApi:getEnemy(m, self.belongTank.col)
		if self.belongTank.col > 1 and not enemy then --如果没有找到敌人，那就看看是否有占两个格子的敌人，占两个格子的敌人数据放在左边那一列
			local ey = killTruckVoApi:getEnemy(m, self.belongTank.col - 1)
			if ey and ey.tag == 1 and ey.size == 2 then
				enemy = ey
			end
		end
		if enemy then
			if self:isEnemyCollision(enemy) then
				local die, remainDmg = enemy:beAttacked(self.dmg, self.belongTank)
				self.dmg = remainDmg
				if self.dmg == 0 then --攻击敌人后剩余伤害为0，则子弹需要爆炸消亡
					self:destroy()
					do break end
				end
			end
		end
	end
end

function bullet:pos()
	local cdd = track["c"..self.belongTank.col]
	local bn = killTruckMath:getBulletNum(self.belongTank.kind)

	return ccp(cdd["p"..bn][self.tag], track.posy)
end

function bullet:destroy()
	self.belongTank:removeBullet(self)

	if self.sprite and tolua.cast(self.sprite, "CCSprite") then
		self.sprite = tolua.cast(self.sprite, "CCSprite")
		self.sprite:stopAllActions()
		self.sprite:removeFromParentAndCleanup(true)
		self.sprite = nil
	end
	if self.ddsp and tolua.cast(self.ddsp, "CCSprite") then
		self.ddsp = tolua.cast(self.ddsp, "CCSprite")
		self.ddsp:stopAllActions()
		self.ddsp:removeFromParentAndCleanup(true)
		self.ddsp = nil
	end
	self.tag = nil
	self.dmg = nil
	self.belongTank = nil
	self = nil
end

return bullet