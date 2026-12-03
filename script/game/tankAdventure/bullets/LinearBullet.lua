--线性子弹
local bullet = G_requireLua("game/tankAdventure/bullets/bullet")
local config = G_requireLua("game/tankAdventure/config")
local state = config.state

local LinearBullet = class("LinearBullet", bullet)

function LinearBullet:ctor(parent, pos, dmg, id, target, enemy)
	self.super.ctor(self, parent, pos, dmg, id, target, enemy)
	self.sprite = G_addSp(parent, pos, "tankAdventure_normalAtk.png", {childNum = 99,anchorCcp = Anchor.MiddleCenter, scale = 0.5})
	self.dmg = dmg
	self.target = target
	self.id = id
	self.isHit = false
	self.destoryFlag = false
	self.isEnemyBult = false
	self.parent = parent
	self.startPos = pos
	if enemy then
		self.isEnemyBult = enemy
	end
	self:start()
end

function LinearBullet:start()
	local startPoint = ccp(self.sprite:getPosition())
	local endPoint, ANGLE = self:calculateHitPoint()

	local dis = ccpDistance(endPoint, startPoint)

	local mt = dis / self.speed

	self.sprite:setRotation(ANGLE)
	self.sprite:setOpacity(0)

	local function showHit()
		G_addOneEff(self.sprite, ccpAdd(getCenterPoint(self.sprite),ccp(math.random(-40,40),math.random(-20,20))), 9, "tankAdventure_nHitAni_", {childNum = 99,startIdx=0,isblend=false,scale=1,anchorCcp=ccp(0.5,0.5),delay=0.1,isOne=true})
	end
	local function setHit()
		self.destoryFlag = true
	end
	local moveTo1 = CCMoveTo:create(mt, endPoint)
	local spawn1 = CCSpawn:createWithTwoActions(CCFadeTo:create(0.05, 0), moveTo1)
	local delay1 = CCDelayTime:create(0.05)
	local fadeTo1 = CCFadeTo:create(0,0)
	local callFunc1 = CCCallFuncN:create(showHit)
	local delay2 = CCDelayTime:create(1)
	local callFunc2 = CCCallFuncN:create(setHit)
	local acArr = CCArray:create()
	acArr:addObject(spawn1)
	acArr:addObject(delay1)
	acArr:addObject(fadeTo1)
	acArr:addObject(callFunc1)
	acArr:addObject(delay2)
	acArr:addObject(callFunc2)
	local seq = CCSequence:create(acArr)
	self.sprite:runAction(seq)
	self.endPoint = endPoint

	--426*102
	local lineAni = G_addOneEff(self.parent, self.startPos, 7, "tankAdventure_lineAni_", {childNum = 88,startIdx=1,isblend=false,scale=1,anchorCcp=ccp(0,0.5),delay=mt/7,isOne=true})
	lineAni:setScaleY(0.7)
	if self.isEnemyBult == true then
		lineAni:setScaleX(-(dis/426)*1)
		lineAni:setRotation(ANGLE-180)
	else
		lineAni:setScaleX((dis/426)*1)
		lineAni:setRotation(ANGLE)
	end
end

function LinearBullet:update(dt)
	if not self.sprite then
		do return end
	end

	--如果自己绑定的敌人目标死亡了，则子弹攻击无效了
	if not self.target or (self.target and self.target.isDied) then
		self:destroy()
		do return end
	end

	if self.isHit == false and self:checkHit() == true then
		self.target:beAttacked(self.dmg)
	end
	
	if self:checkCanDestory() == true then
		self:destroy()
	end
end

--检测是否删除子弹
function LinearBullet:checkHit()
	if self.endPoint and self.sprite and self.sprite:getPosition() then
		if math.abs(self.endPoint.x - ccp(self.sprite:getPosition()).x) < 2 and math.abs(self.endPoint.y - ccp(self.sprite:getPosition()).y) < 2 then
			self.isHit = true
			return true
		end
	end
	return false
end

--检测是否删除子弹
function LinearBullet:checkCanDestory()
	return self.destoryFlag
end

return LinearBullet