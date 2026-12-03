--使用技能时创建的飞行物对象
local bullet = G_requireLua("game/tankAdventure/bullets/bullet")
local config = G_requireLua("game/tankAdventure/config")
local state = config.state

local SkillBullet = class("SkillBullet", bullet)

function SkillBullet:ctor(parent, pos, dmg, id, target,skillId)
	self.super.ctor(self, parent, pos, dmg, id, target)

	self.skillId = skillId

	self:start(parent, pos, dmg, id, target,skillId)
end

----------------测试内容----------------
-- 2发射曲线追踪飞行物 4攻击力buff 6发射曲线追踪飞行物(冰冻) 11发射直线飞行物 12动画效果(头顶飞过导弹) 13抛射飞行物 
-- 14动画效果(火焰贴图) 17动画效果(左上方飞入导弹) 21动画效果(上方直线落下导弹) 群攻技能另外处理 
---------------------------------------

function SkillBullet:start(parent, pos, dmg, id, target,skillId)
	for k, v in pairs(tankAdventureVoApi:getCfg().skillslist) do
		if v.id and v.id == skillId then
			self.skillCfg = v
		end
	end
	if self.skillCfg and self.skillCfg.rangetype == 2 then
		local enemies = tankAdventureVoApi:getEnemies()
		if enemies and next(enemies) then
			for ek, eobj in pairs(enemies) do
				eobj:setDirtyHp(dmg)
			end
		end
	elseif self.skillCfg and self.skillCfg.rangetype == 1 then
		-- target:setDirtyHp(dmg)
	end
	local function ccfun1()
		if skillId == 1 then
			self:createAni2(parent, pos, dmg, id, target,skillId)
		elseif skillId == 2 then
			self:createAni3(parent, pos, dmg, id, target,skillId)
		elseif skillId == 5 then
			self:createAni6(parent, pos, dmg, id, target,skillId)
		elseif skillId == 6 then
			self:createAni7(parent, pos, dmg, id, target,skillId)
		elseif skillId == 9 then
			self:createAni10(parent, pos, dmg, id, target,skillId)
		elseif skillId == 10 then
			self:createAni11(parent, pos, dmg, id, target,skillId)
		elseif skillId == 11 then
			self:createAni12(parent, pos, dmg, id, target,skillId)
		elseif skillId == 12 then
			self:createAni13(parent, pos, dmg, id, target,skillId)
		elseif skillId == 13 then
			self:createAni14(parent, pos, dmg, id, target,skillId)
		elseif skillId == 14 then
			self:createAni15(parent, pos, dmg, id, target,skillId)
		elseif skillId == 16 then
			self:createAni17(parent, pos, dmg, id, target,skillId)
		elseif skillId == 18 then
			self:createAni19(parent, pos, dmg, id, target,skillId)
		elseif skillId == 20 then
			self:createAni21(parent, pos, dmg, id, target,skillId)
		end
	end
	local function ccfun2()
		if self.skillCfg and self.skillCfg.rangetype == 2 then
			local enemies = tankAdventureVoApi:getEnemies()
			local targetIDTb = {}
			for k, v in pairs(enemies) do
				table.insert(targetIDTb,v.id)
			end
			if targetIDTb and next(targetIDTb) then
				for k, eId in pairs(targetIDTb) do
					for kk, v in pairs(enemies) do
						if v.id == eId then
							v:beAttacked(dmg)
						end
					end
				end
			end
		elseif self.skillCfg and self.skillCfg.rangetype == 1 then
			target:beAttacked(dmg)
		end
	end
	local function ccfun3()
		self:destroy()
	end
	local delayTime = self:getDelayTime(skillId)
	local delayT = CCDelayTime:create(delayTime)
	local delayT1 = CCDelayTime:create(1)
	local callback1 = CCCallFunc:create(ccfun1)
	local callback2 = CCCallFunc:create(ccfun2)
	local callback3 = CCCallFunc:create(ccfun3)

	local arr = CCArray:create()
	arr:addObject(callback1)
	arr:addObject(delayT)
	arr:addObject(callback2)
	arr:addObject(delayT1)
	arr:addObject(callback3)
	local seq = CCSequence:create(arr)
	parent:runAction(seq)
