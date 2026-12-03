--敌人
local enemy = class("enemy")
local killTruckMath = G_requireLua("game/gamemodel/killTruck/killTruckMath")

local dizz = {{0.85, 1}, {0.7, 0.7, 0.8, 0.85}}
local hitscale = {0.8, 0.8, 0.65, 0.65, 0.50, 0.50} --命中爆炸缩放比例配置
local egridscale = { --敌方单位不同行的缩放比例
	{[0] = 0.55, [1] = 0.65, [2] = 0.70, [3] = 0.90, [4] = 0.90, [5] = 1, [6] = 1},
	{[0] = 0.55, [1] = 0.65, [2] = 0.75, [3] = 0.85, [4] = 0.95, [5] = 1, [6] = 1},
}

--tag 1 坦克或运钞车 2 弹药
function enemy:ctor(tag, kind, row, col, data)
	self.tag = tag
	self.kind = kind --类型
	self.row = row --所在行
	self.col = col --所在列
	self.totalData = data -- 怪物的所有属性 (enemyType为怪物类型)
	self.isMoving = false --是否在移动
end

function enemy:getPic()

end

function enemy:updateTex()

end

function enemy:setParent(parent)
	if self.sprite and not self.sprite:getParent() then
		self.sprite:setScale(self:getScale())
        parent:addChild(self.sprite, self.row)
    end
end

--移动
function enemy:moveForward()
	self.row = self.row + 1

	if self.row > killTruckMath.row then --移动到最后一行 则敌人胜利
		self.row = killTruckMath.row
		
		return false
	else
		self.isMoving = true

		local dt = 0.5

		local targetPos = killTruckMath:getEnemyGridPos(self.row, self.col, self.kind, true, self.tag)
		local arr = CCArray:create()
		arr:addObject(CCMoveTo:create(dt, targetPos))
		arr:addObject(CCScaleTo:create(dt, self:getScale()))
		local spwanAnim = CCSpawn:create(arr)
		self.sprite:runAction(CCSequence:createWithTwoActions(spwanAnim, CCCallFunc:create(function ( ... )
			self.isMoving = false
		end)))

		self.sprite:getParent():reorderChild(self.sprite, self.row)

		return true
	end
end

--受到攻击, 播放击中爆炸效果
function enemy:beAttacked(fromTank)
	if self.fromTank and fromTank == self.fromTank then
		do return end
	end
	self.fromTank = fromTank
	local boomSp = CCSprite:createWithSpriteFrameName("acHhjs_nboom1.png")
    G_playFrame(boomSp, {frmn = 10, perdelay = 0.1, frname = "acHhjs_nboom", callback = function ( ... )
    	
    	boomSp:removeFromParentAndCleanup(true)
    	boomSp = nil
    	self.fromTank = nil

    end})
    G_setP(boomSp, ccp(G_getPx(self.sprite), G_getPy(self.sprite)))
    boomSp:setScale(hitscale[self.row])
    self.sprite:getParent():addChild(boomSp, 8)
end

function enemy:fastTick(ft)

end

function enemy:beforeDestroy()
	
end

function enemy:die()

	self:beforeDestroy()

	killTruckVoApi:setEnemy(nil, self.row, self.col)

	local ft = 1 / 30
	local scale = self.sprite:getScale()

	local scaleAnimArr = CCArray:create()
	scaleAnimArr:addObject(CCScaleTo:create(2 * ft, scale * 1.2))
	scaleAnimArr:addObject(CCScaleTo:create(5 * ft, scale))
	scaleAnimArr:addObject(CCCallFunc:create(function ( ... )
		self:destroy()
	end))

	local fadeAnimArr = CCArray:create()
	fadeAnimArr:addObject(CCDelayTime:create(2 * ft))
	fadeAnimArr:addObject(CCFadeTo:create(5 * ft, 0))

	self.sprite:runAction(CCSequence:create(scaleAnimArr))
	self.sprite:runAction(CCSequence:create(fadeAnimArr))
end

function enemy:getScale(row)
	local scale = 1
	if self.tag == 2 then
		scale = 0.55 * egridscale[1][row or self.row]
	else
		scale = egridscale[self.kind][row or self.row]
	end
	return scale
end

--沉默两回合效果
function enemy:addSilentEffect()
	if not self.sprite.silentSp and self.tag == 1 then
		local silentSp = G_addSp(self.sprite, getCenterPoint(self.sprite), "acHhjs_dizz1.png", {anchorCcp = Anchor.MiddleCenter})
		G_setBlendFunc(silentSp, GL_SRC_ALPHA, GL_ONE)
		silentSp:setScale(dizz[self.tag][self.kind])
		G_playFrame(silentSp, {frmn = 13, perdelay = 1 / 10, frname = "acHhjs_dizz", forever = {0}})
		self.sprite.silentSp = silentSp
	end
end

--沉默两回合效果
function enemy:removeSilentEffect()
	if self.sprite.silentSp and tolua.cast(self.sprite.silentSp, "CCSprite") then
		self.sprite.silentSp:stopAllActions()
		self.sprite.silentSp:removeFromParentAndCleanup(true)
		self.sprite.silentSp = nil
	end
end

function enemy:getType()
	local t = 1
	if self.totalData and self.totalData.enemyType then
		t = self.totalData.enemyType
	end
	return t
end

function enemy:getFloor()
	local f = 1
	if self.totalData and self.totalData.f then
		f = self.totalData.f
	end
	return f
end

function enemy:destroy()
	self:removeSilentEffect()
	self.sprite:stopAllActions()
	self.sprite:removeFromParentAndCleanup(true)
	self.sprite = nil

	self.kind = nil
	self.row = nil
	self.col = nil
	self.isMoving = nil
	self.tag = nil
	self.fromTank = nil
	self = nil
end

return enemy