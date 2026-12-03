
-- 战斗机甲类 用于战斗中控制机甲的行为
battleMecha = {
   	container = nil, -- 节点
   	mechaId = nil, -- 机甲id
   	area = nil, -- 1=进攻方（左侧） 2=防守方（右侧）
   	hp = 0, -- 当前血量
   	hpMax = 0, -- 最大血量
   	status = 0, -- 状态 0=未初始化 1=可战斗 10=已死亡
   	fireNum = 0, -- 开火次数
   	mechaPosCfg = {ccp(555,G_SH/2-5), ccp(70,G_SH/2+40)}, -- 节点坐标，通过area取值 1=防守方 右侧   2=进攻方 左侧
	mechaEffectTag = {
		EFFECT_PALSY = 7111, -- 麻痹
		EFFECT_VOID = 7112, -- 虚空
		EFFECT_BUFF_M5 = 7113, -- buff
		EFFECT_ML = 7114, --放逐
		EFFECT_BUFF_M6 = 7115, -- buff
		EFFECT_BUFF_M6b = 7116, -- buff
		EFFECT_BUFF_M6_mb = 7117, -- 麻痹
		EFFECT_BUFF_M6_ss = 7118, -- 受损
		EFFECT_BUFF_M6_hd = 7119, -- 护盾
		EFFECT_BUFF_M6_hdsl = 7120, -- 护盾碎裂
	},
	MLHHNum=0,
}

--实例化一个机甲 
function battleMecha:new(params)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.bs = params.bs -- 当前的battleScene
    nc.bsUtils = params.bsUtils -- 当前的battleSceneUtils
    nc.mechaId = params.mechaId
    nc.area = params.area
    nc.hp = params.hp or 0
    nc.hpMax = nc.hp
	nc.energyMax = params.energyMax -- 储能上限
	nc.curEnergy = 0 -- 当前的储能值
    nc.parent = params.parent

    nc.sp = nil -- 机甲精灵
    nc.hpBgSp = nil -- 血量背景
    nc.hpLb = nil -- 血量文字
    nc.waveSp = nil -- 水波
	nc.energyLb = nil -- m3的当前储能值
	nc.energyBar = nil -- m3的储能进度条
	nc.barBg = nil
    nc:init()
    
    return nc
end