end

function SkillBullet:createAni21(parent, pos, dmg, id, target,skillId)
	self.sprite = G_addSp(parent, ccp(0,0), "taTestPoint1.png", {childNum = 99,anchorCcp = Anchor.MiddleCenter, scale = 1, opacity = 0})

	local nBombPic = G_addSp(self.sprite, ccp(480,G_SH-200), "tankAdventure_skill21.png", {anchorCcp = Anchor.MiddleCenter, scale = 1, opacity = 255})
	local ccMoveToA0 = CCMoveTo:create(0.3,ccp(480,G_SH-460))
	local ccMoveByA0 = CCMoveBy:create(0,ccp(-9999,9999))

	local ccArrayA1=CCArray:create()
	ccArrayA1:addObject(ccMoveToA0)
	ccArrayA1:addObject(ccMoveByA0)
	nBombPic:runAction(CCSequence:create(ccArrayA1))

	local playTb = {12,12,12,0,1,2,3,4,5,6,7,8,9,10,11}
	G_addOneEff(self.sprite, ccp(480,G_SH-600), 15, "tankAdventure_skill21H_", {playTb=playTb,startIdx=1,isblend=false,scale=2,anchorCcp=ccp(0.5,0),delay=0.1,isOne=true})
end

function SkillBullet:createAni19(parent, pos, dmg, id, target,skillId)
	self.sprite = G_addSp(parent, ccp(0,0), "taTestPoint1.png", {childNum = 99,anchorCcp = Anchor.MiddleCenter, scale = 1, opacity = 0})

	local endPosTb = {ccp(570,305),ccp(445,235),ccp(590,225),ccp(510,215),ccp(485,295),ccp(550,195),ccp(400,250),ccp(590,270),ccp(420,310),ccp(455,170)}
	local scaleTb = {1,0.7,0.8,0.85,0.9,0.65,0.8,0.85,1,0.7}
	local flipXTb = {false,true,false,true,true,false,true,false,false,false}
	local function showDD(i)
		local endPos = ccp(endPosTb[i].x - 10,G_SH - endPosTb[i].y - 180)

		local effPic = "tankAdventure_skill19_"
		local temp1 = G_addOneEff(self.sprite, endPos, 4, effPic, {startIdx = 0, delay = 0.1, isOne = true, isblend = true, blendInfo = {GL_SRC_ALPHA, GL_ONE}, childNum = 15,anchorCcp = ccp(0.5,0)})
		temp1:setScale(scaleTb[i])
		temp1:setFlipX(flipXTb[i])

		local playTb = {10,10,10,0,1,2,3,4,5,6,7,8,9}
		G_addOneEff(self.sprite, endPos, 13, "tankAdventure_skill19H_", {playTb=playTb,startIdx=1,isblend=false,scale=1,anchorCcp=ccp(0.5,0.5),delay=0.1,isOne=true})
	end

	local fireArr = CCArray:create()

	local enemies = tankAdventureVoApi:getEnemies()
	local totalNum = 0
	if enemies and next(enemies) then
		for i = 1, 10, 1 do
			local launchDelay = 0.07
			fireArr:addObject(CCCallFunc:create(function (...)
					local ddIdx = i
					showDD(ddIdx)
			end))
			fireArr:addObject(CCDelayTime:create(launchDelay))
		end
	end
	self.sprite:runAction(CCSequence:create(fireArr))
end

