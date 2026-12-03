--主角
local player = G_requireLua("game/tankAdventure/players/player")
local MainPlayer = class("MainPlayer", player)

local bullet = G_requireLua("game/tankAdventure/bullets/bullet")
local ParabolaBullet = G_requireLua("game/tankAdventure/bullets/ParabolaBullet")
local SkillBullet = G_requireLua("game/tankAdventure/bullets/SkillBullet")
local LinearBullet = G_requireLua("game/tankAdventure/bullets/LinearBullet")
local config = G_requireLua("game/tankAdventure/config")


local state = config.state

function MainPlayer:ctor(id, parent)
	self.super.ctor(self, id)

	self.fight_pos = config.playerfight_pos

	self.sprite = G_addSp(parent, self.fight_pos, "mainTank.png", {childNum = 5,anchorCcp = Anchor.MiddleCenter, scale = 0.8, noTouch = true})
	self.smoke1 = G_addOneEff(self.sprite, ccp(G_getW(self.sprite)/2-20,G_getH(self.sprite)-40), 10, "tankAdventure_smokeEff_", {anchorCcp = ccp(0.5,0.5),delay=1/10,startIdx=1,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1.2,childNum=-1})
	self.smoke2 = G_addOneEff(self.sprite, ccp(G_getW(self.sprite)/2-20,20), 10, "tankAdventure_smokeEff_", {anchorCcp = ccp(0.5,0.5),delay=1/10,startIdx=1,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1.2,childNum=1})
	self.barrelSp = G_addSp(self.sprite, ccp(0,0), "mainTank_barrel_2.png", {anchorCcp = ccp(0,0), scale = 1})
	self.buffSprite4 = G_addOneEff(self.sprite, ccp(G_getW(self.sprite)/2,G_getH(self.sprite)/2), 9, "tankAdventure_skill4_", {anchorCcp = ccp(0.5,0.5),delay=1/10,startIdx=0,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1})

	self.buffSprite4:setVisible(false)

    -- self.hpbar = AddProgramTimer(self.sprite, ccp(G_getW(self.sprite) * 0.5, G_getH(self.sprite)), 9, nil, nil, nil, "tankAdventure_hpBar.png", "tankAdventure_hpBarBg.png");

	AddProgramTimer(self.sprite, ccp(G_getW(self.sprite)/2,G_getH(self.sprite)), 74751, 11, " ", "tankAdventure_hpBar2Bg.png", "tankAdventure_hpBar2.png", 11,1.1,nil,nil,nil,18,nil,5+1)
	self.hpbar = self.sprite:getChildByTag(74751)
	self.hpbar = tolua.cast(self.hpbar, "CCProgressTimer")
	self.hpbar:setPercentage(100)
	-- self.hpbar:setScale(1 / self.sprite:getScale())

	self.isDied = false
	self.isAuto = false
	self.parent = parent
	self.buffTime4 = 0--只有一种攻击力buff，没有新增buff种类的打算
	self.buffDmgRate = 1
	self.skillCDTb = {}
	self.nSkillCD = 0--伤害类技能总cd
	self.BMSize = 0.6
end

function MainPlayer:changeAutoState(param)
	if param ~= nil then
		self.isAuto = param
	else
		if self.isAuto == false then
			self.isAuto = true
		else
			self.isAuto = false
		end
	end
end

function MainPlayer:getAutoState()
	return self.isAuto
end

function MainPlayer:getSkillCDTb()
	return self.skillCDTb
end

function MainPlayer:initProperties()
	self:resetProperties()
	self.hp = self.maxhp
end

function MainPlayer:fullHealth()
	if self.isDie then
		do return end
	end
	if self.maxhp ~= nil then
		self.hp = self.maxhp
	end
end

function MainPlayer:resetProperties()
	self.atk = tankAdventureVoApi:getPropertyValue("atk")
	self.maxhp = tankAdventureVoApi:getPropertyValue("hp")
	self.hpr = tankAdventureVoApi:getPropertyValue("hpr")
	self.crt = tankAdventureVoApi:getPropertyValue("crt")
	self.cdmg = tankAdventureVoApi:getPropertyValue("cdmg")
	self.as = 1 / tankAdventureVoApi:getPropertyValue("as")
	self.realAs = 1 / tankAdventureVoApi:getPropertyValue("as")
	self.dbl = tankAdventureVoApi:getPropertyValue("dbl")
	self.tpl = tankAdventureVoApi:getPropertyValue("tpl")
	self.multiAtkTimeInterval = 0.005--两连发或三连发的开火间隔
	self.maxMultiAtk, self.curMultiAtk = 0, 0

	self.atk_addtime = self.realAs --攻击累计时间，用于计算是否到达再次攻击时间
	self.ani_addtime = self.realAs --攻击累计时间，用于计算是否播放动画
