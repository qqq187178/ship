--抛物线运动子弹
local bullet = G_requireLua("game/tankAdventure/bullets/bullet")
local config = G_requireLua("game/tankAdventure/config")
local state = config.state

local ParabolaBullet = class("ParabolaBullet", bullet)

function ParabolaBullet:ctor(parent, pos, dmg, id, target, enemy)
	self.super.ctor(self, parent, pos, dmg, id, target, enemy)
	self.sprite = G_addSp(parent, pos, "tankAdventure_normalAtk.png", {anchorCcp = Anchor.MiddleCenter, scale = 0.5})
	self.dmg = dmg
	self.target = target
	self.id = id
	self.isEnemyBult = false
	if enemy then
		self.isEnemyBult = enemy
	end
	self:start()
end

function ParabolaBullet:start()
	local startPoint = ccp(self.sprite:getPosition())
	local endPoint = self:calculateHitPoint()
	local dis = ccpDistance(endPoint, startPoint)

	local mt = dis / self.speed

	local midPoint = ccpMidpoint(endPoint, startPoint)
	local midHeight = dis * 0.5 * math.tan(30 * math.pi / 180)
	local THETA = ccpAngle(ccpSub(endPoint, startPoint), ccpSub(ccp(startPoint.x + 100, startPoint.y), startPoint))

	local q = ccp(0, 0)
	if startPoint.x < endPoint.x then
		q = ccp(midPoint.x - midHeight * math.sin(THETA), midHeight * math.cos(THETA) + midPoint.y)	
	else
		q = ccp(midPoint.x + midHeight * math.sin(THETA), midHeight * math.cos(THETA) + midPoint.y)
	end
	if dis < 100 then
		q = midPoint
	end

    local bezier = ccBezierConfig()
    bezier.controlPoint_1 = q
    bezier.controlPoint_2 = q
    bezier.endPosition = endPoint

    self.sprite:runAction(CCBezierTo:create(mt, bezier))

    self.curPos = startPoint
    self.lastPos = startPoint
	self.endPoint = endPoint
end

--计算角度
function ParabolaBullet:getAngle()
	local r = 0

	self.curPos = ccp(self.sprite:getPosition())
  	
  	local lenX, lenY = math.abs(self.curPos.x - self.lastPos.x), math.abs(self.curPos.y - self.lastPos.y)

  	if(self.curPos.y > self.lastPos.y) then --向上运动
	    r = -1 * math.atan2(lenY, lenX) * 180 / math.pi
 	else --向下运动
     	r = math.atan2(lenY, lenX) * 180 / math.pi
  	end

	self.lastPos = self.curPos

  	return r
end

function ParabolaBullet:update(dt)
	if not self.sprite then
		do return end
	end

	--如果自己绑定的敌人目标死亡了，则子弹攻击无效了
	if not self.target or (self.target and self.target.isDied) then
		self:destroy()
		do return end
	end

	local angle = self:getAngle()
	self.sprite:setRotation(angle)

	if self:checkHit() then
		self.target:beAttacked(self.dmg)
		self:destroy()
	end
end

--检测是否击中目标
function ParabolaBullet:checkHit()
	if self.endPoint and self.sprite and self.sprite:getPosition() then
		if math.abs(self.endPoint.x - ccp(self.sprite:getPosition()).x) < 2 and math.abs(self.endPoint.y - ccp(self.sprite:getPosition()).y) < 2 then
			return true
		end
	end
	return false
end

return ParabolaBullet