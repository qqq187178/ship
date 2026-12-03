aiTank = {
	
}

function aiTank:new(aId,pos,area,isShow,parent,isBoss,aiSkillTb)
	local nc = {}
	setmetatable(nc,self)
	self.__index=self
	nc.aiVo   = aiVo:new(aId)
	nc.pos	  = pos
	nc.area   = area
	nc.aId       = aId
	nc.parent    = parent
	nc.isCanAtt  = aiSkillTb[2] == 2 and true or false--是否攻击或buf调用，AI部队无死亡状态
	nc.isShow    = isShow--初始化为false,标示不显示，什么时候对应坦克部队死亡，什么时候isShow状态为true
	nc.isBoss    = isBoss
	nc.aiSkillTb = aiSkillTb--1:技能id 2:技能type (1：buf 2：盾 3：ai部队攻击) 3:技能的范围 4:调用的特效id 5:特效使用图片的类型 （2种
	nc.attNum	 = 1 -- 开火次数
	nc.isNotShowDestroyAITank = true
	nc.warSpeed=parent.warSpeed
	nc.isAi=true --没用，用来走放技能判断的
	if isBoss then
		-- nc:initCurShells()
	else
		nc:init()
	end
	return nc
end

function aiTank:initAiTanksCfg( )
   if G_isIphone5()==true then
      self.rightTopPos={ccp(215, 722.5),ccp(374, 758.5),ccp(450, 600.5),ccp(303, 911.5),ccp(454, 956.5),ccp(526, 797.5)}
      self.leftDownPos={ccp(163, 456.5),ccp(255, 289.5),ccp(416, 323.5),ccp(124, 239.5),ccp(165, 98.5),ccp(355, 119.5)} 
   elseif G_isIphoneX()==true then
      self.rightTopPos={ccp(215, 722.5+100),ccp(374, 758.5+100),ccp(450, 600.5+100),ccp(303, 911.5+100),ccp(454, 956.5+100),ccp(526, 797.5+100)}
      self.leftDownPos={ccp(163, 456.5),ccp(255, 289.5),ccp(416, 323.5),ccp(124, 239.5),ccp(165, 98.5),ccp(355, 119.5)} 
   else
      self.rightTopPos={ccp(224, 593.5),ccp(385, 607.5),ccp(498, 459.5),ccp(284, 749.5),ccp(454, 759.5),ccp(526, 629.5)}
      self.leftDownPos={ccp(144, 392.5),ccp(251, 245.5),ccp(417, 258.5),ccp(116, 218.5),ccp(187, 89.5),ccp(352, 102.5)}
   end
end
function aiTank:init( )
	self:initAiTanksCfg()
	self.btPic = self.aiVo["tIcon"..self.area]
	self.container=CCNode:create()
	self.sprite=CCSprite:createWithSpriteFrameName(self.btPic)
	self.container:addChild(self.sprite,2) --ai坦克本身

	if self.area==1 then
        local stPos=self.rightTopPos[self.pos]
        self.container:setPosition(stPos)
    else
        local stPos=self.leftDownPos[self.pos]
        self.container:setPosition(stPos)
    end

    -- gm定位报错用
    if self.area==1 then
    	if self.btPic=="aitroops_t23_11.png" then
    		self.sprite:setOpacity(0)
    	elseif self.btPic=="aitroops_t43_11.png" then
    		self.sprite:setOpacity(0)
    	elseif self.btPic=="aitroops_t44_11.png" then
    		self.sprite:setOpacity(0)
    	elseif self.btPic=="aitroops_t60_11.png" then
    		self.sprite:setOpacity(0)
    	elseif self.btPic=="aitroops_t61_11.png" then
    		self.sprite:setOpacity(0)
    	elseif self.btPic=="aitroops_t62_11.png" then
    		self.sprite:setOpacity(0)
    	else
    		self.sprite:setOpacity(0)
    	end
    elseif self.area==2 then
    	if self.btPic=="aitroops_t23_22.png" then
    		self.sprite:setOpacity(0)
    	elseif self.btPic=="aitroops_t43_22.png" then
    		self.sprite:setOpacity(0)
    	elseif self.btPic=="aitroops_t44_22.png" then
    		self.sprite:setOpacity(0)
    	elseif self.btPic=="aitroops_t60_22.png" then
    		self.sprite:setOpacity(0)
    	elseif self.btPic=="aitroops_t61_22.png" then
    		self.sprite:setOpacity(0)
    	elseif self.btPic=="aitroops_t62_22.png" then
    		self.sprite:setOpacity(0)
    	else
    		self.sprite:setOpacity(0)
    	end
    else
   		self.sprite:setOpacity(0)
   	end

   	print("dslfjfldsjflsdf", self.area, self.btPic)

   if self.area==1 then
      if self.parent and self.parent.tankLayer then
         self.parent.tankLayer:addChild(self.container,2) --添加到战场
      else
     end
   else
      if self.parent and self.parent.tankLayer then
         self.parent.tankLayer:addChild(self.container,2) --添加到战场
     end
   end