function battleMecha:init()

	if self.container == nil then

		self.container = CCNode:create()
		self.width = 220
		self.height = 220
		if self.mechaId == "m4" then
			self.width = 300
			self.height = 300
		end
		self.container:setContentSize(CCSizeMake(self.width,self.height))
		self.container:setAnchorPoint(ccp(0.5,0.5))
		self.container:setPosition(self.mechaPosCfg[self.area])
		if G_isIOS() == false and self.mechaId == "m4" and self.area == 2 then
			self.container:setPositionY(self.mechaPosCfg[self.area].y + 30)
		end
		self.parent:addChild(self.container, 4) -- 初始化层级是4，攻击时改为5，攻击结束改回4

		-- 身体
	    self.sp = G_addSp(self.container, ccp(self.width/2,self.height/2), "mecha_battle_"..self.mechaId.."_idle"..self.area.."_1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10})
	    self.sp:setOpacity(0)

		-- m3机甲的飘带
		if self.mechaId == "m3" then
			-- 机甲身上的三个小球
			local weaponPosTb = { -- 武器的初始位置
				-- ccp(90, G_SH-465), ccp(110, G_SH-485), ccp(145, G_SH-490)
				ccp(130, self.height-45), ccp(150, self.height-65), ccp(185, self.height-70)
			}
			local weaponZorder = 11
			local ribbonZorder = 1
			if self.area == 1 then -- 向左攻击的
				weaponZorder = 9
				ribbonZorder = -1
				weaponPosTb = {
					-- ccp(490, G_SH-560), ccp(530, G_SH-555), ccp(540, G_SH-580)
					ccp(45, self.height-70), ccp(85, self.height-65), ccp(95, self.height-90)
				}
			end

			local picMaxNum = self.area == 1 and 16 or 15
			local effSp = G_addOneEff(self.sp, ccp(G_getW(self.sp)/2, G_getH(self.sp)/2), picMaxNum, "mecha_battle_m3_spEff"..self.area.."_", {anchorCcp=ccp(0.5,0.5),delay=0.1,childNum=ribbonZorder,startIdx=0,isblend=false,tag=1111})
			effSp:setOpacity(0)

	
			for i = 1, 3, 1 do
				local weaponSp = G_addSp(self.container, weaponPosTb[i], "mecha_battle_m3_weapon"..self.area.."_1.png", {anchorCcp=ccp(0.5, 0.5), noTouch=true, childNum=weaponZorder})
				weaponSp:setTag(300+i)
				weaponSp:setOpacity(0)
				weaponSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(0.5*(i-1)), CCMoveTo:create(1, ccp(weaponPosTb[i].x, weaponPosTb[i].y+5)), CCMoveTo:create(1, ccp(weaponPosTb[i].x, weaponPosTb[i].y))})))
			end

			-- 机甲脚下的影子
			local shadowSp = G_addSp(self.sp, ccp(G_getW(self.sp)/2, 0), "mecha_battle_m3_shadow.png", {anchorCcp=ccp(0.5, 0.5), noTouch=true, childNum=1, tag=2222})
			shadowSp:runAction(CCRepeatForever:create(G_getActionSequence({CCScaleTo:create(0.5, 0.95), CCScaleTo:create(0.6, 0.85), CCScaleTo:create(0.5, 1)})))
			shadowSp:setOpacity(0)
		end

	    local waveDiffX, waveDiffY = 10, 42
		local waveChildNum = 11
	    if self.area ~= 1 then
	    	waveDiffX = 5
	    	waveDiffY = 40
	    end
		if self.mechaId == "m4" then
			waveDiffX = 15
			waveDiffY = 60
			waveChildNum = 0
		end
	    -- 水波
	    self.waveSp = G_addOneEff(self.container, ccp(self.width/2-waveDiffX, self.height/2-waveDiffY), 10, "mecha_battle_m1_wave_", {blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5),delay=0.1,childNum=waveChildNum})
	    self.waveSp:setOpacity(0)

	    -- 开火特效精灵提前create
	    if self.mechaId == "m1" then
	    	-- 1~2为攻击船的开火  3~4为攻击机甲
	    	local pos = {ccp(80,172),ccp(144,144),ccp(85,160),ccp(106,153)}
	    	if self.area == 2 then
	    		pos = {ccp(102,187),ccp(158,161),ccp(128,185),ccp(147,174)}
	    	end
	    	for i=1,4 do
	    		local fireSp = G_addSp(self.container, pos[i], "mecha_battle_m1_fire1.png", {tag=10+i,noTouch=true,anchorCcp=ccp(0.62,0.5),childNum=11})
	    		fireSp:setVisible(false)
	    		G_setBlendFunc(fireSp, GL_SRC_ALPHA, GL_ONE)
	    		fireSp:setRotation(self.area == 1 and -45 or 135)
	    	end
		elseif self.mechaId == "m4" then
	    	local pos = self.area == 1 and ccp(45,145) or ccp(275,250)
			local fireSp = G_addSp(self.container, pos, "mecha_battle_m4_fire1.png", {tag=11,noTouch=true,anchorCcp=ccp(0.5,0.5),childNum=11})
			fireSp:setVisible(false)
			G_setBlendFunc(fireSp, GL_SRC_ALPHA, GL_ONE)
		end

	    -- 血量
	    self.hpBgSp = G_addSp(self.container, ccp(self.width/2,self.height/2+120), "newUI_numBkg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=15})
	    self.hpBgSp:setOpacity(0)
	    self.hpLb = G_addWrapLb(self.hpBgSp, ccp(G_getW(self.hpBgSp)/2,G_getH(self.hpBgSp)/2), FormatNumber(self.hpMax), 20, G_getW(self.hpBgSp)-10, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
	    self.hpLb:setOpacity(0)

		-- 储能进度
		if self.energyMax and self.energyMax > 0 then -- 能量罐进度展示
			local per = 0
			local barX, barY = self.width/2+60, self.height/2-50
			local energyLbX

			-- energyLbX = barX + 100
			if self.area == 1 then
				barX = self.width/2-60
				-- energyLbX = barX - 100
			end

			energyLbX = barX

			self.energyLb = G_addWrapLb(self.container, ccp(energyLbX, barY-35), getlocal("ac_ghost_lb3", {per}), 20, 200, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
			self.energyLb:setOpacity(0)

			AddProgramTimer(self.container,ccp(barX, barY),111,12,nil,"mecha_battle_m3_barBg.png","mecha_battle_m3_bar.png",131,1,1)
			local energyBar = self.container:getChildByTag(111)
			energyBar=tolua.cast(energyBar,"CCProgressTimer")
			energyBar:setPercentage(per)
			energyBar:setRotation(-90)
			energyBar:setScale(0.8)
			self.energyBar = energyBar
			self.energyBar:setOpacity(0)

			local bg = self.container:getChildByTag(131)
			bg:setRotation(90)
			bg:setScale(0.8)
			self.energyBarBg = bg
			self.energyBarBg:setOpacity(0)
		end

	    -- 初始化完成
	    self.status = 1
	end
end

-- 入场动画
function battleMecha:showComeAction(actionCallBack)
	local fadeTime = 0.3
	if G_isNull(self.sp) == false then
		local fadeIn = CCFadeIn:create(fadeTime/self.bs.warSpeed)
	    local cb = CCCallFunc:create(actionCallBack or function()end)
	    self:showIdleAction()
	    self.sp:runAction(G_getActionSequence({fadeIn,cb}))
	end
	if G_isNull(self.waveSp) == false then
		self.waveSp:runAction(CCFadeIn:create(fadeTime/self.bs.warSpeed))
	end
	if G_isNull(self.hpBgSp) == false then
		self.hpBgSp:runAction(CCFadeIn:create(fadeTime/self.bs.warSpeed))
	end
	if G_isNull(self.hpLb) == false then
		self.hpLb:runAction(CCFadeIn:create(fadeTime/self.bs.warSpeed))
	end
	if G_isNull(self.energyLb) == false then
		self.energyLb:runAction(CCFadeIn:create(fadeTime/self.bs.warSpeed))
	end

	if self.mechaId == "m3" then
		for tag = 301, 303, 1 do
			local weaponSp = self.container:getChildByTag(tag)
			if G_isNull(weaponSp) == false then
				weaponSp:runAction(CCFadeIn:create(fadeTime/self.bs.warSpeed))
			end
		end
	end

	if G_isNull(self.energyBar) == false then
		-- self.energyBar:setOpacity(255)
		self.energyBar:runAction(CCFadeIn:create(fadeTime/self.bs.warSpeed))
	end
	
	if G_isNull(self.energyBarBg) == false then
		self.energyBarBg:runAction(CCFadeIn:create(fadeTime/self.bs.warSpeed))
	end

	-- 机甲身上的动画
	local effSp = self.sp:getChildByTag(1111) -- 飘带
	if G_isNull(effSp) == false then
		effSp:runAction(CCFadeIn:create(fadeTime/self.bs.warSpeed))
	end
	-- 影子
	local shadowSp = self.sp:getChildByTag(2222) -- 影子
	if G_isNull(shadowSp) == false then
		shadowSp:runAction(CCFadeIn:create(fadeTime/self.bs.warSpeed))
	end
end

function battleMecha:showIdleAction(delayTime)
	if G_isNull(self.sp) == false then
		self.sp:stopAllActions()
		local delayT = CCDelayTime:create(delayTime or 0)
		local function delayCallBack()
			if G_isNull(self.sp) == false then
				local picMaxNum = 10
				if self.mechaId == "m3" then
					picMaxNum = 17
				elseif self.mechaId == "m4" or self.mechaId == "m5" then
					picMaxNum = 10
				elseif self.mechaId == "m6" then
					picMaxNum = 14
				end

				local idleAction = G_getImageSequenceAnimate("mecha_battle_"..self.mechaId.."_idle"..self.area.."_", 1, picMaxNum, 0.1, true)
				self.sp:runAction(idleAction)
			end
		end
		local endFunc = CCCallFunc:create(delayCallBack)
		self.sp:runAction(G_getActionSequence({delayT, endFunc}))
	end
end

function battleMecha:hhOver()
	-- 回合结束时消除buff
	self:removeEffM(self.mechaEffectTag.EFFECT_BUFF_M6_mb)
	self:removeEffM(self.mechaEffectTag.EFFECT_BUFF_M6_hd)
	if self.skill_m6_mn_num then
		self.skill_m6_mn_num = self.skill_m6_mn_num - 1
		if self.skill_m6_mn_num<1 then
			self.skill_m6_mn_num = nil
			self:removeEffM(self.mechaEffectTag.EFFECT_BUFF_M6_ss)
		end
	end
	-- for i=1,6 do
	-- 	local target = self.bsUtils:getMechaAttackTarget(3-self.area, i)
	-- 	if target then
	-- 		target:animationCtrlByType("mo")
	-- 		target:animationCtrlByType("m6hd")
 --        end
	-- end
end

-- 攻击
-- mechaAttack: true=机甲发起进攻（非协同攻击）
function battleMecha:attack(params)
	if G_isNull(self.sp) == false then
		local delayTime1 = params.delayTime1
		local delayTime2 = params.delayTime2
		local callBack = params.callBack
		local mechaAttack = params.mechaAttack
		local frameNum = 9
		local fireType = mechaAttack == true and "skill" or "atk"
		if self.mechaId == "m2" then
			fireType = "atk"
			frameNum = 7 -- self.area == 1 and 8 or 7
		elseif self.mechaId == "m3" then
			fireType = "atk"
			frameNum = 14
		elseif self.mechaId == "m4" or self.mechaId == "m5" then
			fireType = "atk"
			frameNum = 10
		elseif self.mechaId == "m6" then
			fireType = "atk"
			frameNum = 14
		end

		if self.mechaId=="m5" or self.mechaId=="m6" then
			local action = G_getImageSequenceAnimate("mecha_battle_"..self.mechaId.."_"..fireType..self.area.."_", 1, frameNum, 0.1/self.bs.warSpeed, false)
			local arr = {}
			table.insert(arr,action)
			self.sp:stopAllActions()
			self.sp:runAction(G_getActionSequence(arr))

			E_dealyFun(self.sp, 0.5/self.bs.warSpeed, function()
				self:playAttackAudio(params)
				self:playShellAction(params)
				self:showIdleAction(0.2/self.bs.warSpeed)

				if self.mechaId=="m6" then
					-- 非协同攻击，代表回合开始的时候，机甲攻击
					if params and params.mechaAttack and params.isShowMQHD==true then
						-- 非协同攻击，代表回合开始的时候，机甲攻击
						self:removeEffM(self.mechaEffectTag.EFFECT_BUFF_M6)
						self:removeEffM(self.mechaEffectTag.EFFECT_BUFF_M6b)
						-- 机甲攻击回合开始，检测护盾，给对应人加护盾
						print("回合开始，机甲开火前，检查机甲m6的护盾技能，给机甲和船加上......", self.bs.hhNum, self.area)
						local curHDInfo = self.bsUtils.mechaHuDun[self.bs.hhNum] and self.bsUtils.mechaHuDun[self.bs.hhNum][3-self.area] or {}
						G_dayin(self.bsUtils.mechaHuDun[self.bs.hhNum])
						for i=1,7 do
							local target = self.bsUtils:getMechaAttackTarget(3-self.area, i)
							local skillStr = curHDInfo[i] and tonumber(curHDInfo[i])>0 and "M6HD_"..curHDInfo[i] or nil
							if target and skillStr then
								if i<7 then
					                target:animationCtrlByType("M6HD_"..curHDInfo[i])
					            elseif i==7 then
					                target:showExtraAttackAction("M6HD_"..curHDInfo[i])
					            end
					        end
						end
					end
					if params and params.allData then
						self:checkFireExtraEffect(params.allData)
					end
				end
			end)
		else
			local function callBack1()
				if self.mechaId ~= "m4" then
					-- 播放开火动画
					self:playFireAction(params)
				end
				self:playAttackAudio(params)

				if self.mechaId == "m3" then
					self:playShellAction_m3(params)
				else
					self:playShellAction(params)
				end
				self:showIdleAction(self.mechaId == "m2" and 0 or 0.2/self.bs.warSpeed)
			end
			local function callBack2()
				if self.mechaId == "m4" then -- m4机甲的开火动画提前播放
					params.fireDelay = 0.55 / self.bs.warSpeed
					-- 播放开火动画
					self:playFireAction(params)
				end
				self:checkFireExtraEffect(params.allData)
			end
			local beforeFunc = CCCallFunc:create(callBack2)
			local action = G_getImageSequenceAnimate("mecha_battle_"..self.mechaId.."_"..fireType..self.area.."_", 1, frameNum, 0.1/self.bs.warSpeed, false)
			local endFunc = CCCallFunc:create(callBack1)
			local arr = {}
			if delayTime1 then
				local delay1 = CCDelayTime:create(delayTime1)
				table.insert(arr,delay1)
			end
			table.insert(arr,beforeFunc)
			table.insert(arr,action)
			table.insert(arr,endFunc)
			self.sp:stopAllActions()
			self.sp:runAction(G_getActionSequence(arr))
		end
	end
end

function battleMecha:getExtraEffectForFleet(dataVo)
	local skillMap = {}
	if dataVo.skillKey then
		for kk, vv in pairs(dataVo.skillKey) do
			local key = string.sub(kk, 1, 2)
			skillMap[key] = 1
		end
	end
	local bRet = ""
	for k,v in pairs(skillMap) do
		if k == "MA" or k == "MB" or k == "MC" or k == "ME" or k == "MH" then
			bRet = bRet .. k
		end
	end
	return bRet
end

-- 检查是否有需要在被攻击机甲身上展示的特效
function battleMecha:checkBeAttackedExtraEffect(dataVo)
	local skillMap = {}
	if dataVo.skillKey then
		for kk, vv in pairs(dataVo.skillKey) do
			local key = string.sub(kk, 1, 2)
			if string.sub(kk, 1, 4)=="M6HD" then
				key = "M6HD"
			end
			if key=="FZ" or key=="MP" or key=="M6HD" or key=="HD" then
				skillMap[key] = kk
			else
				skillMap[key] = 1
			end
		end
	end
	for k,v in pairs(skillMap) do
		if k == "MB" or k == "ME" or k == "MG" or k == "mg" or k == "MJ" or k == "FZ" or k == "MP" or k == "M6HD" or k=="HD" or k=="ms" then
			if k=="FZ" or k=="MP" or k=="M6HD" or k=="HD" then
				self:showExtraAttackAction(v)
			else
				self:showExtraAttackAction(k)
			end
		end
	end
end

-- 检查是否有需要在开火机甲身上展示的特效
function battleMecha:checkFireExtraEffect(allData)
	if allData then
		local skillMap = {}
		for k, v in pairs(allData) do
			local dataVo = self.bsUtils:formatMechaReportData(v)
			if dataVo.skillKey then
				for kk, vv in pairs(dataVo.skillKey) do
					local key = string.sub(kk, 1, 2)
					if key=="MT" then
						skillMap[key] = vv
					elseif key=="MO" or key=="MN" then
						skillMap[key] = kk
					else
						skillMap[key] = 1
					end
					-- 如果有追击，则屏蔽反击展示
					if key == self.bsUtils.zjKey or (key == self.bsUtils.fjKey and skillMap[self.bsUtils.zjKey] == 1) then
						skillMap[self.bsUtils.fjKey] = nil
					end
				end
			end
		end
		for k,v in pairs(skillMap) do
			if k=="MT" or k=="MO" or k=="MN" then
				self:showExtraAttackAction(v)
			elseif k == "ZJ" or k == "FJ" or k == "MD" or k == "MF" or k == "CN" or k == "MI" or k == "mi" then
				self:showExtraAttackAction(k)
			end
		end
	end
end

function battleMecha:showExtraAttackAction(extraKey)
	-- print("#test# ".."机甲"..self.mechaId.."触发额外动作",extraKey)
	local eType = string.sub(extraKey, 1, 2)

	if eType == "ZJ" or eType == "FJ" then
		if self.mechaId == "m4" then -- m4机甲的ZJ不是连击，不需要显示文字
			do return end
		end
		local wordSp = G_addSp(self.container, ccp(self.width/2,self.height/2), "mecha_battle_word_"..eType..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=20})
		local scale1 = CCScaleTo:create(0.25/self.bs.warSpeed, 1)
		local move1 = CCMoveTo:create(0.25/self.bs.warSpeed, ccp(self.width/2,self.height/2+30))
		local spawn1 = CCSpawn:createWithTwoActions(scale1,move1)
		local delay1 = CCDelayTime:create(0.5/self.bs.warSpeed)
		local scale2 = CCScaleTo:create(0.25/self.bs.warSpeed, 0.1)
		local move2 = CCMoveTo:create(0.25/self.bs.warSpeed, ccp(self.width/2,self.height/2+60))
		local spawn2 = CCSpawn:createWithTwoActions(scale2,move2)
		local fade1 = CCFadeOut:create(0.1/self.bs.warSpeed)
		local function endHandler()
			if G_isNull(wordSp) == false then
				wordSp:removeFromParentAndCleanup(true)
			end
		end
		local endFunc = CCCallFunc:create(endHandler)
		local seq = G_getActionSequence({spawn1,delay1,spawn2,fade1,endFunc})
		wordSp:runAction(seq)
	elseif eType == "CN" then -- 机甲储能攻击的效果
		self.curEnergy = 0
		self:refreshEnergyLb() -- 重置当前的储能值
	elseif eType == "MG" then -- 增加麻痹状态，无法开火攻击
		G_addOneEff(self.container, ccp(self.width * 0.5, self.height * 0.5), 10, "mecha_skillEffect_"..eType.."_",{delayTime3=0.1/self.bs.warSpeed,startIdx=1, delay=0.1/self.bs.warSpeed, isOne = true, blendInfo={GL_SRC_ALPHA, GL_ONE}, childNum=20})

		self:addPalsyEffectToMecha()
	elseif eType == "mg" then -- 移除麻痹状态
		self:removePalsyEffectToMecha()
	elseif eType == "MJ" then  -- 被攻击时，因为虚空状态免疫伤害，播放紫色晃动动画
		G_addOneEff(self.container, ccp(self.width * 0.5, self.height * 0.5), 8, "mecha_skillEffect_MJ"..self.area.."_",{delayTime3=0.1/self.bs.warSpeed,startIdx=1, delay=0.1/self.bs.warSpeed, isOne = true, blendInfo={GL_SRC_ALPHA, GL_ONE}, childNum=20})
	elseif eType == "MI" then -- 增加虚空状态，使自身免疫攻击
		self:addVoidEffectToMecha()
	elseif eType == "mi" then -- 移除虚空状态
		self:removeVoidEffectToMecha()
	elseif string.sub(extraKey, 1,2) == "MK" then
        self:removeEffM(self.mechaEffectTag.EFFECT_BUFF_M5)
        local numTb = G_getNumTb(string.sub(extraKey, 3))
        if numTb and numTb[1] and numTb[1]>0 then
	        local buffSp = G_addSp(self.container, ccp(self.width * 0.5-10, self.height*0.5+150), "mech_battle_m5_buff.png", {anchorCcp=ccp(0.5,0.5), childNum=20, tag=self.mechaEffectTag.EFFECT_BUFF_M5})
	        for k,v in pairs(numTb) do
	        	G_addSp(buffSp, ccp(22*k, 0), "mech_battle_m5_buff"..v..".png", {anchorCcp=ccp(0,0)})
	        end
	    end
	elseif string.sub(extraKey, 1,2) == "ML" then
		self:removeEffM(self.mechaEffectTag.EFFECT_ML)
        self.MLHHNum = tonumber(string.sub(extraKey, 3))
        G_addOneEff(self.container, ccp(self.width * 0.5, self.height * 0.5), 10, "mecha_battle_FTb",{delayTime3=0.1/self.bs.warSpeed,startIdx=1, delay=0.1/self.bs.warSpeed, blendInfo={GL_SRC_ALPHA, GL_ONE}, childNum=20, tag=self.mechaEffectTag.EFFECT_ML})
    elseif string.sub(extraKey, 1,2) == "FZ" then
    	local dataTb = Split(extraKey, "_")
    	local target = self.bsUtils:getMechaAttackTarget(3-self.area, tonumber(dataTb[2]))
    	target:animationCtrlByType("MK"..dataTb[3])
    elseif string.sub(extraKey, 1,2) == "MP" then
    	self:removeEffM(self.mechaEffectTag.EFFECT_BUFF_M6)
    	self:removeEffM(self.mechaEffectTag.EFFECT_BUFF_M6b)
        local numTb = G_getNumTb(string.sub(extraKey, 3))
        if numTb and numTb[1] and numTb[1]>0 then
	        local buffSp = G_addSp(self.container, ccp(self.width * 0.5-10, self.height*0.5+150), "mech_battle_m6_buff.png", {anchorCcp=ccp(0.5,0.5), childNum=20, tag=self.mechaEffectTag.EFFECT_BUFF_M6})
	        for k,v in pairs(numTb) do
	        	G_addSp(buffSp, ccp(5+22*k, 0), "mech_battle_m6_buff"..v..".png", {anchorCcp=ccp(0,0)})
	        end
	    end
    	G_addOneEff(self.container, ccp(self.width * 0.5, self.height * 0.5), 10, "mech_battle_m6_fcyj",{delayTime3=0.1/self.bs.warSpeed,startIdx=1, delay=0.1/self.bs.warSpeed, blendInfo={GL_SRC_ALPHA, GL_ONE}, childNum=20, tag=self.mechaEffectTag.EFFECT_BUFF_M6b})
    elseif string.sub(extraKey, 1,2) == "MO" then --麻痹
    	local posIdx = tonumber(string.sub(extraKey, 3))
    	local target = self.bsUtils:getMechaAttackTarget(self.area, posIdx)
    	if posIdx==7 then
    		target:playMOEff()
    	else
    		target:animationCtrlByType("MO")
    	end
    elseif string.sub(extraKey, 1,2) == "MN" then --受损
    	local lastNum = tonumber(string.sub(extraKey, 3))
    	print("出发了机甲受损....", extraKey, lastNum)
    	local target = self.bsUtils:getMechaAttackTarget(self.area, 7)
    	target:playMNEff(lastNum)
    -- elseif eType == "mn" then
    -- 	self:removeEffM(self.mechaEffectTag.EFFECT_BUFF_M6_ss)
    elseif string.sub(extraKey, 1, 4) == "M6HD" then
    	local tmp = tolua.cast(self.container:getChildByTag(self.mechaEffectTag.EFFECT_BUFF_M6_hd), "CCSprite")
    	if tmp then
    		return
    	end
    	G_addOneEff(self.container, ccp(self.width * 0.5, self.height * 0.5), 10, "mech_battle_m6_hdGlow",{delayTime3=0.1/self.bs.warSpeed,startIdx=1, delay=0.1/self.bs.warSpeed, blendInfo={GL_SRC_ALPHA, GL_ONE}, childNum=20, tag=self.mechaEffectTag.EFFECT_BUFF_M6_hd})
    	-- self.m6hdNum = tonumber(string.sub(extraKey, 6))
    elseif string.sub(extraKey, 1, 2) == "HD" then
    	-- 触发护盾反伤
    	local tb = Split(extraKey, "HD_")
        local tb2 = Split(tb[2] or {}, "_")

        function splitsss(str, delimiter)
            local result = {}
            local pattern = "(.-)"..delimiter.."()"
            local last_pos = 1
            for part, pos in str:gmatch(pattern) do
                table.insert(result, part)
                last_pos = pos
            end
            -- 添加最后一个分隔符后的内容
            table.insert(result, str:sub(last_pos))
            return result
        end

        for k,v in pairs(tb2) do
            local infoTb = splitsss(v, "%.")
            local area = self.area
            local posIdx = tonumber(infoTb[1])
            local attNum = tonumber(infoTb[2])
            local hpNum = tonumber(infoTb[3])
            local target = self.bsUtils:getMechaAttackTarget(area, posIdx)
            if posIdx<7 then
                target:beAttacked(0, target.tid, attNum, attNum.."-"..hpNum, true, nil, nil, nil, nil, target.pos, nil, nil, nil, nil, nil, {})
            elseif posIdx==7 then
                local data = {hpLose=attNum, hpCur=hpNum}
                if target and target:checkCanBattle() then
                    target:beAttacked(data,0.1)
                end
            end
        end
    elseif eType=="ms" then
		self:removeEffM(self.mechaEffectTag.EFFECT_BUFF_M6_hd)
	elseif eType=="MT" then
		self:playMTSkill(extraKey)
	else
		G_addOneEff(self.container, ccp(self.width * 0.5, self.height * 0.5 + 120), 10, "mecha_skillEffect_"..eType.."_",{delayTime3=0.2/self.bs.warSpeed,startIdx=1, delay=0.1/self.bs.warSpeed, isOne = true, blendInfo={GL_SRC_ALPHA, GL_ONE}, childNum=20})
	end
end

function battleMecha:playMTSkill(extraKey)
	-- "7-126-33-1-MQ&MT_1-216-31_2-216-43_4-216-37_5-216-37_6-216-40"
	local tb = Split(extraKey, "MT_")
	local tb2 = Split(tb[2] or {}, "_")


    function splitsss(str, delimiter)
	    local result = {}
	    local pattern = "(.-)"..delimiter.."()"
	    local last_pos = 1
	    for part, pos in str:gmatch(pattern) do
	        table.insert(result, part)
	        last_pos = pos
	    end
	    -- 添加最后一个分隔符后的内容
	    table.insert(result, str:sub(last_pos))
	    return result
	end

	for k,v in pairs(tb2) do
		local infoTb = splitsss(v, "%.")
        local area = self.area
        local posIdx = tonumber(infoTb[1])
        local attNum = tonumber(infoTb[2])
        local hpNum = tonumber(infoTb[3])
        local target = self.bsUtils:getMechaAttackTarget(area, posIdx)
        if posIdx<7 then
            target:beAttacked(0, target.tid, attNum, attNum.."-"..hpNum, true, nil, nil, nil, nil, target.pos, nil, nil, nil, nil, nil, {})
        elseif posIdx==7 then
            local data = {hpLose=attNum, hpCur=hpNum}
            if target and target:checkCanBattle() then
                target:beAttacked(data,0.1)
            end
        end
	end
end

-- 机甲m6麻痹特效
function battleMecha:playMOEff()
	local tmp = tolua.cast(self.container:getChildByTag(self.mechaEffectTag.EFFECT_BUFF_M6_mb), "CCSprite")
    if tmp then
    	return
    end
	G_addOneEff(self.container, ccp(self.width * 0.5, self.height * 0.5), 10, "mech_battle_m6_mbGlow",{delayTime3=0.1/self.bs.warSpeed,startIdx=1, delay=0.1/self.bs.warSpeed, blendInfo={GL_SRC_ALPHA, GL_ONE}, childNum=20, tag=self.mechaEffectTag.EFFECT_BUFF_M6_mb})
end

-- 机甲m6易伤特效
function battleMecha:playMNEff(skill_m6_mn_num)
	self.skill_m6_mn_num = skill_m6_mn_num
	local tmp = tolua.cast(self.container:getChildByTag(self.mechaEffectTag.EFFECT_BUFF_M6_ss), "CCSprite")
	if tmp then
		return
	end
	G_addOneEff(self.container, ccp(self.width * 0.5-20, self.height * 0.5+20), 10, "mech_battle_m6_ssGlow",{delayTime3=0.1/self.bs.warSpeed,startIdx=1, delay=0.1/self.bs.warSpeed, blendInfo={GL_SRC_ALPHA, GL_ONE}, childNum=20, tag=self.mechaEffectTag.EFFECT_BUFF_M6_ss})
end

function battleMecha:checkML(hhNum)
	if hhNum>self.MLHHNum then
		self.MLHHNum = 0
		self:removeEffM(self.mechaEffectTag.EFFECT_ML)
	end
end

function battleMecha:removeEffM(effType)
	local tmp = tolua.cast(self.container:getChildByTag(effType), "CCSprite")
    if tmp then
    	tmp:stopAllActions()
        tmp:removeFromParentAndCleanup(true)
        tmp=nil

        if effType==self.mechaEffectTag.EFFECT_BUFF_M6_hd then
        	-- self.m6hdNum = nil
    		G_addOneEff(self.container, ccp(self.width * 0.5, self.height * 0.5), 10, "mech_battle_m6_hdsl",{isOne=true, delayTime3=0.1/self.bs.warSpeed,startIdx=1, delay=0.1/self.bs.warSpeed, blendInfo={GL_SRC_ALPHA, GL_ONE}, childNum=20, tag=self.mechaEffectTag.EFFECT_BUFF_M6_hdsl})
    	end
    end
end

function battleMecha:refreshEnergyLb(mechaVo)
	if mechaVo~=nil and mechaVo.energyLb then
		local per = math.min(100, mechaVo.curEnergy/mechaVo.energyMax*100)
		if mechaVo.curEnergy > 0 and per < 0.01 then
			per = 0.01
		end
		-- mechaVo.energyLb:setString(getlocal("ac_ghost_lb3", {string.format("%.2f",per)}).."\n"..mechaVo.curEnergy.."&&"..mechaVo.energyMax)
		mechaVo.energyLb:setString(getlocal("ac_ghost_lb3", {string.format("%.2f",per)}))
		mechaVo.energyBar:setPercentage(per)
	elseif self.energyLb then
		local per = math.min(100, self.curEnergy/self.energyMax*100)
		if self.curEnergy > 0 and per < 0.01 then
			per = 0.01
		end
		-- self.energyLb:setString(getlocal("ac_ghost_lb3", {string.format("%.2f",per)}).."\n"..self.curEnergy.."&&"..self.energyMax)
		self.energyLb:setString(getlocal("ac_ghost_lb3", {string.format("%.2f",per)}))
		self.energyBar:setPercentage(per)
	end
end

-- 开火动画(通用的)
function battleMecha:playFireAction(params)
	if self.mechaId == "m1" or self.mechaId == "m4" then
		local idx = params.mechaAttack == true and 12 or 10
		local tagTb = {13, 14} -- 协同攻击
		local endIdx = 8
		local frameTime = 0.07
		if params.mechaAttack == true then -- 机甲攻击全体，需要四个炮管都开火
			tagTb = {11,12,13,14}
		end
		if self.mechaId == "m4" then
			tagTb = {11}
			endIdx = 7
			frameTime = 0.1
		end
		for k,v in pairs(tagTb) do
			local fireSp = tolua.cast(self.container:getChildByTag(v),"CCSprite")
			if fireSp then
				local time = frameTime/self.bs.warSpeed
				local action = G_getImageSequenceAnimate("mecha_battle_"..self.mechaId.."_fire", 1, endIdx, time, false)
				local delayTime = CCDelayTime:create(params.fireDelay or 0)
				local function callBackBefore()
					if G_isNull(fireSp) == false then
						fireSp:setVisible(true)
					end
				end
				local beforeFunc = CCCallFunc:create(callBackBefore)
				local function callBackEnd()
					if G_isNull(fireSp) == false then
						fireSp:setVisible(false)
					end
				end
				local endFunc = CCCallFunc:create(callBackEnd)
				fireSp:runAction(G_getActionSequence({delayTime,beforeFunc,action,endFunc}))
			end
		end
	end
end
--QD/ZB/JT/HD/SJ/FB
-- 弹道动画 m1 m2 m4通用
function battleMecha:playShellAction(params)
	-- print("攻击：", params.mechaAttack)
	if params.mechaAttack == true then
		local allData = params.allData
		local len = #allData
		if allData then
			for k,v in pairs(allData) do
	            local data = self.bsUtils:formatMechaReportData(v)
	            local target = self.bsUtils:getMechaAttackTarget(self.area, data.bPos)
	            -- 确认是机甲主动攻击，并且找到目标
	            if data.aPos == self.bsUtils.mechaPos and target then
	            	-- print("机甲攻击 target ####:",target.area,target.pos)
	            	local function gotoCallBack()
	            		local function paramsCb()
	            			local callBack = params.callBack
	                    	if callBack then
								callBack()
							end
	            		end
	            		if self.mechaId=="m5" or self.mechaId=="m6" then
	            			print("完事了", params.callBack)
	            			paramsCb()
	            		else
		            		local delayTime = CCDelayTime:create(2.2/self.bs.warSpeed)
		            		local cbFunc = CCCallFunc:create(paramsCb)
		            		self.container:runAction(G_getActionSequence({delayTime,cbFunc}))
		            	end
	            	end
	                self:battleLogic(data,target,gotoCallBack,k==len)
	            end
	        end
		end
	else
		-- 机甲打机甲的动画
		if self.mechaId == "m1" then
			self:playShellToMecha_m1(params.callBack)
		elseif self.mechaId == "m2" then
			local target = self.bsUtils:getBeAttackedMecha(self.area)
			self:playShellToTarget_m2(target,params.callBack)
		elseif self.mechaId == "m4" then
			local target = self.bsUtils:getBeAttackedMecha(self.area)
			self:playShellToTarget_m4(target,params.callBack)
		elseif self.mechaId == "m5" then
			local target = self.bsUtils:getBeAttackedMecha(self.area)
			self:playShellToTargetJJ_m5(target,params.callBack)
		elseif self.mechaId == "m6" then
			local target = self.bsUtils:getBeAttackedMecha(self.area)
			self:playShellToTarget_m6(target,params.callBack)
		end
	end
end

-- m3机甲三个小球攻击、弹道的动画 hasCN -- 储能攻击的效果 isSync -- 协同攻击的标志 isAttackMecha -- 群体攻击是否攻击机甲
function battleMecha:addWeaponEff_m3(endCallFunc, isSingleAttack, target, attackData, hasCN, isSync, isAttackMecha)
	local timeSpeed = 1
	if isSync == true then
		timeSpeed = 4
	end

	for tag = 301, 303, 1 do
		local weaponSp = self.container:getChildByTag(tag)
		if weaponSp then
			weaponSp:setVisible(false)
		end
	end
	
	local weaponPic = "mecha_battle_m3_weapon"..self.area.."_"
	local weaponLineAnchor = ccp(0.9, 0.5)
	local routeAnchor = ccp(0.05, 0.5)

	local weaponPosTb = { -- 武器的初始位置
		ccp(90, G_SH-465), ccp(110, G_SH-485), ccp(145, G_SH-490)
	}
	local actionTime1 = { -- 武器序列帧的播放时间间隔
		{0.33, 0.5, 3-0.83},
		{0.33, 0.77, 3-0.77},
		{0.33, 0.9, 3-0.9}
	}
	local movePos = { -- 最后一帧武器的关键点位移
		{ccp(210, G_SH-465), ccp(210, G_SH-465), ccp(430, G_SH-635)},
		{ccp(110, G_SH-555), ccp(110, G_SH-555), ccp(250, G_SH-560)},
		{ccp(260, G_SH-545), ccp(260, G_SH-545), ccp(80, G_SH-470)}
	}
	local moveRotaion = {-25, -10, -5} -- 最后一帧武器的旋转角度
	local routePosCfg = { -- 攻击弹道的位置和旋转角度
		{ccp(455, G_SH-595), -75},
		{ccp(288, G_SH-521), -62},
		{ccp(125, G_SH-430), -51},
		{ccp(233, G_SH-565), 10}
	}
	local weaponLinePosInfo = { -- 武器线条的位置、缩放、旋转角度
		{{ccp(270, G_SH-430), 0.7}, {ccp(450, G_SH-585), 1, 37}},
		{{ccp(150, G_SH-550), 0.5, 90}, {ccp(150, G_SH-550), 0.8}},
		{{ccp(315, G_SH-525), 0.65, 28}, {ccp(110, G_SH-430), 0.85, -157}},
	}
	if self.area == 1 then -- 向左攻击的
		weaponPosTb = {
			ccp(490, G_SH-560), ccp(530, G_SH-555), ccp(540, G_SH-580)
		}

		movePos = {
			{ccp(390, G_SH-580), ccp(390, G_SH-580), ccp(405, G_SH-660)},
			{ccp(525, G_SH-665), ccp(525, G_SH-665), ccp(265, G_SH-575)},
			{ccp(355, G_SH-655), ccp(355, G_SH-655), ccp(590, G_SH-725)}
		}
		moveRotaion = {-10, -5, -5} -- 最后一帧武器的旋转角度

		routePosCfg = { -- 攻击弹道的位置和旋转角度
			{ccp(365, G_SH-678), 115},
			{ccp(220, G_SH-593), 120},
			{ccp(545, G_SH-740), 130},
			{ccp(407, G_SH-570), 180}	
		}
		weaponLinePosInfo = { -- 武器线条的位置、缩放、旋转角度
			{{ccp(335, G_SH-600), 0.6, 165}, {ccp(370, G_SH-705), 1, 77}},
			{{ccp(485, G_SH-710), 0.6, 90}, {ccp(225, G_SH-595), 1, 199}},
			{{ccp(290, G_SH-675), 1, 158}, {ccp(110, G_SH-430), 0.85, -157}},
		}
	end

	local routeRotCfg = {}
	if isSingleAttack == true then -- 单体攻击的需要调整弹道的角度、位置以及缩放
		if attackData.bPos == self.bsUtils.mechaPos then -- 被攻击的是机甲
			movePos = {
				{ccp(210, G_SH-465), ccp(210, G_SH-465), ccp(295, G_SH-395)},
				{ccp(110, G_SH-555), ccp(110, G_SH-555), ccp(225, G_SH-445)},
				{ccp(260, G_SH-545), ccp(260, G_SH-545), ccp(190, G_SH-540)}
			}
			moveRotaion = {85, 75, 65}
			routePosCfg = {
				{ccp(325, G_SH-434), 39},
				{ccp(260, G_SH-475), 26},
				{ccp(233, G_SH-565), 10}		
			}
			if self.area == 1 then
				movePos = {
					{ccp(390, G_SH-580), ccp(390, G_SH-580), ccp(380, G_SH-455)},
					{ccp(525, G_SH-665), ccp(525, G_SH-665), ccp(435, G_SH-505)},
					{ccp(355, G_SH-655), ccp(355, G_SH-655), ccp(440, G_SH-590)}
				}
				moveRotaion = {20, 25, 45}
				routePosCfg = {
					{ccp(338, G_SH-442), 154},
					{ccp(399, G_SH-495), 166},
					{ccp(407, G_SH-570), 180}		
				}
			end
		else -- 被攻击的是船
			routeRotCfg = { -- 6个位置的三条不同的弹道
				{{-195}, {-250}, {-180}},
				{{-240}, {-275}, {-208}},
				{{-285}, {-305}, {-220}},
				{{-225}, {-255}, {-205, 1.15}},
				{{-237}, {-260}, {-215, 1.25}},
				{{-265}, {-285, 1.15}, {-235}}
			}
			if self.area == 2 then
				routeRotCfg = {
					{{-135}, {-110}, {-20}},
					{{-108}, {-65}, {-20}},
					{{-90}, {-10}, {-10}},
					{{-110}, {-85}, {-50}},
					{{-87}, {-60}, {-35}},
					{{-80}, {-45}, {-20}}
				}
			end
		end
	end

	for i = 1, 3, 1 do
		local shellNode = CCNode:create()
		shellNode:setContentSize(CCSizeMake(G_SW, G_SH))
		shellNode:setAnchorPoint(ccp(0.5,0.5))
		shellNode:setPosition(G_SW/2, G_SH/2)
		self.parent:addChild(shellNode, 6)

		local sp1 = G_addSp(shellNode, weaponPosTb[i], weaponPic.."1.png", {anchorCcp=ccp(0.5, 0.5), noTouch=true, childNum=1})
		local sp2, sp3

		local function showRouteEnd()

			for tag = 301, 303, 1 do
				local weaponSp = self.container:getChildByTag(tag)
				if weaponSp then
					weaponSp:setVisible(true)
				end
			end

			if shellNode then
				shellNode:removeFromParentAndCleanup(true)
				shellNode = nil
			end
		end

		local function showRoute() -- 弹道
			if i == 3 and endCallFunc then
				endCallFunc()
			end
			local routePos = routePosCfg[i][1]
			local routeRotation = routePosCfg[i][2]
			local routeScale = routePosCfg[i][3] or 1
			-- 单个船的角度等参数需要加个处理
			if isSingleAttack == true then -- 单体攻击的需要调整弹道的角度、位置以及缩放
				if attackData.bPos ~= self.bsUtils.mechaPos then -- 被攻击的是船
					routePos = routePosCfg[i][1]

					-- 计算弹道旋转角度
					-- local startPos1 = self.container:convertToWorldSpace(routePos)
					-- local aimPos = target:getAimPos()
					-- local endPos1 = ccp(aimPos.x-25, aimPos.y+10)
					-- routeRotation = self:getShellRotation(startPos1, endPos1)

					routeRotation = routeRotCfg[attackData.bPos][i][1]
					routeScale = routeRotCfg[attackData.bPos][i][2] or 1
				end
			end
			local shellPic = "mecha_battle_m3_shell1_"
			if hasCN == true then
				shellPic = "mecha_battle_m3_shell2_"
			end

			local routeNum = (isAttackMecha == true and i == 3) and 2 or 1
			for ii = 1, routeNum, 1 do
				if ii == 2 then -- 机甲身上再加一条弹道
					routePos = routePosCfg[4][1]
					routeRotation = routePosCfg[4][2]
					routeScale = routePosCfg[i][3] or 1
				end
				local routeSp
				if ii == routeNum then
					routeSp = G_addOneEff(shellNode, routePos, 10, shellPic, {startIdx=1, isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true, callBack=showRouteEnd, anchorCcp=routeAnchor, delay=0.1/timeSpeed/self.bs.warSpeed})
				else
					routeSp = G_addOneEff(shellNode, routePos, 10, shellPic, {startIdx=1, isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true, anchorCcp=routeAnchor, delay=0.1/timeSpeed/self.bs.warSpeed})
				end
				routeSp:setRotation(routeRotation)
				routeSp:setScale(routeScale)
			end
		end

		local function showSp3() -- 小球位移、消失的动画
			if sp2 then
				sp2:setVisible(false)
			end
			sp3 = G_addSp(shellNode, weaponPosTb[i], weaponPic.."9.png", {anchorCcp=ccp(0.5, 0.5), noTouch=true, childNum=1})

			local spawn1 = G_getActionSpawn({CCRotateTo:create(0.3/timeSpeed/self.bs.warSpeed, moveRotaion[i]/3), CCMoveTo:create(0.3/timeSpeed/self.bs.warSpeed, movePos[i][1])})
			local spawn2 = G_getActionSpawn({CCRotateTo:create(0.2/timeSpeed/self.bs.warSpeed, moveRotaion[i]/3*2), CCMoveTo:create(0.3/timeSpeed/self.bs.warSpeed, movePos[i][2])})
			local spawn3 = G_getActionSpawn({CCRotateTo:create(0.2/timeSpeed/self.bs.warSpeed, moveRotaion[i]), CCMoveTo:create(0.3/timeSpeed/self.bs.warSpeed, movePos[i][3])})

			sp3:runAction(G_getActionSequence({CCDelayTime:create((1-actionTime1[i][2])/timeSpeed/self.bs.warSpeed), spawn1, spawn2, spawn3, CCCallFuncN:create(showRoute), CCDelayTime:create(1/timeSpeed/self.bs.warSpeed), CCFadeOut:create(0.3)}))
		end
		
		local function showSp2() -- 球运动的序列帧
			sp1:setVisible(false)

			sp2 = G_addOneEff(shellNode, weaponPosTb[i], 9, weaponPic, {startIdx=2, isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true, callBack=showSp3, anchorCcp=ccp(0.5, 0.5), delay=actionTime1[i][2]/8/timeSpeed/self.bs.warSpeed})
		end
		local callFunc=CCCallFunc:create(showSp2)
		sp1:runAction(G_getActionSequence({CCDelayTime:create(actionTime1[i][1]/timeSpeed/self.bs.warSpeed) ,callFunc}))

		-- 武器线条
        -- local animArr1=CCArray:create() -- 武器线条1
        -- for i=0, 10, 1 do
        --     local lineFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mecha_battle_m3_weaponLine_"..i..".png")
        --     if lineFrame then
        --        animArr1:addObject(lineFrame)
        --     end
        -- end
        -- local lineSp1 = CCSprite:createWithSpriteFrameName("mecha_battle_m3_weaponLine_0.png")
        -- lineSp1:setAnchorPoint(ccp(0.5, 0.5))
        -- lineSp1:setPosition(weaponLinePosInfo[i][1][1])
		-- lineSp1:setOpacity(0)
		-- if weaponLinePosInfo[i][1][2] then
		-- 	lineSp1:setScale(weaponLinePosInfo[i][1][2])
		-- end
		-- if weaponLinePosInfo[i][1][3] then
		-- 	lineSp1:setRotation(weaponLinePosInfo[i][1][3])
		-- end
        -- shellNode:addChild(lineSp1, 3)
        -- local animation=CCAnimation:createWithSpriteFrames(animArr1)
        -- animation:setDelayPerUnit(0.36/11)

		-- local function showLine1()
		-- 	lineSp1:setOpacity(255)
		-- end
		-- local function removeLine1()
		-- 	lineSp1:removeAllChildrenWithCleanup(true)
		-- 	lineSp1 = nil
		-- end

        -- local animate=CCAnimate:create(animation)
        -- local sArr1 =CCArray:create()
        -- sArr1:addObject(CCDelayTime:create(1))
		-- sArr1:addObject(CCCallFunc:create(showLine1))
        -- sArr1:addObject(animate)
		-- sArr1:addObject(CCCallFunc:create(removeLine1))
        -- local seq = CCSequence:create(sArr1)
        -- lineSp1:runAction(seq)

		
		-- local animArr2=CCArray:create() -- 武器线条2
        -- for i=0, 10, 1 do
        --     local lineFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mecha_battle_m3_weaponLine_"..i..".png")
        --     if lineFrame then
        --        animArr2:addObject(lineFrame)
        --     end
        -- end
        -- local lineSp2 = CCSprite:createWithSpriteFrameName("mecha_battle_m3_weaponLine_0.png")
        -- lineSp2:setAnchorPoint(ccp(0.5, 0.5))
		-- lineSp2:setOpacity(0)
        -- lineSp2:setPosition(weaponLinePosInfo[i][2][1])
		-- if weaponLinePosInfo[i][2][2] then
		-- 	lineSp2:setScale(weaponLinePosInfo[i][2][2])
		-- end
		-- if weaponLinePosInfo[i][2][3] then
		-- 	lineSp2:setRotation(weaponLinePosInfo[i][2][3])
		-- end
        -- shellNode:addChild(lineSp2, 3)
        -- local animation2=CCAnimation:createWithSpriteFrames(animArr2)
        -- animation2:setDelayPerUnit(0.25/11)

		-- local function showLine2()
		-- 	lineSp2:setOpacity(255)
		-- end
		-- local function removeLine2()
		-- 	lineSp2:removeAllChildrenWithCleanup(true)
		-- 	lineSp2 = nil
		-- end

        -- local animate=CCAnimate:create(animation2)
        -- local sArr2 =CCArray:create()
        -- sArr2:addObject(CCDelayTime:create(1.5))
		-- sArr2:addObject(CCCallFunc:create(showLine2))
        -- sArr2:addObject(animate)
		-- sArr2:addObject(CCCallFunc:create(removeLine2))
        -- local seq = CCSequence:create(sArr2)
        -- lineSp2:runAction(seq)
	end
end

-- m3的弹道
function battleMecha:playShellAction_m3(params)
	if params.mechaAttack == true then
		local allData = params.allData
		local len = #allData
		if allData then
			local function endFunc()
				for k,v in pairs(allData) do
					local data = self.bsUtils:formatMechaReportData(v)
	
					local target = self.bsUtils:getMechaAttackTarget(self.area, data.bPos)
					-- 确认是机甲主动攻击，并且找到目标
					if data.aPos == self.bsUtils.mechaPos and target then
						-- print("机甲攻击 target ####:",target.area,target.pos)
						local function gotoCallBack()
							local function paramsCb()
								local callBack = params.callBack
								if callBack then
									callBack()
								end
							end
							local delayTime = CCDelayTime:create(2.2/self.bs.warSpeed)
							local cbFunc = CCCallFunc:create(paramsCb)
							self.container:runAction(G_getActionSequence({delayTime,cbFunc}))
						end
						self:battleLogic(data,target,gotoCallBack,k==len)
	
						-- 刷新机甲储能的数据
						if data.energyInfo then
							local energyData = Split(data.energyInfo, "|")
							if energyData[1] then -- 自己的机甲
								self.curEnergy = self.curEnergy + energyData[1]
								self:refreshEnergyLb()
							end
						
							-- 敌方的机甲
							if energyData[2] then -- 对方的机甲
								local enemyMecha = self.bsUtils:getMechaAttackTarget(self.area, 7)
								if enemyMecha then
									enemyMecha.curEnergy = enemyMecha.curEnergy + energyData[2]
									self:refreshEnergyLb(enemyMecha)
								end
							end
						end
	
					end
				end
			end
			if len > 1 then -- 攻击多个目标的
				local hasCN -- 检查是不是有储能攻击的技能
				local isAttackMecha
				for k, v in pairs(allData) do
					local temp = self.bsUtils:formatMechaReportData(v)
					if temp.skillKey and temp.skillKey["CN"] == 1 then
						hasCN = true
						do break end
					end
				end
				for k, v in pairs(allData) do
					local temp = self.bsUtils:formatMechaReportData(v)
					if temp.bPos == self.bsUtils.mechaPos then
						isAttackMecha = true
						do break end
					end
				end
				self:addWeaponEff_m3(endFunc, nil, nil, nil, hasCN, nil, isAttackMecha)
			else
				local attackData = self.bsUtils:formatMechaReportData(allData[1])
				local target = self.bsUtils:getMechaAttackTarget(self.area, attackData.bPos)
				if attackData.aPos == self.bsUtils.mechaPos and target then
					local hasCN
					if attackData.skillKey and attackData.skillKey["CN"] == 1 then
						hasCN = true
					end
					self:addWeaponEff_m3(endFunc, true, target, attackData, hasCN)
				end
			end
		end

	else -- 协同攻击
		local target = self.bsUtils:getBeAttackedMecha(self.area)
		local function endFunc()
			if params.callBack then
				self:showM3HitEff(target, params.callBack)
			end
		end
		-- endFunc()
		self:addWeaponEff_m3(endFunc, true, target, {bPos=self.bsUtils.mechaPos}, nil, true)
	end
end

function battleMecha:battleLogic(data,target,gotoCallBack,endFlag)

	if data.curBlood and G_isNull(self.hpLb) == false then
		self.hp = data.curBlood
		self.hpLb:setString(FormatNumber(data.curBlood))
	end
	-- 播放船被攻击动画
	local function fleetBeAttackedHandler()
		local btdata = data.hpLose.."-"..data.hpCur
        local paramTb = {isMecha=true}
        local skillStr = self:getExtraEffectForFleet(data)
        local attackerData, beAttackerData = nil, nil
        if skillStr ~= nil then
        	btdata = btdata .. "-0-0" .. skillStr
        	attackerData, beAttackerData, retData, asSkillInfo, extraHurtInfo,effectData8 = self.bs:checkAnimEffectByData(btdata)
        end
        -- print("#test# "..target.area.."方"..target.pos.."号船".."触发技能特效: ")
        -- G_dayin(beAttackerData) 
        target:beAttacked(0, 1, 23, btdata, true, beAttackerData, nil, nil, nil, data.bPos, nil, nil, nil, nil, nil, paramTb)

        if effectData8 ~= nil and effectData8 ~= "" then
            local strTb = Split(effectData8, "&")
            for k, v in pairs(strTb) do
                -- 如果触发护盾反伤，直接表现对应船掉血
                if string.sub(v, 1, 2) == "HD" then
                    local tb = Split(v, "HD_")
                    local tb2 = Split(tb[2] or {}, "_")

                    function splitsss(str, delimiter)
                        local result = {}
                        local pattern = "(.-)"..delimiter.."()"
                        local last_pos = 1
                        for part, pos in str:gmatch(pattern) do
                            table.insert(result, part)
                            last_pos = pos
                        end
                        -- 添加最后一个分隔符后的内容
                        table.insert(result, str:sub(last_pos))
                        return result
                    end

                    for k,v in pairs(tb2) do
                        local infoTb = splitsss(v, "%.")
                        local area = 3-target.area
                        local posIdx = tonumber(infoTb[1])
                        local attNum = tonumber(infoTb[2])
                        local hpNum = tonumber(infoTb[3])
                        local target = self.bsUtils:getMechaAttackTarget(area, posIdx)
                        if posIdx<7 then
                            target:beAttacked(0, target.tid, attNum, attNum.."-"..hpNum, true, nil, nil, nil, nil, target.pos, nil, nil, nil, nil, nil, {})
                        elseif posIdx==7 then
                            local data = {hpLose=attNum, hpCur=hpNum}
                            if target and target:checkCanBattle() then
                                target:beAttacked(data,0.1)
                            end
                        end
                    end
                elseif string.sub(v, 1, 2) == "ms" then
                    local area = target.area
                    local posIdx = target.pos
                    local target = self.bsUtils:getMechaAttackTarget(area, posIdx)
                    if posIdx<7 then
                        target:animationCtrlByType("ms")
                    elseif posIdx==7 then
                        target:showExtraAttackAction("ms")
                    end
                else
                    table.insert(attackerData, v)
                end
            end
        end
	end

	-- 机甲弹道动画播放结束
    local function attackCallBack()
    	-- 目标是对方机甲,攻击动画结束再播掉血动画
    	if data.bPos == self.bsUtils.mechaPos then
    		target:beAttacked(data,0)
    	end
        if endFlag == true then
        	gotoCallBack()
        end
	end
	-- 目标是对方战舰, 先播掉血动画
	if data.bPos ~= self.bsUtils.mechaPos then
		-- 如果有MA，则不显示弹道, 并且延迟播放船受击动画
		if data.skillKey and data.skillKey["MA"] == 1 then
			local delayT = CCDelayTime:create(1.7/self.bs.warSpeed)
			local function delayPlayHandler()
				fleetBeAttackedHandler()
				if endFlag == true then
		        	gotoCallBack()
		        end
			end
			local delayFunc = CCCallFunc:create(delayPlayHandler)
			self.container:runAction(CCSequence:createWithTwoActions(delayT,delayFunc))
			do return end
		else
	        fleetBeAttackedHandler()
		end
	end
	-- 播放机甲弹道动画
	if self.mechaId == "m1" then
		-- 打机甲
		if data.bPos == self.bsUtils.mechaPos then
			self:playShellToMecha_m1(attackCallBack)
		else
			self:playShellToFleet_m1(target,attackCallBack)
		end
	elseif self.mechaId == "m2" then
		self:playShellToTarget_m2(target,attackCallBack)
	elseif self.mechaId == "m3" then
		self:showM3HitEff(target, attackCallBack)
	elseif self.mechaId == "m4" then
		self:playShellToTarget_m4(target,attackCallBack)
	elseif self.mechaId == "m5" then
		self:playShellToTarget_m5(target,attackCallBack)
	elseif self.mechaId == "m6" then
		self:playShellToTarget_m6(target,attackCallBack)
	end
end

-- 打船 m1的弹道
function battleMecha:playShellToFleet_m1(target,callBack)

	if G_isNull(self.container) == true then
		do return end
	end

	local function addOneShell(paramCallBack)

		local anchorCcp = self.area == 1 and ccp(0.939,0.5) or ccp(0.061,0.5)
		local pos1 = self.area == 1 and ccp(78,172) or ccp(100,187)
		local pos2 = self.area == 1 and ccp(146,145) or ccp(155,159)

		local shellSp1 = G_addSp(self.container, pos1, "mecha_battle_m1_shell1_1.png", {noTouch=true, anchorCcp=anchorCcp, childNum=11})
		local shellSp2 = G_addSp(self.container, pos2, "mecha_battle_m1_shell1_1.png", {noTouch=true, anchorCcp=anchorCcp, childNum=11})
		G_setBlendFunc(shellSp1, GL_SRC_ALPHA, GL_ONE)
		G_setBlendFunc(shellSp2, GL_SRC_ALPHA, GL_ONE)

		local startPos1 = ccp(G_getPx(self.container)+pos1.x, G_getPy(self.container)+pos1.y)
		local startPos2 = ccp(G_getPx(self.container)+pos2.x, G_getPy(self.container)+pos2.y)
		local aimPos = target:getAimPos()
		local endPos1 = ccp(aimPos.x-25, aimPos.y+10)
		local endPos2 = ccp(aimPos.x+25, aimPos.y-10)

		startPos1 = self.container:convertToWorldSpace(ccp(pos1.x,pos1.y))
		startPos2 = self.container:convertToWorldSpace(ccp(pos2.x,pos2.y))
		startPos1 = target.parent.tankLayer:convertToNodeSpace(ccp(startPos1.x,startPos1.y))
		startPos2 = target.parent.tankLayer:convertToNodeSpace(ccp(startPos2.x,startPos2.y))

		local long1 = ((math.abs(endPos1.y - startPos1.y)) ^ 2 + (math.abs(endPos1.x - startPos1.x)) ^ 2) ^ (1 / 2)
		local long2 = ((math.abs(endPos2.y - startPos2.y)) ^ 2 + (math.abs(endPos2.x - startPos2.x)) ^ 2) ^ (1 / 2)
		local scaleX1 = long1/525
		local scaleX2 = long2/525
		shellSp1:setScaleX(scaleX1)
		shellSp2:setScaleX(scaleX2)

		local rotation1 = self:getShellRotation(startPos1, endPos1)
		local rotation2 = self:getShellRotation(startPos2, endPos2)
		shellSp1:setRotation(rotation1)
		shellSp2:setRotation(rotation2)

		local posX = self.area == 1 and 15 or (G_getW(shellSp2)-15)
		-- 机甲被攻击身上爆炸特效
		local hitSp1 = G_addSp(shellSp1, ccp(posX,G_getH(shellSp1)/2), "mecha_battle_m1_hit1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
		hitSp1:setOpacity(0)
		hitSp1:setScaleX(1/scaleX1)
		local hitSp2 = G_addSp(shellSp2, ccp(posX,G_getH(shellSp2)/2), "mecha_battle_m1_hit1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
		hitSp2:setOpacity(0)
		hitSp2:setScaleX(1/scaleX2)

		if self.area == 2 then
			shellSp1:setFlipX(true)
			shellSp2:setFlipX(true)
		end

		local time = 0.033/self.bs.warSpeed
		local action1 = G_getImageSequenceAnimate("mecha_battle_m1_shell1_", 1, 21, time, false)
		local action2 = G_getImageSequenceAnimate("mecha_battle_m1_shell1_", 1, 21, time, false)
		local function runCallBack()
			if paramCallBack then
				paramCallBack()
			end
		end
		local endFunc1 = CCCallFunc:create(runCallBack)
		shellSp1:runAction(G_getActionSequence({action1,CCFadeOut:create(0.01/self.bs.warSpeed)}))
		shellSp2:runAction(G_getActionSequence({action2,CCFadeOut:create(0.01/self.bs.warSpeed),endFunc1}))

		local function showHitEffect()
			if G_isNull(hitSp1) == false and G_isNull(hitSp2) == false then
				-- 先播放爆炸特效
				local action3 = G_getImageSequenceAnimate("mecha_battle_m1_hit", 1, 21, time, false)
				local action4 = G_getImageSequenceAnimate("mecha_battle_m1_hit", 1, 21, time, false)
				local function callBackEnd()
					-- 移除弹道
					if G_isNull(shellSp1) == false then
						shellSp1:removeFromParentAndCleanup(true)
					end
					if G_isNull(shellSp2) == false then
						shellSp2:removeFromParentAndCleanup(true)
					end
				end
				local endFunc = CCCallFunc:create(callBackEnd)
				hitSp1:runAction(G_getActionSequence({CCDelayTime:create(10*time),CCFadeIn:create(0.001),action3}))
				hitSp2:runAction(G_getActionSequence({CCDelayTime:create(10*time),CCFadeIn:create(0.001),action4,endFunc}))
			end
		end
		showHitEffect()
	end

	addOneShell(callBack)
end

-- 打机甲 m1的弹道
function battleMecha:playShellToMecha_m1(callBack)

	if G_isNull(self.container) == true then
		do return end
	end

	self.parent:reorderChild(self.container, 5)

	local anchorCcp = self.area == 1 and ccp(0.94,0.5) or ccp(0.06,0.5)
	local pos1 = self.area == 1 and ccp(90,162) or ccp(116,181)
	local pos2 = self.area == 1 and ccp(108,151) or ccp(134,172)
	
    -- 攻击机甲
	local shellSp1 = G_addSp(self.container, pos1, "mecha_battle_m1_shell2_1.png", {noTouch=true, anchorCcp=anchorCcp, childNum=11})
	local shellSp2 = G_addSp(self.container, pos2, "mecha_battle_m1_shell2_1.png", {noTouch=true, anchorCcp=anchorCcp, childNum=11})
	if self.area == 1 then
		shellSp1:setFlipY(true)
		shellSp2:setFlipY(true)
		shellSp1:setRotation(3)
		shellSp2:setRotation(3)
	else
		shellSp1:setFlipX(true)
		shellSp2:setFlipX(true)
		shellSp1:setRotation(10)
		shellSp2:setRotation(10)
	end

	local posX = self.area == 1 and 0 or G_getW(shellSp2)
	-- 机甲被攻击身上爆炸特效
	local hitSp1 = G_addSp(shellSp1, ccp(posX,G_getH(shellSp1)/2), "mecha_battle_m1_skillHit1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
	hitSp1:setVisible(false)
	local hitSp2 = G_addSp(shellSp2, ccp(posX,G_getH(shellSp2)/2), "mecha_battle_m1_skillHit1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
	hitSp2:setVisible(false)

	local time = 0.07/self.bs.warSpeed
	local action1 = G_getImageSequenceAnimate("mecha_battle_m1_shell2_", 1, 6, time, false)
	local action2 = G_getImageSequenceAnimate("mecha_battle_m1_shell2_", 1, 6, time, false)

	local function callBackEnd1()
		if G_isNull(hitSp1) == false and G_isNull(hitSp2) == false then
			-- 先播放爆炸特效
			local action3 = G_getImageSequenceAnimate("mecha_battle_m1_skillHit", 1, 8, time, false)
			local action4 = G_getImageSequenceAnimate("mecha_battle_m1_skillHit", 1, 8, time, false)
			local function callBackEnd()
				self.parent:reorderChild(self.container, 4)
				-- 移除弹道
				if G_isNull(shellSp1) == false then
					shellSp1:removeFromParentAndCleanup(true)
				end
				if G_isNull(shellSp2) == false then
					shellSp2:removeFromParentAndCleanup(true)
				end
				
			end
			hitSp1:setVisible(true)
			hitSp2:setVisible(true)
			local endFunc = CCCallFunc:create(callBackEnd)
			local function runCallBack()
				if callBack then
					callBack()
				end
			end
			local runFunc = CCCallFunc:create(runCallBack)
			hitSp1:runAction(G_getActionSequence({runFunc,action3}))
			hitSp2:runAction(G_getActionSequence({action4,endFunc}))
		end
	end
	shellSp1:runAction(G_getActionSequence({action1,CCFadeOut:create(0.01/self.bs.warSpeed)}))
	local endFunc1 = CCCallFunc:create(callBackEnd1)
	shellSp2:runAction(G_getActionSequence({action2,endFunc1,CCFadeOut:create(0.01/self.bs.warSpeed)}))
end

-- 打目标 m2的弹道（机甲和船弹道一样）
function battleMecha:playShellToTarget_m2(target,callBack)
	if G_isNull(self.container) == true then
		do return end
	end

	self.parent:reorderChild(self.container, 5)

	local anchorCcp = self.area == 1 and ccp(0.95,0.5) or ccp(0.05,0.5) 
	local pos1
	if self.area == 1 then
		pos1 = ccp(70, 90)
	else
		pos1 = ccp(170, 160)
	end
	local startPos1 = ccp(pos1.x, pos1.y)
	local aimPos = target:getAimPos()
	local endPos1 = ccp(aimPos.x, aimPos.y)

	startPos1 = self.container:convertToWorldSpace(ccp(pos1.x,pos1.y))
	if target.mechaId ~= nil then
		startPos1 = target.parent:convertToNodeSpace(ccp(startPos1.x,startPos1.y))
	else
		startPos1 = target.parent.tankLayer:convertToNodeSpace(ccp(startPos1.x,startPos1.y))
	end

	local long1 = ((math.abs(endPos1.y - startPos1.y)) ^ 2 + (math.abs(endPos1.x - startPos1.x)) ^ 2) ^ (1 / 2)
	local rotation1 = self:getShellRotation(startPos1, endPos1)
	
    -- 攻击机甲
	local shellSp1 = G_addSp(self.container, pos1, "mecha_battle_m2_shell1_1.png", {noTouch=true, anchorCcp=anchorCcp, childNum=11})
	G_setBlendFunc(shellSp1, GL_SRC_ALPHA, GL_ONE)
	if self.area == 2 then
		shellSp1:setFlipX(true)
	end
	local scaleX1 = long1/240
	shellSp1:setScaleX(scaleX1)
	shellSp1:setRotation(rotation1)

	local posX = self.area == 1 and 25 or G_getW(shellSp1)-25
	-- 机甲被攻击身上爆炸特效
	local hitSp1 = G_addSp(shellSp1, ccp(posX,G_getH(shellSp1)/2), "mecha_battle_m2_hit1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
	G_setBlendFunc(hitSp1, GL_SRC_ALPHA, GL_ONE)
	hitSp1:setOpacity(0)
	hitSp1:setScaleX(1/scaleX1)

	local time = 0.033/self.bs.warSpeed
	local acFrame = G_getImageSequenceAnimate("mecha_battle_m2_shell1_", 1, 27, time, false)
	shellSp1:runAction(acFrame)

	local function callBackEnd1()
		if G_isNull(self.parent) == false and G_isNull(self.container) == false then
			self.parent:reorderChild(self.container, 4)
		end
		-- 移除弹道
		if G_isNull(shellSp1) == false then
			shellSp1:removeFromParentAndCleanup(true)
		end
		if callBack then
			callBack()
		end
	end
	local endFunc1 = CCCallFunc:create(callBackEnd1)
	shellSp1:runAction(G_getActionSequence({acFrame,endFunc1,CCFadeOut:create(0.01/self.bs.warSpeed)}))
	
	-- 播放爆炸特效
	local hitAction = G_getImageSequenceAnimate("mecha_battle_m2_hit", 1, 8, 0.1/self.bs.warSpeed, false)
	hitSp1:runAction(G_getActionSequence({CCDelayTime:create(time*15),CCFadeIn:create(0.001),hitAction}))
end

-- 机甲3 攻击命中的效果
function battleMecha:showM3HitEff(target,callBack)
	if G_isNull(self.container) == true then
		do return end
	end

	if target.mechaId ~= nil or true then		
		G_addOneEff(target.container, getCenterPoint(target.container), 8, "mecha_battle_m3_hit", {startIdx=1,isOne=true,blendInfo={GL_SRC_ALPHA, GL_ONE},anchorCcp=ccp(0.5,0.5),delay=0.1/self.bs.warSpeed,childNum=11,callBack=callBack})
	end
end

-- 打目标 m4的弹道（机甲和船弹道一样）
function battleMecha:playShellToTarget_m4(target,callBack)
	if G_isNull(self.container) == true then
		do return end
	end

	self.parent:reorderChild(self.container, 5)

	local pos1 = ccp(45,145)
	if self.area == 2 then -- 左侧枪口局部坐标
		pos1 = ccp(275, 250)
	end
	local startPos1 = ccp(pos1.x, pos1.y)
	local aimPos = target:getAimPos()
	local endPos1 = ccp(aimPos.x, aimPos.y)

	startPos1 = self.container:convertToWorldSpace(ccp(pos1.x,pos1.y))
	if target.mechaId ~= nil then
		startPos1 = target.parent:convertToNodeSpace(ccp(startPos1.x,startPos1.y))
	else
		startPos1 = target.parent.tankLayer:convertToNodeSpace(ccp(startPos1.x,startPos1.y))
	end

	local long1 = ((math.abs(endPos1.y - startPos1.y)) ^ 2 + (math.abs(endPos1.x - startPos1.x)) ^ 2) ^ (1 / 2)
	local rotation1 = self:getShellRotation(startPos1, endPos1)
	
	local shellPicIdx = long1 > 440 and 2 or 1
	local shellRealLength = shellPicIdx == 1 and 340 or 540
	local anchorCcp = shellPicIdx == 1 and ccp(0.875,0.5) or ccp(0.95,0.5)
	if self.area == 2 then -- 左侧 弹道锚点
		anchorCcp = shellPicIdx == 1 and ccp(0.125,0.5) or ccp(0.05,0.5)
	end
    -- 攻击机甲
	local shellSp1 = G_addSp(self.container, pos1, "mecha_battle_m4_shell"..shellPicIdx.."_1.png", {noTouch=true, anchorCcp=anchorCcp, childNum=11})
	G_setBlendFunc(shellSp1, GL_SRC_ALPHA, GL_ONE)
	if self.area == 2 then -- 左侧弹道翻转图片
		shellSp1:setFlipX(true)
	end
	local scaleX1 = long1/shellRealLength
	shellSp1:setScaleX(scaleX1)
	shellSp1:setRotation(rotation1)

	local posX = shellPicIdx == 1 and 20 or 35
	if self.area == 2 then -- 右侧 爆炸特效加在弹道末端
		posX = G_getW(shellSp1) - posX
	end
	-- 机甲被攻击身上爆炸特效
	local hitSp1 = G_addSp(shellSp1, ccp(posX,G_getH(shellSp1)/2), "mecha_battle_m4_hit1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
	G_setBlendFunc(hitSp1, GL_SRC_ALPHA, GL_ONE)
	hitSp1:setOpacity(0)
	hitSp1:setScaleX(1/scaleX1)

	local time = 0.07/self.bs.warSpeed
	local acFrame = G_getImageSequenceAnimate("mecha_battle_m4_shell"..shellPicIdx.."_", 1, 7, time, false)
	shellSp1:runAction(acFrame)

	local function callBackEnd1()
		if G_isNull(self.parent) == false and G_isNull(self.container) == false then
			self.parent:reorderChild(self.container, 4)
		end
		-- 移除弹道
		if G_isNull(shellSp1) == false then
			shellSp1:removeFromParentAndCleanup(true)
		end
		if callBack then
			callBack()
		end
	end
	local endFunc1 = CCCallFunc:create(callBackEnd1)
	shellSp1:runAction(G_getActionSequence({acFrame,endFunc1,CCFadeOut:create(0.1/0.5)}))
	
	-- 播放爆炸特效
	local hitAction = G_getImageSequenceAnimate("mecha_battle_m4_hit", 1, 10, 0.1/self.bs.warSpeed, false)
	hitSp1:runAction(G_getActionSequence({CCDelayTime:create(time*5),CCFadeIn:create(0.001),hitAction}))
end

-- 打目标 m5的弹道 机甲打机甲
function battleMecha:playShellToTargetJJ_m5(target,callBack)
	if G_isNull(self.container) == true then
		do return end
	end

	self.parent:reorderChild(self.container, 5)
	local attEffSp = G_addOneEff(self.container, ccp(G_getW(self.container)*0.5+(self.area==1 and -300 or 300), G_getH(self.container)*0.5+(self.area==1 and -50 or 50)), 5, "mecha_battle_m5_shell2_", {delay = 0.1/self.bs.warSpeed, isblend=false, isOne=true, callBack=function()
			if G_isNull(target.parent) == false then
				G_addOneEff(target.parent, ccp(target:getAimPos().x, target:getAimPos().y+50), 10, "mecha_battle_m5_fire", {delay = 0.1/self.bs.warSpeed, isblend=false, childNum=10, isOne=true, callBack=function()
						
				end})
			end
			if callBack then
				callBack()
			end
	end})
	if self.area==1 then
		attEffSp:setFlipX(true)
		attEffSp:setFlipY(true)
	end
end

-- 打目标 m5的弹道 机甲打船
function battleMecha:playShellToTarget_m5(target,callBack)
	if G_isNull(self.container) == true then
		do return end
	end

	self.parent:reorderChild(self.container, 5)

	local startPos1 = ccp(525,G_SH-(1136-580))
	if self.area == 2 then -- 左侧枪口局部坐标
		startPos1 = ccp(100, G_SH-(1136-610))
	end
	local addX = -100
	local addY = 0
	startPos1.x = startPos1.x + addX
	startPos1.y = startPos1.y + addY
	local endPos1 = ccp(target:getAimPos().x, target:getAimPos().y)

	if G_isIphone5() == true then
        endPos1.y = endPos1.y - 50 + (G_SH-1136) + 50
    elseif G_isIphoneX() == true then
        endPos1.y = endPos1.y - 50 + (G_SH-1136)
    else
        endPos1.y = endPos1.y - 50
    end
    -- print("isPhonedfsdfgds....", G_isIphone5(), G_isIphoneX(), endPos1.y)

	endPos1.x = endPos1.x - 50
	local long1 = ((math.abs(endPos1.y - startPos1.y)) ^ 2 + (math.abs(endPos1.x - startPos1.x)) ^ 2) ^ (1 / 2)
	local rotation1 = self:getShellRotation(startPos1, endPos1)
	
	-- print("坐标：", startPos1.x, startPos1.y, endPos1.x, endPos1.y)
	-- print("moveBy:", endPos1.x-startPos1.x, endPos1.y-startPos1.y)
	-- print("rotation:", rotation1, self.container:getPositionX(), self.container:getPositionY())

	local shellSp1 = G_addSp(self.container, ccp(G_getW(self.container)*0.5+addX, G_getH(self.container)*0.5+addY), "mecha_battle_m5_shell1_1.png", {noTouch=true, anchorCcp=ccp(0,0), childNum=11, opacity=0})

	local attEffSp = G_addOneEff(shellSp1, G_getC(shellSp1), 8, "mecha_battle_m5_shell1_", {delay = 0.1/self.bs.warSpeed, isblend=false, isOne=true})
	attEffSp:setRotation(rotation1)

	local moveX = endPos1.x-startPos1.x
	local moveY = endPos1.y-startPos1.y
    local arr = CCArray:create()
    arr:addObject(CCDelayTime:create(0.3))
    arr:addObject(CCMoveTo:create(long1/900*0.5, ccp(moveX, moveY)))
    arr:addObject(CCCallFunc:create(function (...)
        G_addOneEff(shellSp1, G_getC(shellSp1), 10, "mecha_battle_m5_fire", {delay = 0.1/self.bs.warSpeed, isblend=false, childNum=10, isOne=true, callBack=function()
					if callBack then
					callBack()
				end	
		end})
    end))
    shellSp1:runAction(CCSequence:create(arr))
end

-- 播放m5印记效果
function battleMecha:playM5Skill(area, buffInfo, cbFun)
	if G_isNull(self.container) == true then
		do return end
	end
	-- 播放m5印记特效
	local len = 0
	local function showFun(idx)
		local v = buffInfo[idx]
		-- "B2-0-228-0-MA_1-72-1 4-36-3 5-36-3 6-36-3",
		-- v = "B2-0-228-0-MA_1-72-1_4-36-3_5-36-3_6-36-3"
		local tb = Split(v, "-MA_") --B2-0-228-0     1-72-1 4-36-3 5-36-3 6-36-3"
		local str1 = tb[1]
		local tb2 = Split(tb[2] or {}, "_")
        local infoTb = Split(str1, "-")
        local buffNum = infoTb[2]
        local hasML = string.find(v, "ML")
        if hasML then
        	hasML = Split(v, "-ML")[2]
        end
        -- G_dayin(tb2)
        -- G_dayin(infoTb)
        local addType = string.sub(infoTb[1], 1, 1)
        local posIndex = tonumber(string.sub(infoTb[1], 2))
        local attNum = infoTb[3]
        local leftHp = infoTb[4]

        -- print("3v.....", idx, area, addType, posIndex, attNum, leftHp)
        -- G_dayin(infoTb)
        -- A\B(给自己\给对方) 
        local area2 = 3 - area --服务器反着的
        if addType=="B" then
            area2 = 3 - area2
        end
		local target = self.bsUtils:getMechaAttackTarget(area2, posIndex)

		if G_isNull(self.container) == true then
			do return end
		end

		self.parent:reorderChild(self.container, 5)

		local startPos1 = ccp(525,G_SH-(1136-580))
		if area == 2 then -- 左侧枪口局部坐标
			startPos1 = ccp(100, G_SH-(1136-610))
		end
		local addX = -100
		local addY = 0
		startPos1.x = startPos1.x + addX
		startPos1.y = startPos1.y + addY
		local endPos1 = ccp(target:getAimPos().x, target:getAimPos().y)

		if G_isIphone5() == true then
	        endPos1.y = endPos1.y - 50 + (G_SH-1136) + 50
	    elseif G_isIphoneX() == true then
	        endPos1.y = endPos1.y - 50 + (G_SH-1136)
	    else
	        endPos1.y = endPos1.y - 50
	    end

		endPos1.x = endPos1.x - 50
		local long1 = ((math.abs(endPos1.y - startPos1.y)) ^ 2 + (math.abs(endPos1.x - startPos1.x)) ^ 2) ^ (1 / 2)
		local rotation1 = self:getShellRotation(startPos1, endPos1)
		
		local shellSp1 = G_addSp(self.container, ccp(G_getW(self.container)*0.5+addX, G_getH(self.container)*0.5+addY), "mecha_battle_m5_shell1_1.png", {noTouch=true, anchorCcp=ccp(0,0), childNum=11, opacity=0})

		local moveX = endPos1.x-startPos1.x+100
		local moveY = endPos1.y-startPos1.y
	 	local effTb = attNum and leftHp and {"mecha_battle_YJ", 15} or {"mecha_battle_YJ", 5}
		G_addOneEff(shellSp1, ccp(moveX, moveY), effTb[2], effTb[1], {delay = 0.1/self.bs.warSpeed, isblend=false, isOne=true, callBack=function()
			
		end})
		-- if cbFun then
 	-- 		len = len + 1
 	-- 		if len>=SizeOfTable(buffInfo) then
 	-- 			E_dealyFun(shellSp1, 1, function()
 	-- 				cbFun(posIndex, true, attNum, leftHp)
 	-- 			end)
 	-- 		else
				cbFun(posIndex, false, attNum, leftHp, tb2, buffNum, target, hasML)
		-- 	end
		-- end
	end
	for i=1,SizeOfTable(buffInfo)+1 do
		if i>SizeOfTable(buffInfo) then
			E_dealyFun(self.container, i+1, function() cbFun(nil,true) end)
			return
		else
			E_dealyFun(self.container, i-1, function() showFun(i) end)
		end
	end
end

-- 打目标 m6的弹道
function battleMecha:playShellToTarget_m6(target,callBack)
	if G_isNull(self.container) == true then
		do return end
	end
	self.parent:reorderChild(self.container, 5)

	local pos1 = ccp(-50,100)
	if self.area == 2 then -- 左侧枪口局部坐标
		pos1 = ccp(220, 180)
	end
	local startPos1 = ccp(pos1.x, pos1.y)
	local aimPos = target:getAimPos()
	local endPos1 = ccp(aimPos.x, aimPos.y)

	-- pos,
    -- area, -- 1=右上角 2=左下角
	local tb_960 = {
		{
			{lineType=2, scale=0.1, rotation=130, anr=ccp(0.875, 0.5)},
			{lineType=2, scale=0.5, rotation=170, anr=ccp(0.875, 0.5)},
			{lineType=2, scale=0.75, rotation=200, anr=ccp(0.875, 0.5)},
			{lineType=1, scale=0.6, rotation=120, anr=ccp(0.95, 0.5)},
			{lineType=1, scale=0.85, rotation=150, anr=ccp(0.95, 0.5)},
			{lineType=1, scale=0.95, rotation=175, anr=ccp(0.95, 0.5)},
			{lineType=2, scale=0.95, rotation=200, anr=ccp(0.95, 0.5)},
		},
		{
			{lineType=2, scale=0.5, rotation=-15, anr=ccp(0.875, 0.5)},
			{lineType=2, scale=0.5, rotation=-60, anr=ccp(0.875, 0.5)},
			{lineType=2, scale=0.4, rotation=-90, anr=ccp(0.875, 0.5)},
			{lineType=1, scale=0.6, rotation=-35, anr=ccp(0.95, 0.5)},
			{lineType=1, scale=0.75, rotation=-60, anr=ccp(0.95, 0.5)},
			{lineType=2, scale=0.6, rotation=-80, anr=ccp(0.95, 0.5)},
			{lineType=2, scale=0.65, rotation=15, anr=ccp(0.95, 0.5)},
		},
	}

	local tb_1136 = {
		{
			{lineType=2, scale=0.2, rotation=110, anr=ccp(0.875, 0.5)},
			{lineType=2, scale=0.6, rotation=150, anr=ccp(0.875, 0.5)},
			{lineType=2, scale=0.75, rotation=200, anr=ccp(0.875, 0.5)},
			{lineType=1, scale=0.7, rotation=120, anr=ccp(0.95, 0.5)},
			{lineType=1, scale=1, rotation=135, anr=ccp(0.95, 0.5)},
			{lineType=1, scale=0.9, rotation=160, anr=ccp(0.95, 0.5)},
			{lineType=2, scale=0.9, rotation=200, anr=ccp(0.95, 0.5)},
		},
		{
			{lineType=2, scale=0.5, rotation=-15, anr=ccp(0.875, 0.5)},
			{lineType=2, scale=0.6, rotation=-60, anr=ccp(0.875, 0.5)},
			{lineType=2, scale=0.4, rotation=-90, anr=ccp(0.875, 0.5)},
			{lineType=1, scale=0.72, rotation=-50, anr=ccp(0.95, 0.5)},
			{lineType=1, scale=0.85, rotation=-65, anr=ccp(0.95, 0.5)},
			{lineType=2, scale=0.75, rotation=-80, anr=ccp(0.95, 0.5)},
			{lineType=2, scale=0.66, rotation=5, anr=ccp(0.95, 0.5)},
		},
	}

	local tb_1250 = {
		{
			{lineType=2, scale=0.25, rotation=110, anr=ccp(0.875, 0.5)},
			{lineType=2, scale=0.6, rotation=150, anr=ccp(0.875, 0.5)},
			{lineType=2, scale=0.8, rotation=180, anr=ccp(0.875, 0.5)},
			{lineType=1, scale=0.76, rotation=120, anr=ccp(0.95, 0.5)},
			{lineType=1, scale=1.15, rotation=135, anr=ccp(0.95, 0.5)},
			{lineType=1, scale=1, rotation=160, anr=ccp(0.95, 0.5)},
			{lineType=2, scale=0.95, rotation=200, anr=ccp(0.95, 0.5)},
		},
		{
			{lineType=2, scale=0.5, rotation=-25, anr=ccp(0.875, 0.5)},
			{lineType=2, scale=0.62, rotation=-65, anr=ccp(0.875, 0.5)},
			{lineType=2, scale=0.5, rotation=-90, anr=ccp(0.875, 0.5)},
			{lineType=1, scale=0.76, rotation=-50, anr=ccp(0.95, 0.5)},
			{lineType=1, scale=1, rotation=-65, anr=ccp(0.95, 0.5)},
			{lineType=2, scale=0.8, rotation=-85, anr=ccp(0.95, 0.5)},
			{lineType=2, scale=0.60, rotation=10, anr=ccp(0.95, 0.5)},
		},
	}
	local tb = tb_1136
	if G_SH==960 then
		tb = tb_960
	elseif G_SH==1250 then
		tb = tb_1250
	end
	local cfg = tb[target.area][target.pos or 7]
    -- 攻击机甲
	local shellSp1 = G_addSp(self.container, pos1, "mecha_battle_m6_shell"..cfg.lineType.."_1.png", {noTouch=true, anchorCcp=cfg.anr, childNum=11})
	G_setBlendFunc(shellSp1, GL_SRC_ALPHA, GL_ONE)
	shellSp1:setScaleX(cfg.scale)
	shellSp1:setRotation(cfg.rotation)

	-- 机甲被攻击身上爆炸特效
	local hitSp1 = G_addSp(shellSp1, ccp(0, G_getH(shellSp1)*0.5), "mecha_battle_m6_boom1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
	G_setBlendFunc(hitSp1, GL_SRC_ALPHA, GL_ONE)
	hitSp1:setScaleX(1/cfg.scale)
	hitSp1:setOpacity(0)

	G_addOneEff(self.container, pos1, 10, "mecha_battle_m6_fire", {delay = 0.1/self.bs.warSpeed, isblend=false, childNum=10, isOne=true})

	local time = 0.1/self.bs.warSpeed
	local acFrame = G_getImageSequenceAnimate("mecha_battle_m6_shell"..self.area.."_", 1, 10, time, false)
	shellSp1:runAction(acFrame)

	local function callBackEnd1()
		if G_isNull(self.parent) == false and G_isNull(self.container) == false then
			self.parent:reorderChild(self.container, 4)
		end
		-- 移除弹道
		if G_isNull(shellSp1) == false then
			shellSp1:removeFromParentAndCleanup(true)
		end
		if callBack then
			callBack()
		end
	end
	local endFunc1 = CCCallFunc:create(callBackEnd1)
	shellSp1:runAction(G_getActionSequence({acFrame,endFunc1,CCFadeOut:create(0.1/0.5)}))
	
	-- 播放爆炸特效
	local hitAction = G_getImageSequenceAnimate("mecha_battle_m6_boom", 1, 9, 0.1/self.bs.warSpeed, false)
	hitSp1:runAction(G_getActionSequence({CCDelayTime:create(time*4),CCFadeIn:create(0.001),hitAction}))
end

-- 被攻击
function battleMecha:beAttacked(data,delayTime1)
	-- 机甲m6的护盾被打消失，抵消伤害
	-- if tolua.cast(self.container:getChildByTag(self.mechaEffectTag.EFFECT_BUFF_M6_hd), "CCSprite") then
	-- 	if self.m6hdNum and self.m6hdNum>0 then
	-- 		data.hpLose = math.max(0, data.hpLose - self.m6hdNum)
	-- 		self.m6hdNum = nil
	-- 	end
		-- self:removeEffM(self.mechaEffectTag.EFFECT_BUFF_M6_hd)
	-- end
	self:checkBeAttackedExtraEffect(data)
	self:showHpChangeAction(data,delayTime1)
end

function battleMecha:getHpFontPath()
	local id = 0
	local attackMecha = self.bsUtils:getBeAttackedMecha(self.area)
	if attackMecha then
		local cfg = mechaVoApi:getCfg("mechaBase")[attackMecha.mechaId]
		id = cfg.spType
	end
	return "public/mecha/font/mecha_number_"..id..".fnt"
end

function battleMecha:showHpChangeAction(data,delayTime1)
	local xDiff = 40
	if self.mechaId == "m4" then
		xDiff = 80
	end
	local px = self.width*(self.area%2)+math.pow(-1,self.area)*xDiff
	local staPoint = ccp(px,self.height/2)
	local hpSubLb = GetBMLabel(-data.hpLose, self:getHpFontPath(), 20)
	hpSubLb:setAnchorPoint(ccp(self.area%2,0.5))
	hpSubLb:setPosition(staPoint)
	self.container:addChild(hpSubLb,16)

	local function subMvEnd()
        hpSubLb:removeFromParentAndCleanup(true)
        hpSubLb = nil
    end
    if delayTime1 == nil then
    	delayTime1 = 0
    end
    local delay1 = CCDelayTime:create(delayTime1/self.bs.warSpeed)
    local subMvTo = CCMoveTo:create(0.2 / self.bs.warSpeed, ccp(staPoint.x, staPoint.y+50))
    local delayTime = CCDelayTime:create(0.3 / self.bs.warSpeed)
    local subMvTo2 = CCMoveTo:create(0.4 / self.bs.warSpeed, ccp(staPoint.x, staPoint.y+180))
    local subfunc = CCCallFuncN:create(subMvEnd)
    local fadeOut = CCFadeTo:create(0.4 / self.bs.warSpeed, 0)
    local fadeArr = CCArray:create()
    fadeArr:addObject(subMvTo2)
    fadeArr:addObject(fadeOut)
    local spawn = CCSpawn:create(fadeArr)
    local acArr = CCArray:create()
    acArr:addObject(subMvTo)
    -- -- 暴击
    -- if bj == true then
    --     local wzScaleTo = CCScaleTo:create(0.2 / self.warSpeed, 2)
    --     local wzScaleBack = CCScaleTo:create(0.2 / self.warSpeed, 1.3)
    --     acArr:addObject(wzScaleTo)
    --     acArr:addObject(wzScaleBack)
    -- end
    acArr:addObject(delayTime)
    acArr:addObject(spawn)
    acArr:addObject(subfunc)
    local subseq = CCSequence:create(acArr)
    hpSubLb:runAction(subseq)

    if self.hp > data.hpCur then
		self.hp = data.hpCur
	end
	if G_isNull(self.hpLb) == false then
		self.hpLb:setString(FormatNumber(self.hp))
	end

	-- 刷新储能数据
	if data.energyInfo and self.energyLb then -- 被打之后能量值的刷新
		local addEnergy = Split(data.energyInfo, "|")[2]
		self.curEnergy = self.curEnergy + addEnergy
		self:refreshEnergyLb()
	end

	if self.hp < 1 then
    	self:toDie()
    end
end

-- 是否还能战斗
function battleMecha:checkCanBattle()
	if self.status == 1 then
		return true
	end
	return false
end

function battleMecha:getShellRotation(startPos, endPos)
	local radians = math.atan2(math.abs(endPos.y - startPos.y), (math.abs(endPos.x - startPos.x)))
    local angle = radians * (180 / 3.1415)
    local bRet = -angle
    if startPos.y > endPos.y then
    	bRet = -bRet
    end
    if startPos.x > endPos.x then
    	bRet = -bRet
    end
    return bRet
end

-- 我方有机甲，对方没有机甲，则对方的协同攻击采用导弹轰炸
function battleMecha:beAttackedByDaoDan(params)
	if G_isNull(self.container) == true then
		do return end
	end

	PlayEffect(audioCfg.battle_mecha_daodan)
	
	local posTb = {ccp(self.width/2, self.height/2+math.random(20,40)), ccp(self.width/2-math.random(10,30), self.height/2), ccp(self.width/2+math.random(10,30), self.height/2-math.random(20,40))}
	local function showBomb1()
		G_addOneEff(self.container, posTb[1], 8, "mecha_battle_daodan_hit", {isOne=true,isblend=false,anchorCcp=ccp(0.5,0.5),delay=0.1/self.bs.warSpeed,childNum=11})
	end
	local function showBomb2()
		G_addOneEff(self.container, posTb[2], 8, "mecha_battle_daodan_hit", {isOne=true,isblend=false,anchorCcp=ccp(0.5,0.5),delay=0.1/self.bs.warSpeed,childNum=11})
	end
	local function showBomb3()
		G_addOneEff(self.container, posTb[3], 8, "mecha_battle_daodan_hit", {isOne=true,isblend=false,anchorCcp=ccp(0.5,0.5),delay=0.1/self.bs.warSpeed,childNum=11})
		if params.callBack then
			params.callBack()
		end
	end
	G_addOneEff(self.container, posTb[1], 6, "mecha_battle_daodan", {isOne=true,delayTime1=0,callBack=showBomb1,isblend=false,rotation=-90,anchorCcp=ccp(0,0.5),delay=0.1/self.bs.warSpeed,childNum=19})
	G_addOneEff(self.container, posTb[2], 6, "mecha_battle_daodan", {isOne=true,delayTime1=0.05/self.bs.warSpeed,callBack=showBomb2,isblend=false,rotation=-90,anchorCcp=ccp(0,0.5),delay=0.1/self.bs.warSpeed,childNum=19})
	G_addOneEff(self.container, posTb[3], 6, "mecha_battle_daodan", {isOne=true,delayTime1=0.1/self.bs.warSpeed,callBack=showBomb3,isblend=false,rotation=-90,anchorCcp=ccp(0,0.5),delay=0.1/self.bs.warSpeed,childNum=19})
end

function battleMecha:toDie()
	if G_isNull(self.container) == true then
		do return end
	end
	self.status = 10
	G_addOneEff(self.container, ccp(self.width/2,self.height/2), 22, "newDestory1_", {isOne=true,isblend=false,anchorCcp=ccp(0.5,0.5),delay=0.08/self.bs.warSpeed,childNum=11})
	if G_isNull(self.sp) == false then
		self.sp:runAction(CCFadeOut:create(0.5/self.bs.warSpeed))
	end
	if G_isNull(self.waveSp) == false then
		self.waveSp:runAction(CCFadeOut:create(0.5/self.bs.warSpeed))
	end
	if G_isNull(self.hpBgSp) == false then
		self.hpBgSp:runAction(CCFadeOut:create(0.5/self.bs.warSpeed))
	end
	if G_isNull(self.hpLb) == false then
		self.hpLb:runAction(CCFadeOut:create(0.5/self.bs.warSpeed))
	end
	if G_isNull(self.energyLb) == false then
		self.energyLb:runAction(CCFadeOut:create(0.5/self.bs.warSpeed))
	end

	if self.mechaId == "m3" then
		for tag = 301, 303, 1 do
			local weaponSp = self.container:getChildByTag(tag)
			if G_isNull(weaponSp) == false then
				weaponSp:runAction(CCFadeOut:create(0.5/self.bs.warSpeed))
			end
		end
	end

	if G_isNull(self.energyBar) == false then
		self.energyBar:runAction(CCFadeOut:create(0.5/self.bs.warSpeed))
	end
	
	if G_isNull(self.energyBarBg) == false then
		self.energyBarBg:runAction(CCFadeOut:create(0.5/self.bs.warSpeed))
	end

	-- 机甲身上的动画
	local effSp = self.sp:getChildByTag(1111) -- 飘带
	if G_isNull(effSp) == false then
		effSp:runAction(CCFadeOut:create(0.5/self.bs.warSpeed))
	end
	local shadowSp = self.sp:getChildByTag(2222) -- 影子
	if G_isNull(shadowSp) == false then
		shadowSp:runAction(CCFadeOut:create(0.5/self.bs.warSpeed))
	end
	
	-- 死了移除掉麻痹效果
	self:removePalsyEffectToMecha()
	self:removeEffM(self.mechaEffectTag.EFFECT_BUFF_M5)
	self:removeEffM(self.mechaEffectTag.EFFECT_BUFF_M6)
	self:removeEffM(self.mechaEffectTag.EFFECT_BUFF_M6b)
	self:removeEffM(self.mechaEffectTag.EFFECT_BUFF_M6_mb)
	self:removeEffM(self.mechaEffectTag.EFFECT_BUFF_M6_ss)
	self:removeEffM(self.mechaEffectTag.EFFECT_BUFF_M6_hd)
	self:removeEffM(self.mechaEffectTag.EFFECT_BUFF_M6_hdsl)
	self:removeEffM(self.mechaEffectTag.EFFECT_ML)
	self.MLHHNum = 0

end

function battleMecha:getAimPos()
    return self.mechaPosCfg[self.area]
end

function battleMecha:playAttackAudio(params)
	if self.mechaId == "m1" then
		if params.mechaAttack == true then
			PlayEffect(audioCfg.battle_mecha_jiqiang)
			PlayEffect(audioCfg.battle_mecha_daodan)
		else
			PlayEffect(audioCfg.battle_mecha_daodan)
		end
	else
		PlayEffect(audioCfg.battle_mecha_jiguang)
	end
end

-- 给机甲套上麻痹效果 tag=1591
function battleMecha:addPalsyEffectToMecha()

	if G_isNull(self.container) == true then
		do return end
	end

	local tmp = tolua.cast(self.container:getChildByTag(self.mechaEffectTag.EFFECT_PALSY), "CCSprite")
	if tmp == nil then
		G_addOneEff(self.container, ccp(self.width * 0.5, self.height * 0.5), 10, "mecha_battle_MG_",{delayTime3=0.1/self.bs.warSpeed, startIdx=1, delay=0.1/self.bs.warSpeed, blendInfo={GL_SRC_ALPHA, GL_ONE}, childNum=20, tag=self.mechaEffectTag.EFFECT_PALSY})
	end
end

-- 移除机甲身上的麻痹效果
function battleMecha:removePalsyEffectToMecha()

	if G_isNull(self.container) == true then
		do return end
	end

	local tmp = tolua.cast(self.container:getChildByTag(self.mechaEffectTag.EFFECT_PALSY), "CCSprite")
	if tmp ~= nil then
		tmp:removeFromParentAndCleanup(true)
	end
end

-- 给机甲套上虚空效果
function battleMecha:addVoidEffectToMecha()
	if G_isNull(self.container) == true then
		do return end
	end

	local tmp = tolua.cast(self.container:getChildByTag(self.mechaEffectTag.EFFECT_PALSY), "CCSprite")
	if tmp == nil then
		G_addOneEff(self.container, ccp(self.width * 0.5, self.height * 0.5-20), 10, "mecha_battle_MI_",{delayTime3=0.1/self.bs.warSpeed, startIdx=1, delay=0.1/self.bs.warSpeed, blendInfo={GL_SRC_ALPHA, GL_ONE}, childNum=20, tag=self.mechaEffectTag.EFFECT_VOID})
	end
end

-- 移除机甲身上的虚空效果
function battleMecha:removeVoidEffectToMecha()
	if G_isNull(self.container) == true then
		do return end
	end

	local tmp = tolua.cast(self.container:getChildByTag(self.mechaEffectTag.EFFECT_VOID), "CCSprite")
	if tmp ~= nil then
		tmp:removeFromParentAndCleanup(true)
	end
end