function SkillBullet:createAni17(parent, pos, dmg, id, target,skillId)
	self.sprite = G_addSp(parent, ccp(0,0), "taTestPoint1.png", {childNum = 99,anchorCcp = Anchor.MiddleCenter, scale = 1, opacity = 0})

	local startPos = ccp(0,G_SH-180)

	local function showDD(i,eobj)
		math.randomseed(base.serverTime / i)
		local endPos = ccpAdd(eobj:getPosition(),ccp(30,0))

		local ddSPos = ccpAdd(startPos,ccp(0,-20*i))
		local useTx,useTy = endPos.x,endPos.y
		local ddscalex = ccpDistance(ddSPos, ccp(useTx, useTy)) / 520
		local ddrotate = math.deg(math.asin((ddSPos.y - useTy) / (math.sqrt((useTx - ddSPos.x) * (useTx - ddSPos.x) + (useTy - ddSPos.y) * (useTy - ddSPos.y)))))

		local effPic = "tankAdventure_skill17_"
		local temp1 = G_addOneEff(self.sprite, ddSPos, 6, effPic, {startIdx = 0, delay = 0.1, isOne = true, isblend = false, blendInfo = {GL_SRC_ALPHA, GL_ONE}, childNum = 15,anchorCcp = ccp(0,0.5)})
		temp1:setScaleX(ddscalex)
		temp1:setRotation(ddrotate)
		local playTb = {10,10,10,0,1,2,3,4,5,6,7,8,9}
		G_addOneEff(self.sprite, endPos, 13, "tankAdventure_skill17H_", {playTb=playTb,startIdx=1,isblend=false,scale=1,anchorCcp=ccp(0.5,0.5),delay=0.1,isOne=true})
	end

	local fireArr = CCArray:create()

	local enemies = tankAdventureVoApi:getEnemies()
	local totalNum = 0
	if enemies and next(enemies) then
		for ek, eobj in pairs(enemies) do
			local launchDelay = 0
			fireArr:addObject(CCCallFunc:create(function (...)
					local ddIdx = totalNum
					showDD(ddIdx,eobj)
			end))
			fireArr:addObject(CCDelayTime:create(launchDelay))
			totalNum = totalNum + 1
		end
	end
	self.sprite:runAction(CCSequence:create(fireArr))
end

function SkillBullet:createAni15(parent, pos, dmg, id, target,skillId)
	self.sprite = G_addSp(parent, ccp(0,0), "taTestPoint1.png", {childNum = 99,anchorCcp = Anchor.MiddleCenter, scale = 1, opacity = 0})

	local function showDD(i,eobj)
		local endPos = eobj:getPosition()

		local effPic = "tankAdventure_skill15_"
		local temp1 = G_addOneEff(self.sprite, endPos, 9, effPic, {startIdx = 0, delay = 0.1, isOne = true, isblend = true, blendInfo = {GL_SRC_ALPHA, GL_ONE}, childNum = 15,anchorCcp = ccp(0.5,0)})
		local playTb = {10,10,0,1,2,3,4,5,6,7,8,9}
		G_addOneEff(self.sprite, endPos, 12, "tankAdventure_skill15H_", {playTb=playTb,startIdx=1,isblend=false,scale=1,anchorCcp=ccp(0.5,0.5),delay=0.1,isOne=true})
	end

	local fireArr = CCArray:create()

	local enemies = tankAdventureVoApi:getEnemies()
	local totalNum = 0
	if enemies and next(enemies) then
		for ek, eobj in pairs(enemies) do
			local launchDelay = 0.07
			fireArr:addObject(CCCallFunc:create(function (...)
					showDD(id,eobj)
			end))
			fireArr:addObject(CCDelayTime:create(launchDelay))
		end
	end
	self.sprite:runAction(CCSequence:create(fireArr))
end

function SkillBullet:createAni14(parent, pos, dmg, id, target,skillId)
	self.sprite = G_addSp(parent, ccp(0,0), "taTestPoint1.png", {childNum = 99,anchorCcp = Anchor.MiddleCenter, scale = 1, opacity = 0})

	local playTb = {1,2,3,4,20,21,22,23,24,25,26,27,28,29,5,6,7,8,9}
	G_addOneEff(self.sprite, ccp(pos.x+38,pos.y+28), 19, "tankAdventure_skill14H_", {playTb=playTb,startIdx=1,isblend=false,scale=1,anchorCcp=ccp(0,0.5),delay=0.1,isOne=true})
end

