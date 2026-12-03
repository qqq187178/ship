local bullet = class("bullet")

function bullet:ctor(parent, pos, dmg, id, target, enemy)
	-- self.sprite = G_addSp(parent, pos, "greenArrowsIcon.png", {anchorCcp = Anchor.MiddleCenter, scale = 0.5})
	self.dmg = dmg
	self.target = target
	self.id = id
	self.speed = 800
	self.isEnemyBult = false
	if enemy then
		self.isEnemyBult = enemy
	end
end

function bullet:update(dt)
	if not self.sprite then
		do return end
	end

	--如果自己绑定的敌人目标死亡了，则子弹攻击无效了
	if not self.target or (self.target and self.target.isDied) then
		self:destroy()
		do return end
	end
	
	if self:checkHit() then
		self.target:beAttacked(self.dmg)
		self:destroy()
	end
end

--追踪目标
function bullet:trackingTarget(dt)
 	local targetPos = self.target:getWorldPos()
 	local myPos = ccp(self.sprite:getPosition())
 	local deltax = targetPos.x - myPos.x
 	local deltay = targetPos.y - myPos.y
 	local angle = 0
 	if deltax > 0 and deltay > 0 then
 		angle = math.atan(math.abs(deltay / deltax))
 	elseif deltax < 0 and deltay > 0 then
 		angle = math.pi - math.atan(math.abs(deltay / deltax))
 	elseif deltax < 0 and deltay < 0 then
 		angle = math.pi + math.atan(math.abs(deltay / deltax))
 	elseif deltax > 0 and deltay < 0 then
 		angle = 2 * math.pi - math.atan(math.abs(deltay / deltax))
 	end

 	local x = self.speed * dt * math.cos(angle)
 	local y = self.speed * dt * math.sin(angle)

 	G_setP(self.sprite, ccp(myPos.x + x, myPos.y + y))
 	self.sprite:setRotation(math.deg(2 * math.pi - angle))
end

--以执行运动的方式计算命中点
function bullet:calculateHitPoint()
	local hitPoint = ccp(0, 0)
	local myPoint = ccp(self.sprite:getPosition())
	local targetPoint = self.target:getPosition()
	local D = ccpSub(myPoint, targetPoint)
    local THETA = ccpAngle(D, ccpSub(ccp(targetPoint.x - 100, targetPoint.y), targetPoint))

	local DD = ccpDistance(myPoint, targetPoint)
	local A = 1 - math.pow(self.speed / self.target.move_speed, 2)
	local B = -(2 * DD * math.cos(THETA))
	local C = DD * DD
	local DELTA = B * B - 4 * A * C
	if DELTA >= 0 then
		local F1 = (-B + math.sqrt(DELTA)) / (2 * A)
		local F2 = (-B - math.sqrt(DELTA)) / (2 * A)
		if (F1 > F2 and F2 > 0) or F1 < 0 then
			F1 = F2
		end
		hitPoint = ccp(targetPoint.x - F1, targetPoint.y)
	end
	if self.isEnemyBult == true then
		hitPoint = targetPoint
	else
		if self.target.isMoving ~= nil and self.target.isMoving == false then
			hitPoint = targetPoint
		end
	end
	local ANGLE = math.deg(ccpAngle(ccpSub(hitPoint, myPoint), ccpSub(ccp(myPoint.x + 100, myPoint.y), myPoint)))
	if hitPoint.y > myPoint.y then
		ANGLE = -ANGLE
	end

	return hitPoint, ANGLE
end

--检测是否击中目标
function bullet:checkHit()
	if (self.sprite:boundingBox():intersectsRect(self.target:boundingBox())) then
		return true
	end
	return false
end

function bullet:destroy()
	tankAdventureVoApi:delBullet(self.id)
	if not G_isNull(self.sprite) then
		self.sprite:removeFromParentAndCleanup(true)
	end
	self.sprite = nil
	self.target = nil
	self.dmg = 0
	self.id = 0
end

return bullet