end

--计算特性闪避率
function MainPlayer:beAttacked(dmg)
	if tankAdventureVoApi:getGameState() ~= state.BATTLEFIELD_FIGHTING then
		do return end
	end
	local totalTb = tankAdventureVoApi:getTotalTb()
	local r = tankAdventureVoApi:rand(0, 99)
	local vtP = 0
	if totalTb and totalTb.vt then
		vtP = totalTb.vt * 100
	end
	if vtP > 0 and r < vtP then --触发闪避
	else
		self.hp = self.hp - dmg
		if self.hp <= 0 then
			self:die()
		end
		self:playNumEff(false,dmg)
	end
end

function MainPlayer:playNumEff(isAdd,dmg)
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

function MainPlayer:updateHpBar()
	self.hpbar:setPercentage(self.hp / self.maxhp * 100)
end

function MainPlayer:recoverHp(dt)
	self.hp = self.hp + (dt * self.hpr)
	self.hp = math.min(self.hp, self.maxhp)
end

function MainPlayer:die()
	self.hp = 0
	self.isDied = true
	self.hpbar:setVisible(false)
	tankAdventureVoApi:setGameState(state.BATTLE_FAILED)
end

--是否有敌人进入攻击范围
function MainPlayer:isHasEnemyCanAttack()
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
function MainPlayer:isHasEnemyIntoBattlefield()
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

function MainPlayer:attack()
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

function MainPlayer:useSkill(idx,skillIdx)
	if self.nSkillCD > 0 then
		do
			return
		end
	end
	local skillCfg
	for k, v in pairs(tankAdventureVoApi:getCfg().skillslist) do
		if v.id and v.id == skillIdx then
			skillCfg = v
		end
	end
	if skillCfg == nil then
		do
			return
		end
	end
	if self.skillCDTb[idx] ~= nil and self.skillCDTb[idx][1] ~= nil and self.skillCDTb[idx][1] > 0 then
		do
			return
		end
	end
	if self.nSkillCD > 0 then
		do
			return
		end
	end
	if skillCfg.rangetype and skillCfg.rangetype == 0 then
		self.buffTime4 = self.buffTime4 + skillCfg.duringtime
		self.buffDmgRate = skillCfg.damagerate
		self.skillCDTb[idx] = {skillCfg.cd,skillCfg.cd}
	else
		local dmgRate = skillCfg.damagerate
		local eobj = self:markTarget()
		if eobj then
			-- eobj:setDirtyHp(self:getSkillRealDmg() * dmgRate)
			local skillDmg = self:getSkillRealDmg() * dmgRate
			local bobj = SkillBullet:create(self.parent, ccp(G_getPx(self.sprite), G_getPy(self.sprite)), skillDmg, tankAdventureVoApi.bulletNum, eobj, skillIdx)
			tankAdventureVoApi:addBullet(bobj)
			self.skillCDTb[idx] = {skillCfg.cd,skillCfg.cd}
			self.nSkillCD = 0.2
		end
	end
end

