--坦克
local tank = class("tank")

local bullet = G_requireLua("game/gamemodel/killTruck/bullet")
local killTruckMath = G_requireLua("game/gamemodel/killTruck/killTruckMath")

local fireInterval = 0.1

--开火效果缩放{炮头开火个数，开火效果缩放比例, 开火位置偏移}
local fireCfg = {{1, 0.8, ccp(0, -29)}, {2, 0.8, ccp(12, -20)}, {2, 1, ccp(20, -12)}, {2, 1, ccp(20, -12)}, {2, 1, ccp(22, -19)}, {2, 1, ccp(22, -12)}, {2, 1, ccp(12, -20)}, {2, 1, ccp(28.5, -12)}, {2, 1, ccp(22, -12), 3}}

function tank:ctor(kind, row, col)
	self.kind = kind --坦克类型
	self.row = row --坦克所在行
	self.col = col --坦克所在列

	self.bullets = {} --已开火的子弹列表

	self.isFiring = false
end

function tank:pic()
	if self.kind <= killTruckMath.kindMax then
		return string.format("acHhjs_ship%d.png", self.kind)
	else
		return "acHhjs_ship9.png"
	end
end

function tank:updateTex()
	if self.sprite and tolua.cast(self.sprite, "CCSprite") then
		self.sprite = tolua.cast(self.sprite, "CCSprite")
		if self.kind ~= tonumber(self.sprite:getTag()) then
			self:removeSprite()
		end
	end

	local damage = killTruckMath:getTankDamage(self.kind)

	if not self.sprite then
		self.sprite = CCSprite:createWithSpriteFrameName(self:pic())
		self.sprite:setTag(self.kind)

		self.damageNode = G_addNode(self.sprite, ccp(G_getW(self.sprite) * 0.5, G_getH(self.sprite) * 0.5 - (killTruckMath.tankPosOffset[self.kind] or killTruckMath.tankPosOffset[killTruckMath.kindMax])), {anchorCcp = Anchor.MiddleCenter, size = killTruckMath.gridSize})

		self.damageSp = G_addSp(self.damageNode, ccp(0, 0), "acHhjs_dmg.png", {anchorCcp = Anchor.MiddleLeft})
		self.damageLb = G_addLb(self.damageNode, ccp(0, 0), damage, 22, {anchorCcp = Anchor.MiddleLeft, bold = true})
	end
	if self.damageSp and self.damageLb then
		self.damageLb:setString(damage)
		local dw = G_getW(self.damageSp) + G_getW(self.damageLb)
		G_setP(self.damageSp, ccp(G_getW(self.damageNode) * 0.5 - dw * 0.5, G_getH(self.damageNode) * 0.5 - G_is5x(50,30)))
		G_setP(self.damageLb, ccp(G_getPx(self.damageSp) + G_getW(self.damageSp), G_getPy(self.damageSp)))
		self.sprite:setVisible(true)
	end
end

function tank:setParent(parent)
	if not self.sprite:getParent() then
        parent:addChild(self.sprite, self.row)
    end
end

--受到攻击
function tank:doFire()
	self:clearBullets()

	--如果所在列没有敌人，则无需开火
	if not killTruckVoApi:isCanFire(self.col) then
		do return end
	end

	self.isFiring = true
	self.fn = 0
	self.fireTime = -0.05
	self.booming = false

	local damage = killTruckMath:getTankDamage(self.kind)
	local bn = killTruckMath:getBulletNum(self.kind)
	local dmg = math.floor(damage / bn)
	local mod = math.floor(damage % bn)
	local array = {}

	if mod > 0 then
		for k = 1, mod do
			array[k]  = 1
		end
	end

	self.dmg = dmg
	self.array = array
	self.bn = bn

	if self.row == 2 then
		local btank = killTruckVoApi:getTank(self.row - 1, self.col)
		if btank then --前一排有坦克的话，第二排发射得加延迟时间，要不然弹道会重叠
			local bn = killTruckMath:getBulletNum(btank.kind)
			self.fireTime = self.fireTime - bn * fireInterval
		end
	end

	self:fireAnim()
end

function tank:fastTick(dt)
	if not self.isFiring then
		do return end
	end

	if self.fn >= self.bn then
		self.isFiring = false
		do return end
	end

	self.fireTime = self.fireTime + dt
	if self.fireTime >= fireInterval and self.fn < self.bn then
		self.fireTime = self.fireTime % fireInterval

		self.fn = self.fn + 1

		local damage = self.dmg + (self.array[self.fn] or 0)
		local bt = bullet:create(self.fn, damage, self)
		bt:setParent(self.sprite:getParent())
		bt:moveForward()

		self:addBullet(bt)
	end
end

function tank:fireAnim()
	local ft = 1 / 30
	local arr = CCArray:create()
	arr:addObject(CCMoveBy:create(ft, ccp(0, self.kind <= 3 and -5 or -8)))
	arr:addObject(CCCallFunc:create(function ( ... )
		local fireeg = fireCfg[self.kind] or fireCfg[killTruckMath.kindMax]
		for k = 1, fireeg[1] do
			local fireAnimSp = CCSprite:createWithSpriteFrameName("acHhjs_fire1.png")
			fireAnimSp:setScale(fireeg[2])
			G_setBlendFunc(fireAnimSp, GL_SRC_ALPHA, GL_ONE)
		    G_playFrame(fireAnimSp, {frmn = 20, perdelay = ft, frname = "acHhjs_fire", callback = function ( ... )
		    	
		    	fireAnimSp:removeFromParentAndCleanup(true)
		    	fireAnimSp = nil

		    end})
		    G_setP(fireAnimSp, ccp(G_getPx(self.sprite) + (fireeg[1] == 1 and fireeg[3].x or (2 * k - 3) * fireeg[3].x) + (fireeg[4] or 0), G_getPy(self.sprite) + G_getH(self.sprite) * 0.5 + fireeg[3].y))
		    fireAnimSp:setAnchorPoint(ccp(0.5, 0))
		    self.sprite:getParent():addChild(fireAnimSp, self.row - 1)
		end
	end))
	arr:addObject(CCMoveBy:create(3 * ft, ccp(0, self.kind <= 3 and 5 or 8)))
	self.sprite:runAction(CCSequence:create(arr))
end

function tank:addBullet(abullet)
	table.insert(self.bullets, abullet)
end

function tank:removeBullet(abullet)
	if next(self.bullets) then
		for k, v in pairs(self.bullets) do
			if v == abullet then
				table.remove(self.bullets, k)
				do break end
			end
		end
	end
end

function tank:clearBullets()
	for k, v in pairs(self.bullets) do
		if v and v.destroy and type(v.destroy) == "function" then
			v:destroy()
			v = nil
		end
	end

	self.bullets = {}

	self.isFiring = false
end

function tank:removeSprite()
	self.sprite:stopAllActions()
	self.sprite:removeFromParentAndCleanup(true)
	self.sprite = nil
	self.damageNode = nil
	self.damageSp = nil
	self.damageLb = nil
end

function tank:getKind()
	return self.kind
end

function tank:destroy()
	self:clearBullets()
	self:removeSprite()

	self.kind = nil
	self.row = nil
	self.col = nil
	self.isFiring = nil
	self.dmg = nil
	self.array = nil
	self.bn = nil
	self.fn = nil
	self.fireTime = nil
	self = nil
end

return tank