function SkillBullet:createAni13(parent, pos, dmg, id, target,skillId)
	self.sprite = G_addSp(parent, ccp(0,0), "taTestPoint1.png", {childNum = 99,anchorCcp = Anchor.MiddleCenter, scale = 1, opacity = 0})

	local function showDD(i,eobj)
		local startPos = ccp(pos.x+50,pos.y+25)
		local endPos = eobj:getPosition()

		local useTx,useTy = endPos.x,endPos.y
		local ddscalex = ccpDistance(startPos, ccp(useTx, useTy)) / 277
		local ddrotate = math.deg(math.asin((startPos.y - useTy) / (math.sqrt((useTx - startPos.x) * (useTx - startPos.x) + (useTy - startPos.y) * (useTy - startPos.y)))))

		local effPic = "tankAdventure_skill13_"
		local temp1 = G_addOneEff(self.sprite, startPos, 6, effPic, {startIdx = 0, delay = 0.1, isOne = true, isblend = true, blendInfo = {GL_SRC_ALPHA, GL_ONE}, childNum = 15,anchorCcp = ccp(0,0.5)})
		temp1:setScaleX(ddscalex)
		temp1:setScaleY(1)
		temp1:setRotation(ddrotate)
		local playTb = {10,10,10,10,10,10,0,1,2,3,4,5,6,7,8,9}
		G_addOneEff(self.sprite, endPos, 16, "tankAdventure_skill13H_", {playTb=playTb,startIdx=1,isblend=false,scale=1,anchorCcp=ccp(0.5,0.5),delay=0.1,isOne=true})
	end

	local fireArr = CCArray:create()

	local enemies = tankAdventureVoApi:getEnemies()
	local totalNum = 0
	if enemies and next(enemies) then
		local fireNum = 1
		local tb = {}
		for i = 1, fireNum, 1 do
			tb[i] = i
		end
		for i = 1, fireNum, 1 do
			local rn = math.random(1, #tb)
			local id = tb[rn]
			table.remove(tb, rn)
			local launchDelay = 0.1
			fireArr:addObject(CCCallFunc:create(function (...)
				for ek, eobj in pairs(enemies) do
					showDD(id,eobj)
				end
			end))
			fireArr:addObject(CCDelayTime:create(launchDelay))
		end
	end
	self.sprite:runAction(CCSequence:create(fireArr))
end

function SkillBullet:createAni12(parent, pos, dmg, id, target,skillId)
	self.sprite = G_addSp(parent, ccp(0,0), "taTestPoint1.png", {childNum = 99,anchorCcp = Anchor.MiddleCenter, scale = 1, opacity = 0})

	local fixCcpTb = {ccp(0,12),ccp(1,8),ccp(2,4),ccp(3,0),ccp(2,-4),ccp(1,-8),ccp(0,-12)}

	local function showDD(i,eobj,totalNum)
		local startPos = ccp(0,G_SH-180-totalNum*20)
		local endPos = ccpAdd(eobj:getPosition(),fixCcpTb[i])

		local useTx,useTy = endPos.x,endPos.y
		local ddscalex = ccpDistance(startPos, ccp(useTx, useTy)) / 405
		local ddrotate = math.deg(math.asin((startPos.y - useTy) / (math.sqrt((useTx - startPos.x) * (useTx - startPos.x) + (useTy - startPos.y) * (useTy - startPos.y)))))

		local effPic = "tankAdventure_skill2B_"
		local playTb1 = {0,1,2,3,4,5,6,7}
		local temp1 = G_addOneEff(self.sprite, startPos, 8, effPic, {playTb=playTb1,startIdx = 1, delay = 0.1, isOne = true, isblend = false, blendInfo = {GL_SRC_ALPHA, GL_ONE}, childNum = 15,anchorCcp = ccp(0,0.5)})
		temp1:setScaleX(ddscalex)
		temp1:setScaleY(1)
		temp1:setRotation(ddrotate)
		local playTb = {10,10,10,10,10,10,10,10,0,1,2,3,4,5,6,7,8,9}
		G_addOneEff(self.sprite, ccpAdd(endPos,ccp(math.random(-20,20),math.random(-10,10))), 18, "tankAdventure_nHitAni_", {playTb=playTb,startIdx=1,isblend=false,scale=1,anchorCcp=ccp(0.5,0.5),delay=0.1,isOne=true})
	end

	local fireArr = CCArray:create()

	local enemies = tankAdventureVoApi:getEnemies()
	local totalNum = 0
	if enemies and next(enemies) then
		local fireNum = 3
		local tb = {}
		for i = 1, fireNum, 1 do
			tb[i] = i
		end
		for i = 1, fireNum, 1 do
			local rn = math.random(1, #tb)
			local id = tb[rn]
			table.remove(tb, rn)
			local launchDelay = 0.1
			fireArr:addObject(CCCallFunc:create(function (...)
				for ek, eobj in pairs(enemies) do
					showDD(id,eobj,ek)
				end
			end))
			fireArr:addObject(CCDelayTime:create(launchDelay))
		end
	end
	self.sprite:runAction(CCSequence:create(fireArr))
end

function SkillBullet:createAni11(parent, pos, dmg, id, target,skillId)
	self.sprite = G_addSp(parent, ccp(0,0), "taTestPoint1.png", {childNum = 99,anchorCcp = Anchor.MiddleCenter, scale = 1, opacity = 0})

	local startPos = ccp(pos.x+50,pos.y+25)
	local endPos = self.target:getPosition()

	local useTx,useTy = endPos.x,endPos.y
	local ddscalex = ccpDistance(startPos, ccp(useTx, useTy)) / 356
	local ddrotate = math.deg(math.asin((startPos.y - useTy) / (math.sqrt((useTx - startPos.x) * (useTx - startPos.x) + (useTy - startPos.y) * (useTy - startPos.y)))))

	local effPic = "tankAdventure_skill11_"
	local temp1 = G_addOneEff(self.sprite, startPos, 9, effPic, {startIdx = 0, delay = 0.1, isOne = false, isblend = true, blendInfo = {GL_SRC_ALPHA, GL_ONE}, childNum = 15,anchorCcp = ccp(75/450,0.5)})
	temp1:setRotation(ddrotate)
	temp1:setScaleX(ddscalex)
end

function SkillBullet:createAni10(parent, pos, dmg, id, target,skillId)
	self.sprite = G_addSp(parent, ccp(0,0), "taTestPoint1.png", {childNum = 99,anchorCcp = Anchor.MiddleCenter, scale = 1, opacity = 0})

	local airShipPos = ccp(G_SW/2-100,G_SH+120)
	local airShipSp = G_addSp(self.sprite, airShipPos, "tankAdventure_skill10A.png", {anchorCcp = Anchor.MiddleCenter, scale = 1, opacity = 255})

	local ccMoveByA0 = CCMoveBy:create(20/30,ccp(250,-300))
	local ccMoveByA1 = CCMoveBy:create(20/30,ccp(400,0))

	local ccArrayA1=CCArray:create()
	ccArrayA1:addObject(ccMoveByA0)
	ccArrayA1:addObject(ccMoveByA1)
	airShipSp:runAction(CCSequence:create(ccArrayA1))

	local function ccfun1()
		local function showDD(eobj)
			local startPos = ccp(airShipSp:getPositionX(),airShipSp:getPositionY())
			local endPos = eobj:getPosition()
	
			local missile = G_addSp(self.sprite, startPos, "tankAdventure_skill10B.png", {anchorCcp = Anchor.MiddleCenter, scale = 1, opacity = 255})
			local function showHit()
				G_addOneEff(self.sprite, endPos, 8, "tankAdventure_skill10H_", {startIdx=0,isblend=false,scale=1,anchorCcp=ccp(0.5,0.5),delay=0.1,isOne=true})
			end

			local ccMoveToM0 = CCMoveTo:create(15/30,endPos)
			local ccCallFuncM0 = CCCallFunc:create(showHit)
			local ccFadeToM0 = CCFadeTo:create(0, 0)

			local ccArrayM1=CCArray:create()
			ccArrayM1:addObject(ccMoveToM0)
			ccArrayM1:addObject(ccCallFuncM0)
			ccArrayM1:addObject(ccFadeToM0)
			missile:runAction(CCSequence:create(ccArrayM1))
		end
		local enemies = tankAdventureVoApi:getEnemies()
		if enemies and next(enemies) then
			for ek, eobj in pairs(enemies) do
				showDD(eobj)
			end
		end
	end
	local delayTime = 0.5
	local delayT = CCDelayTime:create(delayTime)
	local callback1 = CCCallFunc:create(ccfun1)

	local arr = CCArray:create()
	arr:addObject(delayT)
	arr:addObject(callback1)
	local seq = CCSequence:create(arr)
	self.sprite:runAction(seq)
end

function SkillBullet:createAni7(parent, pos, dmg, id, target,skillId)
	self.sprite = G_addSp(parent, ccp(0,0), "taTestPoint1.png", {childNum = 99,anchorCcp = Anchor.MiddleCenter, scale = 1, opacity = 0})

	local endPos = self.target:getPosition()
	local targetMark = G_addSp(self.sprite, endPos, "tankAdventure_skill7A.png", {anchorCcp = Anchor.MiddleCenter, scale = 0, opacity = 255})
	local targetLine = G_addSp(self.sprite, endPos, "tankAdventure_skill7B.png", {anchorCcp = ccp(1,0.5), scale = 1, opacity = 0})
	G_setBlendFunc(targetLine, GL_SRC_ALPHA, GL_ONE)

	local ccFadeToA0 = CCFadeTo:create(0, 0)
	local ccFadeToA1 = CCFadeTo:create(10/30, 255)
	local ccDelayA1 = CCDelayTime:create(5/30)
	local ccFadeToA2 = CCFadeTo:create(10/30, 0)
	local ccArrayA1=CCArray:create()
	ccArrayA1:addObject(ccFadeToA0)
	ccArrayA1:addObject(ccFadeToA1)
	ccArrayA1:addObject(ccDelayA1)
	ccArrayA1:addObject(ccFadeToA2)
	local ccSpwanA1=CCSpawn:create(ccArrayA1)

	local ccScaleToA0 = CCScaleTo:create(0, 0)
	local ccScaleToA1 = CCScaleTo:create(10/30, 1)
	local ccScaleToA2 = CCScaleTo:create(10/30, 0.8)
	local ccScaleToA3 = CCScaleTo:create(0, 0)
	local ccArrayA2=CCArray:create()
	ccArrayA2:addObject(ccScaleToA0)
	ccArrayA2:addObject(ccScaleToA1)
	ccArrayA2:addObject(ccScaleToA2)
	ccArrayA2:addObject(ccScaleToA3)
	local ccSpwanA2=CCSpawn:create(ccArrayA2)

	local ccSeqA1=CCSequence:createWithTwoActions(ccSpwanA1,ccSpwanA2)
	-- local ccSeqA1=CCSequence:createWithTwoActions(CCSequence:create(ccArrayA1),CCSequence:create(ccArrayA2))
    targetMark:runAction(CCSequence:create(ccArrayA2))

	local ccFadeToB1 = CCFadeTo:create(5/30, 255)
	local ccDelayB1 = CCDelayTime:create(10/30)
	local ccFadeToB2 = CCFadeTo:create(5/30, 0)
	local ccArrayB1=CCArray:create()
	ccArrayB1:addObject(ccFadeToB1)
	ccArrayB1:addObject(ccDelayB1)
	ccArrayB1:addObject(ccFadeToB2)
	targetLine:runAction(CCSequence:create(ccArrayB1))

	local function ccfun1()
		local temp1 = G_addOneEff(self.sprite, endPos, 9, "tankAdventure_skill7_", {startIdx = 0, delay = 0.1, isOne = true, isblend = false, blendInfo = {GL_SRC_ALPHA, GL_ONE}, childNum = 15,anchorCcp = ccp(1,0.5)})
		
		local playTb = {10,10,10,10,0,1,2,3,4,5,6,7,8,9}
		G_addOneEff(self.sprite, endPos, 14, "tankAdventure_skill7H_", {playTb=playTb,startIdx=1,isblend=false,scale=1,anchorCcp=ccp(0.5,0.5),delay=0.1,isOne=true})
	end
	local delayT1 = CCDelayTime:create(15/30)
	local callback1 = CCCallFunc:create(ccfun1)

	local arr = CCArray:create()
	arr:addObject(delayT1)
	arr:addObject(callback1)
	local seq = CCSequence:create(arr)
	self.sprite:runAction(seq)
end

function SkillBullet:createAni6(parent, pos, dmg, id, target,skillId)
	self.sprite = G_addSp(parent, ccp(0,0), "taTestPoint1.png", {childNum = 99,anchorCcp = Anchor.MiddleCenter, scale = 1, opacity = 0})

	local fixCcpTb = {ccp(0,12),ccp(1,8),ccp(2,4),ccp(3,0),ccp(3,0),ccp(2,-4),ccp(1,-8),ccp(0,-12)}
	local scaleYTb = {1,0.6,0.6,0.3,0.3,0.6,0.6,1}

	local function showDD(i)
		local startPos = ccpAdd(ccp(pos.x-90,pos.y+5),fixCcpTb[i])
		local endPos = ccpAdd(self.target:getPosition(),fixCcpTb[i])

		local useTx,useTy = endPos.x,endPos.y
		local ddscalex = ccpDistance(startPos, ccp(useTx, useTy)) / 600
		local ddrotate = math.deg(math.asin((startPos.y - useTy) / (math.sqrt((useTx - startPos.x) * (useTx - startPos.x) + (useTy - startPos.y) * (useTy - startPos.y)))))

		local effPic = "tankAdventure_skill6_"
		local temp1 = G_addOneEff(self.sprite, startPos, 9, effPic, {startIdx = 0, delay = 0.1, isOne = true, isblend = false, blendInfo = {GL_SRC_ALPHA, GL_ONE}, childNum = 15,anchorCcp = ccp(0,0.5)})
		temp1:setScaleX(ddscalex)
		temp1:setScaleY(scaleYTb[i])
		temp1:setRotation(ddrotate)
		if i > 4 then
			temp1:setFlipY(true)
		end
		local playTb = {9,9,9,9,9,9,9,9,9,9,0,1,2,3,4,5,6,7,8}
		G_addOneEff(self.sprite, endPos, 19, "tankAdventure_skill6H_", {playTb=playTb,startIdx=1,isblend=false,scale=1,anchorCcp=ccp(0.5,0.5),delay=0.1,isOne=true})
	end

	local fireNum = 8
	local tb = {}
	for i = 1, fireNum, 1 do
		tb[i] = i
	end
	local fireArr = CCArray:create()
	for i = 1, fireNum, 1 do
		local rn = math.random(1, #tb)
		local id = tb[rn]
		table.remove(tb, rn)
		local launchDelay = 0.1
		fireArr:addObject(CCCallFunc:create(function (...)
			showDD(id)
		end))
		fireArr:addObject(CCDelayTime:create(launchDelay))
	end
	self.sprite:runAction(CCSequence:create(fireArr))
end

function SkillBullet:createAni3(parent, pos, dmg, id, target,skillId)
	self.sprite = G_addSp(parent, ccp(0,0), "taTestPoint1.png", {childNum = 99,anchorCcp = Anchor.MiddleCenter, scale = 1, opacity = 0})

	local startPos = ccp(0,G_SH-180)

	local function showDD(i)
		math.randomseed(base.serverTime / i)
		local endPos = ccpAdd(self.target:getPosition(),ccp(math.random(-50, 90),math.random(-25, 25)))

		local useTx,useTy = endPos.x,endPos.y
		local ddscalex = ccpDistance(startPos, ccp(useTx, useTy)) / 520
		local ddrotate = math.deg(math.asin((startPos.y - useTy) / (math.sqrt((useTx - startPos.x) * (useTx - startPos.x) + (useTy - startPos.y) * (useTy - startPos.y)))))

		local effPic = "tankAdventure_skill3_"
		local temp1 = G_addOneEff(self.sprite, startPos, 3, effPic, {startIdx = 0, delay = 0.1, isOne = true, isblend = true, blendInfo = {GL_SRC_ALPHA, GL_ONE}, childNum = 15,anchorCcp = ccp(0,0.5)})
		temp1:setScaleX(ddscalex)
		temp1:setRotation(ddrotate)
		local playTb = {10,10,10,10,0,1,2,3,4,5,6,7,8,9}
		G_addOneEff(self.sprite, ccpAdd(endPos,ccp(math.random(-20,20),math.random(-10,10))), 14, "tankAdventure_nHitAni_", {playTb=playTb,startIdx=1,isblend=false,scale=0.3,anchorCcp=ccp(0.5,0.5),delay=0.06,isOne=true})
	end

	local fireNum = 15
	local tb = {}
	for i = 1, fireNum, 1 do
		tb[i] = i
	end
	local fireArr = CCArray:create()
	for i = 1, fireNum, 1 do
		local rn = math.random(1, #tb)
		local id = tb[rn]
		table.remove(tb, rn)
		local launchDelay = 0.05
		fireArr:addObject(CCCallFunc:create(function (...)
			showDD(id)
		end))
		fireArr:addObject(CCDelayTime:create(launchDelay))
	end
	self.sprite:runAction(CCSequence:create(fireArr))
end

function SkillBullet:createAni2(parent, pos, dmg, id, target,skillId)
	self.sprite = G_addSp(parent, ccp(0,0), "taTestPoint1.png", {childNum = 99,anchorCcp = Anchor.MiddleCenter, scale = 1, opacity = 0})

	local fixCcpTb = {ccp(0,12),ccp(1,8),ccp(2,4),ccp(3,0),ccp(2,-4),ccp(1,-8),ccp(0,-12)}
	local scaleYTb = {1,0.5,0.5,0.7,0.5,0.5,1}

	local function showDD(i)
		local startPos = ccpAdd(ccp(pos.x-90,pos.y+5),fixCcpTb[i])
		local endPos = ccpAdd(self.target:getPosition(),fixCcpTb[i])

		local useTx,useTy = endPos.x,endPos.y
		local ddscalex = ccpDistance(startPos, ccp(useTx, useTy)) / 405
		local ddrotate = math.deg(math.asin((startPos.y - useTy) / (math.sqrt((useTx - startPos.x) * (useTx - startPos.x) + (useTy - startPos.y) * (useTy - startPos.y)))))

		local effPic = (i == 3) and "tankAdventure_skill2A_" or "tankAdventure_skill2B_"
		local temp1 = G_addOneEff(self.sprite, startPos, 7, effPic, {startIdx = 0, delay = 0.1, isOne = true, isblend = false, blendInfo = {GL_SRC_ALPHA, GL_ONE}, childNum = 15,anchorCcp = ccp(0,0.5)})
		temp1:setScaleX(ddscalex)
		temp1:setScaleY(scaleYTb[i])
		temp1:setRotation(ddrotate)
		if i > 4 then
			temp1:setFlipY(true)
		end
		local playTb = {10,10,10,10,10,10,10,10,0,1,2,3,4,5,6,7,8,9}
		G_addOneEff(self.sprite, ccpAdd(endPos,ccp(math.random(-20,20),math.random(-10,10))), 18, "tankAdventure_nHitAni_", {playTb=playTb,startIdx=1,isblend=false,scale=1,anchorCcp=ccp(0.5,0.5),delay=0.1,isOne=true})
	end

	local fireNum = 7
	local tb = {}
	for i = 1, fireNum, 1 do
		tb[i] = i
	end
	local fireArr = CCArray:create()
	for i = 1, fireNum, 1 do
		local rn = math.random(1, #tb)
		local id = tb[rn]
		table.remove(tb, rn)
		local launchDelay = 0.1
		fireArr:addObject(CCCallFunc:create(function (...)
			showDD(id)
		end))
		fireArr:addObject(CCDelayTime:create(launchDelay))
	end
	self.sprite:runAction(CCSequence:create(fireArr))
end

function SkillBullet:getDelayTime(skillId)
	return config.skillAniTime[skillId]
end

function SkillBullet:update(dt)
	
end

return SkillBullet