function MainPlayer:update(dt)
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
	-- if game_state == state.BATTLEFIELD_CAMERA_RESTTING or game_state == state.BATTLEFIELD_FIGHTING then

	
	if game_state == state.BATTLEFIELD_FIGHTING then
		local beginPosX, beginPosY = G_getPx(self.sprite), G_getPy(self.sprite)

		self.ani_addtime = self.ani_addtime + dt
		if self.ani_addtime >= self.realAs then
			if self:markTarget() then
				local arr = CCArray:create()
				arr:addObject(CCCallFunc:create(function ( ... )
					self.barrelSp:setOpacity(0)
					G_addOneEff(self.sprite, ccp(0,0), 6, "mainTank_barrel_", {startIdx=2,isblend=false,scale=1,anchorCcp=ccp(0,0),delay=0.1*self.realAs,isOne=true})
				end))
				arr:addObject(CCDelayTime:create(0.1*self.realAs*5))
				arr:addObject(CCCallFunc:create(function ( ... )
					self.barrelSp:setOpacity(255)
				end))
				self.sprite:runAction(CCSequence:create(arr))

				-- 坦克后移动作
				self.sprite:runAction(G_getActionSequence({CCMoveTo:create(0.1*self.realAs, ccp(beginPosX-10, beginPosY)), CCMoveTo:create(0.05*self.realAs, ccp(beginPosX, beginPosY))}))

			end
			self.ani_addtime = 0
		end

		self.atk_addtime = self.atk_addtime + dt
		if self.atk_addtime >= self.as then
			if self.maxMultiAtk == 0 then
				local mflag, an = self:isMultiAttack() --触发多连发机制
				if mflag == true then
					self.maxMultiAtk = an
					self.curMultiAtk = 0
					self.as = self.multiAtkTimeInterval
				end
			end

			self:attack()

			if self.maxMultiAtk > 0 then
				self.curMultiAtk = self.curMultiAtk + 1
				if self.maxMultiAtk > 0 and self.curMultiAtk >= self.maxMultiAtk then
					self.maxMultiAtk = 0
					self.curMultiAtk = 0
					self.as = 1 / tankAdventureVoApi:getPropertyValue("as") --恢复到正常的攻击速度
				end
			end

			self.atk_addtime = 0
		end
	end

	self:recoverHp(dt)
	self:updateHpBar()

	if self.buffTime4 > 0 then
		self.buffTime4 = self.buffTime4 - dt
		self.buffSprite4:setVisible(true)
	end
	if self.buffTime4 <= 0 then
		self.buffTime4 = 0
		self.buffSprite4:setVisible(false)
	end
	for k, v in pairs(self.skillCDTb) do
		if self.skillCDTb[k][1] > 0 then
			self.skillCDTb[k][1] = self.skillCDTb[k][1] - dt
		end
		if self.skillCDTb[k][1] <= 0 then
			self.skillCDTb[k][1] = 0
		end
	end
	self.nSkillCD = self.nSkillCD - dt
	if self.nSkillCD < 0 then
		self.nSkillCD = 0
	end

	if self.isAuto == true and game_state == state.BATTLEFIELD_FIGHTING then
		local skillBarTb = tankAdventureVoApi:getSkillTb()
		if skillBarTb then
			for k, v in pairs(skillBarTb) do
				if v then
					self:useSkill(k,v)
				end
			end
		end
	end
	
end
--除了玩家本身的二连发三连发属性，还有特性的额外炮弹属性。特性和基础属性单独计算
function MainPlayer:isMultiAttack()
	local r = tankAdventureVoApi:rand(0, 99)
	local result = false
	local bulletNum = 1
	if self.tpl > 0 and r < self.tpl * 100 then --触发三连发
		result = true
		bulletNum = 3
	else
		r = tankAdventureVoApi:rand(0, 99)
		if self.dbl > 0 and r < self.dbl * 100 then --触发二连发
			result = true
			bulletNum = 2
		end
	end
	local totalTb = tankAdventureVoApi:getTotalTb()
	if totalTb and totalTb.nad then
		r = tankAdventureVoApi:rand(0, 99)
		if totalTb.nad > 0 and r < totalTb.nad * 100 then --触发二连发
			result = true
			bulletNum = bulletNum + 1
		end
	end

	
	return result,bulletNum
end

function MainPlayer:destroy()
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

--计算buff技能和暴击率 另外还要计算特性的平A伤害加成
function MainPlayer:getRealDmg()
	local result = self.atk
	if self.buffTime4 > 0 then
		result = result * self.buffDmgRate
	end
	local totalTb = tankAdventureVoApi:getTotalTb()
	if totalTb and totalTb.natk then
		result = result + result * totalTb.natk
	end
	local r = tankAdventureVoApi:rand(0, 99)
	if self.crt > 0 and r < (self.crt * 100) then --触发暴击
		result = result * self.cdmg
	end
	return result
end

--不计算buff，计算暴击率和特性词条的技能伤害增加属性
function MainPlayer:getSkillRealDmg()
	local result = self.atk
	local totalTb = tankAdventureVoApi:getTotalTb()
	if totalTb and totalTb.skad then
		result = result + result * totalTb.skad
	end
	local r = tankAdventureVoApi:rand(0, 99)
	if self.crt > 0 and r < (self.crt * 100) then --触发暴击
		result = result * self.cdmg
	end
	return result
end

return MainPlayer