end

function aiTank:showAiTankAnimation(willDetTime,allTankTb,callback)--,callBackFire)
	if self.isShow==false then
		self:upDownEff()
		self.isShow =true
	end

	local function callFun()
		if self.aiSkillTb and self.aiSkillTb[2]~=2 then--根据技能类型选择释放效果
			self:animationCtrlByType(allTankTb,0.05,callback)
		else
			if callback then
				callback()
			end
		end
	end

	local cw=G_getW(self.container)
	local ch=G_getH(self.container)
	G_addOneEff(self.container, ccp(cw*0.5, ch*0.5), 20, "ai_chuxian2_", {childNum=9, anchorCcp=ccp(0.5,0.5), delay=0.1, isblend=true, isOne=true, callBack=callFun})
	E_fadeIn(self.sprite, 0.4, nil, 0.9)
end

function aiTank:nextAtt(deT,nextFun)
   local function nowCall( )
   		if nextFun then
   			nextFun()
   		end
   end 
   local nextGo  = CCCallFunc:create(nowCall)
   local nextDet = CCDelayTime:create(deT * self.warSpeed)
   local nextArr = CCArray:create()
   nextArr:addObject(nextDet)
   nextArr:addObject(nextGo)
   local nextSeq = CCSequence:create(nextArr)
   self.container:runAction(nextSeq)
end


------ca:ai部队加命中,cb:ai部队加闪避,cc:ai部队加暴击,cd:ai部队加装甲
------ce:ai部队加护盾
function aiTank:animationCtrlByType()
	local curType = self.aiSkillTb[2]
	-- local DetT = CCDelayTime:create(curDelayT * self.warSpeed)
	-- local upPosy = 70

	-- G_log("播放技能, #allTankTb, curDelayT, curType", #allTankTb, curDelayT, curType)

	local function showFun(effType, tankTb)
		local curDet = 0.08
		local function bufAnimatCall()
			for k,v in pairs(tankTb) do
				G_log(k,v, v.willDie)
				if v.isAi and v.isAi==true then
					v:animationCtrlByType2(effType)
				elseif v.willDie == false then
					v:animationCtrlByType(effType,nil,true)
				end
			end
		end 
		local bufFun = CCCallFunc:create(bufAnimatCall)
		local bufArr = CCArray:create()
		-- bufArr:addObject(DetT)
		bufArr:addObject(bufFun)

		if callback then
			local detCall = CCDelayTime:create(1)
			local function hasCall()
				callback()
			end
			local parCall = CCCallFunc:create(hasCall)
			bufArr:addObject(detCall)
			bufArr:addObject(parCall)
		end
		local bufSeq = CCSequence:create(bufArr)
		self.container:runAction(bufSeq)
	end

	-- 1全体增加属性。2攻击技能 3随机一个单位获得护盾 4全体减伤 5如果该位置军舰是a同排加伤 6同5减伤
	local allTankTb=self.area ==1 and self.parent.allT1 or self.parent.allT2
	local tankTb=nil
	-- if curType==1 or curType==4 then
	-- 	tankTb=allTankTb
	-- elseif curType==5 or curType==6 and self:checkSkill() then
	-- 	if self.pos<=3 then
	-- 		tankTb={allTankTb[1], allTankTb[2], allTankTb[3]}
	-- 	else
	-- 		tankTb={allTankTb[4], allTankTb[5], allTankTb[6]}
	-- 	end
	-- elseif curType==3 then
	-- 	tankTb={allTankTb[self.aiSkillTb[3]]}
	-- end

	--G_log("skill......", curType)
	--G_dayin(self.aiSkillTb)

	if curType==3 then
		tankTb={}
		for k,v in pairs(self.aiSkillTb[3] or {}) do
			table.insert(tankTb, allTankTb[v])
		end
	else
		tankTb={self}
	end

	if curType==2 then
		print(a.b.c)
	end
	if tankTb then
		showFun("AI"..curType, tankTb)
	end
end

function aiTank:animationCtrlByType2(type)
	local cw=G_getW(self.container)
	local ch=G_getH(self.container)
	local aid=string.sub(type, -1)
	G_addSp(self.container, ccp(cw*0.5, ch*0.5+80), "ai_fs"..aid..".png" , {anchorCcp=ccp(0.5,0.5), childNum=12})
	G_addOneEff(self.container, ccp(cw*0.5, ch*0.5+80), 10, "ai_fsc"..aid.."_", {childNum=9, tag=122, anchorCcp=ccp(0.5,0.5), delay=0.1, isblend=true, isOne=true, childNum=11})
	G_addOneEff(self.container, ccp(cw*0.5, ch*0.5+80), 10, "ai_fsx"..aid.."_", {childNum=9, tag=123, anchorCcp=ccp(0.5,0.5), delay=0.1, isblend=true, childNum=13})
end

function aiTank:checkSkill()
	local curTank=self.area ==1 and self.parent.allT1[self.pos] or self.parent.allT2[self.pos]
	local curType=tankCfg[curTank.tankId].type
	local needType=self.aiVo.defSkillCfg.shipType[1]
	print(curType, needType, "..s..s.....")
	return tonumber(curType)==tonumber(needType)
end

function aiTank:showLaserFire(fightData)
	-- spriteController:addPlist("public/aiTroops/aiTroops_fightSkill2.plist")
 --    spriteController:addTexture("public/aiTroops/aiTroops_fightSkill2.png")
 	self.parent.waitForAiTime=self.parent.waitForAiTime+2

	local stPos=nil
	local endPos=nil
	local tankPosTb_all={}
	local shellLayer=self.parent.shellLayer

	if self.area==1 then
        stPos=self.rightTopPos[self.pos]
        tankPosTb_all=self.leftDownPos
    else
        stPos=self.leftDownPos[self.pos]
        tankPosTb_all=self.rightTopPos
    end
    endPos=tankPosTb_all[2]

    -- 找出技能生效的类型
    local tankPosTb1={}
    local beAttTank1={}
    local needType=self.aiVo.defSkillCfg.shipType
	local allTankTb=self.area ==1 and self.parent.allT2 or self.parent.allT1
	-- 找不到shipType就是全体部队
	if needType then
	    for k,v in pairs(allTankTb) do
	    	for k2,v2 in pairs(needType) do
	    		if tonumber(tankCfg[v.tankId].type)==tonumber(v2) then
	    			table.insert(tankPosTb1, tankPosTb_all[k])
	    			table.insert(beAttTank1, v)
	    		end
	    	end
	    end
	else
		tankPosTb1=tankPosTb_all
		beAttTank1=allTankTb
	end
    print("beAttTank1....", #beAttTank1)

    -- 只打活着的
    local tankPosTb={}
    local beAttTank={}
    for k,v in pairs(beAttTank1) do
    	if v.willDie==false and v.isSpace==false then
    		table.insert(tankPosTb, tankPosTb1[k])
	    	table.insert(beAttTank, v)
	    end
    end
    print("beAttTank....", #beAttTank)
    print("tankPosTb....", #tankPosTb)

    if #beAttTank==0 then
    	do return end
    end

    local lineSp=nil
    local function callFun2()
		lineSp:removeFromParentAndCleanup(true)
		lineSp=nil
	end
	G_addOneEff(shellLayer, stPos, 10, "ai_fsb2_", {childNum=9, anchorCcp=ccp(0.5,0.5), delay=0.1, isblend=true, isOne=true, childNum=11, callBack=callFun2})

	local function callFun( ... )
		local rotation,disNum=getR(stPos, endPos)
        lineSp=G_addSp(shellLayer, stPos, "ai_fs_line.png" , {anchorCcp=ccp(0.5,0), childNum=10})
	    lineSp:setRotation(rotation)
	    lineSp:setScaleY(disNum/G_getH(lineSp))

	    local lineTb={}
		for k,v in pairs(tankPosTb) do
			for k2,v2 in pairs(fightData) do
				local dataTb=Split(v2,"-")
				if tonumber(beAttTank[k].pos)==tonumber(dataTb[3]) then
					beAttTank[k]:attackedSelf(v2, {isAI=true})
					if dataTb[4] and dataTb[4]=="EW" then
						beAttTank[k]:animationCtrlByType("EW")
					end
				end
			end

			if v.x==endPos.x and v.y==endPos.y then
			else
				local rotation,disNum=getR(endPos,v)
		        local lineSp2=G_addSp(shellLayer, endPos, "ai_fs_line.png" , {scale=0.5, anchorCcp=ccp(0.5,0), childNum=10})
			    lineSp2:setRotation(rotation)
			    lineSp2:setScaleY(disNum/G_getH(lineSp2))
			    table.insert(lineTb, lineSp2)
			end
			local function callFun2()
				if lineTb then
					for k,v in pairs(lineTb) do
						v:removeFromParentAndCleanup(true)
						v=nil
					end
					lineTb=nil
				end
			end
			G_addOneEff(shellLayer, v, 10, "ai_fsa2_", {childNum=9, anchorCcp=ccp(0.5,0.5), delay=0.1, isblend=true, isOne=true, childNum=11, callBack=callFun2})
		end
	end
	E_dealyFun(shellLayer, 0.3, callFun)
end

function aiTank:upDownEff()
	local posX,posY = self.container:getPosition()
	local moveTo1 = CCMoveTo:create(1,ccp(posX,posY+5))
	local moveTo2 = CCMoveTo:create(1,ccp(posX,posY))
	local seq = CCSequence:createWithTwoActions(moveTo1,moveTo2)
	self.container:runAction(CCRepeatForever:create(seq))
end

