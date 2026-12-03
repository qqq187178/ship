-- 战机革新
require "luascript/script/config/gameconfig/planeNewSkillCfg"
planeZjgxVoApi={
    nsinfo={},--战机革新新增飞机技能{s1={lv=1,q=0,l=0,t=0,n=0,r={}},s2={等级,队列结束时间,使用时等级,使用时间,使用次数,振奋随机增加的属性},...}
    study={}, --研究值信息{v=0,t=0}{v值,t上次变化时间}
    studyList=nil, --研究队列

	------------ extend ------------
	-- s20AttNum=nil, -- 已经发起的死斗攻击的次数
	tinfo={}-- 死斗防守部队保存之后的阵型
}

function planeZjgxVoApi:clear()
	self.nsinfo={}
    self.study={}
    self.studyList=nil
	-- self.s20AttNum=nil
end

-- 开关开了没
function planeZjgxVoApi:checkSwitchOpen()
	return G_checkSwitchOpen("planeZjgxSwitch")
end

-- 初始化数据
function planeZjgxVoApi:initData(pData)
	if pData and pData.plane then
		local planeData=pData.plane
		if planeData and type(planeData)=="table" then
			if planeData.nsinfo then
				self.nsinfo=planeData.nsinfo
				self:initStudyList()
			end
			if planeData.study then
				self.study=planeData.study
			end
			-- if planeData.attNum then -- todo
			-- 	self.s20AttNum=attNum
			-- end
			if false then -- 之前设置的防守部队信息 todo
				local testTroops = { -- 测试
					troops={
						{"a10165", 484},
						{"a10165", 484},
						{"a10165", 484},
						{"a10165", 484},
						{"a10165", 484},
						{"a10165", 484}
					},
				}
				self:setDefenseTroopsInfo(testTroops)
			end
		end
	end
	if self.initFlag==nil then
		--初始的时候通知一下主页面刷新技能研究队列
		eventDispatcher:dispatchEvent("plane.newskill.refresh",{})
	end
	self.initFlag=true
end

function planeZjgxVoApi:setDefenseTroopsInfo(tinfo)
    if tinfo then
        local troops = tinfo.troops or {}
        local tType = G_FIGHT_TYPE_planeZjgx
        for m, n in pairs(troops) do
            if n and n[1] and n[2] then
                local tid = (tonumber(n[1]) or tonumber(RemoveFirstChar(n[1])))
                tankVoApi:setTanksByType(tType, m, tid, tonumber(n[2]))
            else
                tankVoApi:deleteTanksTbByType(tType, m)
            end
        end
        
        if base.heroSwitch == 1 then -- 将领
            local hero = tinfo.hero or {}
            if hero and SizeOfTable(hero) > 0 then
				heroVoApi:setHeroTroopsByType(tType,hero)
            end
        end
        
        if base.AITroopsSwitch == 1 then -- AI部队
            local aitroops = tinfo.aitroops or {}
            if aitroops and SizeOfTable(aitroops) > 0 then
                AITroopsFleetVoApi:setAITroopsByType(tType, aitroops[1])
            end
        end
        
        -- 超级装备
        local equip = tinfo.equip
        if equip then
            superEquipVoApi:setBattleEquip(tType, equip)
        end

        -- 飞机
        local planePos = tinfo.plane
        if planePos then
            planeVoApi:setBattleEquip(tType, planePos)
        end
        
        -- 装备科技技能
        local sequipSkill = tinfo.sequipSkill
        if sequipSkill ~= 0 then
            redEquipVoApi:setBattleEquipSkill(tType, sequipSkill)
        end

		-- 飞艇
		local airShipId = tinfo.airShipId
		if airShipId then
			warAirShipTroopsVoApi:setAirShipId(tType, airShipId)
		end

		-- 机甲
		local mechaId = tinfo.mechaId
		if mechaId then
			mechaTroopsVoApi:setMechaId(tType, mechaId)
		end
    end
end

function planeZjgxVoApi:tick()
	if self.studyList then
		local flag=false --是否有研究队列已完成
		for k, v in pairs(self.studyList) do
			if v and v.q<=base.serverTime then --研究完成
				self.studyList[k]=nil
				--更新 self.nsinfo 数据
				if self.nsinfo and self.nsinfo[k] then
					self.nsinfo[k].q=0
					self.nsinfo[k].lv=(self.nsinfo[k].lv or 0)+1
					self.nsinfo[k].r={}
				end
				flag=true
			end
		end
		if flag==true then
			eventDispatcher:dispatchEvent("plane.newskill.refresh",{})
		end
	end
end

-- 获取战机革新第三个主动技能临时增加的带兵量
function planeZjgxVoApi:getZjgxAddTroops()
	local zjgxAddTroop = 0
	local addBuffTb = self:getPlaneNewSkillAddBuff("s15")
	if addBuffTb and addBuffTb.add then
		zjgxAddTroop = addBuffTb.add
	end
	return zjgxAddTroop
end

-- function planeZjgxVoApi:getS20PKNumAndLimit()
-- 	return self.s20AttNum or 0, self:getNewSkillCfg("s20PkLimit")
-- end

--获取战机革新的配置
function planeZjgxVoApi:getNewSkillCfg(key)
	-- local skillCfg=G_requireLua("config/gameconfig/planeNewSkillCfg")
  	-- return skillCfg
	local cfg
	if key and planeNewSkillCfg[key] then
		cfg = planeNewSkillCfg[key]
	else
		cfg = planeNewSkillCfg
	end
	return cfg
end

--判断战机革新功能是否开启（当玩家把所有战机解锁后开启战机革新功能）
function planeZjgxVoApi:isSkillTreeSystemOpen()
	if base.plane==0 or self:checkSwitchOpen() == false then
		do return false end
	end
	local num=SizeOfTable(planeCfg.plane)
	local curPlaneList=planeVoApi:getPlaneList()
	local planeNum=SizeOfTable(curPlaneList)
	if planeNum>=num then --说明所有的飞机都已经解锁了
		return true
	end
	return false
end

--获取对应技能id的信息
function planeZjgxVoApi:getNewSkillInfoById(sid)
	local nscfg=self:getNewSkillCfg()
	local maxLv,sinfo=0,{} --最大等级，技能数据
	local cfg=nscfg.skill[sid]
	if cfg then
		maxLv=cfg.maxLevel
	end
	if self.nsinfo and self.nsinfo[sid] then
		sinfo=self.nsinfo[sid]
	end
	return sinfo,maxLv
end

-- 判断某个技能是不是达到了最大等级
function planeZjgxVoApi:checkGetMaxLv(sid)
    local sinfo,maxLv=self:getNewSkillInfoById(sid)
    local lv=sinfo.lv or 0
	local reachMax = false
    if lv > 0 and lv >= maxLv then
        reachMax = true
    end
	return reachMax
end

--战机革新第一个页面所有对应技能id的点数
function planeZjgxVoApi:getNewSkillSunNum()
	local nscfg=self:getNewSkillCfg()
	local sunNum = 0
	for k,v in pairs(nscfg.tree) do
		for i,j in pairs(v) do
			local sinfo,maxLv = self:getNewSkillInfoById(j)
			local lv=sinfo.lv or 0
			sunNum = sunNum+lv
		end
	end
	return sunNum
end

--战机革新第二个页面所有对应技能id的点数
function planeZjgxVoApi:getNewSkillSunNumTab2()
	local nscfg=self:getNewSkillCfg()
	local sunNum = 0
	for k,v in pairs(nscfg.treeNew) do
		for i,j in pairs(v) do
			local sinfo,maxLv = self:getNewSkillInfoById(j)
			local lv=sinfo.lv or 0
			sunNum = sunNum+lv
		end
	end
	return sunNum
end

--是否可以开启战机革新第二个页签
function planeZjgxVoApi:ifCanEnterNewSkillTab2( )
	local sunNum = self:getNewSkillSunNum()
	local newPage=self:getNewSkillCfg().newPage or 0
	if sunNum>=newPage then
		return true
	end
	return false
end

--战机革新下方按钮点击的是哪个页面
function planeZjgxVoApi:clickWhichTab( sid )
	if sid == nil then
		return 1
	end
	local tab = 1
    local id=tonumber(RemoveFirstChar(sid))
    if id > 20 then
    	tab = 2
    end
    return tab
end

--升级指定技能
function planeZjgxVoApi:upgradeNewSkill(sid,callback)
	local function socketCallback(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
        	if sData.data and sData.data.plane then
        		self:initData(pData)
				G_dadian2("zjgx_studySkill", 1) -- 打点
        	end
        	if callback then
        		callback()
        	end

        	-- eventDispatcher:dispatchEvent("funcBtnLayer.develop.refresh")
        end
	end
	socketHelper:planeNewSkillUpgrade(sid,socketCallback)
end

-- 是否可以使用第四个主动技能（“死斗”）
function planeZjgxVoApi:checkCanDeathFight(showTips, layerNum, paramTb, callBack)
	local tipStr
	local fightFlag = 0
	local sid = "s20"
	local propKey = self:getStudyPointProp()
	-- local enemyBeAttackedLeftNum = self:getNewSkillCfg("protectLimit") - paramTb.beAttackedNum

	-- 双方战斗力是否达标
	local averagePower = self:getNewSkillCfg("s20LowPower")
	local enemyPower = paramTb.power

	if enemyPower < averagePower then
		fightFlag = -2
		tipStr = getlocal("plane_skill_tip_2", {FormatNumber(averagePower)})
	end

	if tipStr and tipStr ~= "" and showTips == true then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,28)
		do return end
	end

	-- s20技能是否可以使用（已经解锁可以使用并且不在CD时间内）
	local useFlag,et,cdTime=self:getNewActiveSkillUseFlag(sid)
	if useFlag == 0 then -- 没使用
		local sinfo,maxLv=self:getNewSkillInfoById(sid)
		local lvinfo=self:getNewSkillCfgByLv(sid,sinfo.lv)
		local function useSkillCallBack()
			-- 技能生效提示
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane_skill_takeEffect"),28)

			if callBack then
				callBack()
			end
		end
		local function onConfirm( )
			self:useNewActiveSkill(sid,useSkillCallBack)
		end

		local function useSkillConfirm()
			smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), onConfirm, getlocal("dialog_title_prompt"), getlocal("activeSkillUse_secondTip",{self:getNewSkillNameStr(sid),lvinfo.cost}), nil, layerNum + 1)
		end

		local function buyCallBack()
			-- 使用道具成功提示
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("use_prop_success",{getlocal(propCfg[propKey].name)}),28)
			useSkillConfirm()
		end

		local function buyAndUseProp(buyFlag, buyNum)
			local function callbackUseProc(fn,data)
				local ret,sData=base:checkServerData(data)
			  	if ret==true then
					--刷新研究值数据
					G_dadian2("zjgx_buyStudyPoint", buyNum) -- 打点
					self:initData(sData.data)
					if buyFlag==1 then
						--统计购买物品
						statisticsHelper:buyItem(propKey,propCfg[propKey].gemCost,buyNum,propCfg[propKey].gemCost)
					end
					--统计使用物品
					statisticsHelper:useItem(propKey,buyNum)
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("use_prop_success",{getlocal(propCfg[propKey].name)}),28)
				
					buyCallBack()
			  	end
			end
			local pid = tonumber(RemoveFirstChar(propKey))
			socketHelper:useProc(pid,buyFlag,callbackUseProc,nil,nil,buyNum)
		end
		-- 研究值不足
		local studyPoint=self:getStudyPoint()
		if lvinfo and lvinfo.cost and lvinfo.cost>studyPoint then --研究值不够
			local itemCfg = propCfg[propKey]
			local buyNum = math.ceil((lvinfo.cost - studyPoint)/itemCfg.useGetPlaneStudy)
			local gemCost = buyNum*itemCfg.gemCost
			-- 购买并使用研究值道具的接口
			local function buyStudyProp()
				buyAndUseProp(1, buyNum)
        	end
			if playerVoApi:getGems()<gemCost then --购买金币不足
				local function buyGems()
					G_goToDialog("gb",layerNum,true)
				end
				smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("ac_xrqd_lab24",{gemCost}), nil, layerNum)
			else
				smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyStudyProp, getlocal("dialog_title_prompt"), getlocal("plane_skill_tip_5",{lvinfo.cost, gemCost}), nil, layerNum + 1)
			end
		else
			useSkillConfirm()
		end
		do return end
	elseif useFlag == 2 then -- 冷却中
		fightFlag = -5
		tipStr = getlocal("plane_skill_tip_4")
	end

	if tipStr and tipStr ~= "" and showTips == true then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,28)
		do return end
	end

	if callBack then
		callBack()
	end
end

--取消指定升级技能的队列
function planeZjgxVoApi:cancelUpgradeNewSkill(sid,callback,layerNum)
	local uSlot
	if self.nsinfo and self.nsinfo[sid] then
		uSlot = G_clone(self.nsinfo[sid])	
	end
	

	local function socketCallback(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then 
        	if sData.data and sData.data.plane then
        		self:initData(pData)
        	end

        	if uSlot == nil then
        		do return end
        	end

			local retTb = {}
			local rate = self:getNewSkillCfg().returnRes
			local lvinfo=self:getNewSkillCfgByLv(sid,uSlot.lv+1)
			local rrate = self:getSkillStudyResCostBuff()
			if lvinfo.r then
				for i=1,4 do
					local resKey="r"..i
					if lvinfo.r[resKey] then
						local rcost = math.floor(lvinfo.r[resKey]*(1-rrate)) -- 初始消耗的资源量
						retTb[resKey] = -math.ceil(rcost * rate) -- 返还资源的数量
					end
				end
			end

			if lvinfo.p then
			end

        	-- local rate = planeVoApi:getNewSkillCfg().returnRes
            -- local resource = {}
            -- for k,v in pairs(uSlot.res) do
            --     resource[k] = math.ceil(v * rate)
            -- end
            -- local pres = {}
            -- if uSlot.p and type(uSlot.p) == "table" and next(uSlot.p) then
            --     for k,v in pairs(uSlot.p) do
            --         pres[k] = math.floor(v * rate)
            --         resource[k] = math.floor(resource[k] - (v*rate))

            --         playerVoApi:addSecurityRes(k, pres[k])
            --     end
            -- end
            -- for k,v in pairs(resource) do
            -- 	playerVoApi:addResByrkey(k, v)
            -- end

			-- 更新资源数量
			playerVoApi:costResource(retTb)

			if callback then
        		callback()
        	end

            uSlot = {}
            uSlot = nil

            -- eventDispatcher:dispatchEvent("funcBtnLayer.develop.refresh")
        end
	end
	socketHelper:planeNewSkillCancelUpgrade(sid,socketCallback)
end

--加速指定升级技能
function planeZjgxVoApi:speedupUpgradeNewSkill(sid,callback)
	local function socketCallback(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
        	if sData.data and sData.data.plane then
        		self:initData(pData)
				G_dadian2("zjgx_studySkill_speedUp", 1) -- 打点
        	end
        	if callback then
        		callback()
        	end

        	-- eventDispatcher:dispatchEvent("funcBtnLayer.develop.refresh")
        end
	end
	socketHelper:planeNewSkillSpeedUpgrade(sid,socketCallback)
end

--立即研究指定技能
function planeZjgxVoApi:speedupUpgradeNewSkillImme(sid,callback)
	local function socketCallback(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
        	if sData.data and sData.data.plane then
        		self:initData(pData)
				G_dadian2("zjgx_studySkill1", 1) -- 打点
        	end
        	if callback then
        		callback()
        	end
			eventDispatcher:dispatchEvent("plane.newskill.refresh",{})
        end
	end
	socketHelper:planeNewSkillSpeedUpgradeImme(sid,socketCallback)
end

--使用战机革新中的主动技能
function planeZjgxVoApi:useNewActiveSkill(sid,callback)
	local function useCallBack(fn,data)
  		local ret,sData=base:checkServerData(data)
		if ret==true then
			if sData.data and sData.data.plane then
				self:initData(sData.data.plane)
				G_dadian2("zjgx_useSkill_"..sid, 1) -- 打点
			end
			if callback then
				if sid=="s5" then --赠送坦克,道具
					callback(sData.data.gives)
				-- elseif sid=="s35" then --赠送道具 todo
				-- 	callback(sData.data.reward)
				else
					callback()
				end
			end
		end
	end
	socketHelper:usePlaneNewSkill(sid,useCallBack)
end

function planeZjgxVoApi:getNewSkillNameStr(sid)
	local nscfg=self:getNewSkillCfg()
	local planeName=getlocal("plane_name_p"..nscfg.skill[sid].schoolId)
	local id=tonumber(RemoveFirstChar(sid))
	local skillName=""
	if id>=1 and id<=4 then
		skillName=getlocal("plane_skill_nsname_".."s1",{planeName})
	elseif id>=6 and id<=9 then
		skillName=getlocal("plane_skill_nsname_".."s6",{planeName})
	elseif id>=11 and id<=14 then
		skillName=getlocal("plane_skill_nsname_".."s11",{planeName})
	elseif id>=16 and id<=19 then
		skillName=getlocal("plane_skill_nsname_".."s16",{planeName})
	else
		skillName=getlocal("plane_skill_nsname_"..sid)
	end
	return skillName
end

-- 技能图标图片名
function planeZjgxVoApi:getNewSkillIconStr(sid)
	return "plane_nspic_"..sid..".png"
end

-- 技能图标
function planeZjgxVoApi:getNewSkillIcon(sid,callback,isGray)
	local skillSp
	local pic=self:getNewSkillIconStr(sid)
	if isGray then
		skillSp=GraySprite:createWithSpriteFrameName(pic)
		do return skillSp end
	end
	local function touch()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
		if callback then
			callback()
		end
	end
	skillSp=LuaCCSprite:createWithSpriteFrameName(pic,touch)
	
	return skillSp
end

--获取研究值
function planeZjgxVoApi:getStudyPoint()
	local nscfg=self:getNewSkillCfg()
	local point=self.study.v or nscfg.useCostLimit
	if self.study.t and self.study.t>0 and point<nscfg.useCostLimit then
		local returnSpeed = self:getStudyPointReturnSpeed()
		point=point+math.floor((base.serverTime-self.study.t)/returnSpeed)
		if point>nscfg.useCostLimit then --累计增加的研究值不能大于最大值
			point=nscfg.useCostLimit
		end
	end
	return point,nscfg.useCostLimit --当前研究值，研究值上限
end

function planeZjgxVoApi:getNewSkillCfgByLv(sid,lv)
	local nscfg=self:getNewSkillCfg()
	if nscfg.skill[sid] and nscfg.skill[sid].lvinfo then
		return (nscfg.skill[sid].lvinfo[lv] or nil)
	end
	return nil
end


--技能研究需要时间
function planeZjgxVoApi:studyNewSkillNeedTime( sid,lv )
	local cfg = self:getNewSkillCfgByLv(sid,lv)
	local costTime = 0
	if cfg then
		costTime = cfg.costT
	end

	local warStatueBuff = 0 --战争塑像的加成
    local battleBuff, skillBuff = warStatueVoApi:getTotalWarStatueAddedBuff("pNewSpeed")
    warStatueBuff = skillBuff.pNewSpeed or 0
    costTime = costTime*(1-warStatueBuff)
    --老玩家回归加成
    local lwjhgBuff = 0 --战争塑像的加成
    if acLwjhgVoApi and acLwjhgVoApi:isCanEnter(false) == true then
        local vo = acLwjhgVoApi:getAcVo()
        if vo and activityVoApi:isStart(vo) == true then
            local cityBuff = acLwjhgVoApi:getCityBuff( )
            for k,v in pairs(cityBuff) do
                if k == "pNewSpeed" then
                    lwjhgBuff = v or 0
                end
            end
        end
        costTime = costTime/(1+lwjhgBuff)
    end

    -- --飞机改装加成
    -- local planeRefitBuff = 0
    -- if planeRefitVoApi and planeRefitVoApi:isCanEnter(false) then
    -- 	planeRefitBuff = planeRefitVoApi:getSkillAttribute(58)
    -- 	costTime = costTime*(1-planeRefitBuff)
    -- end

    return math.floor(costTime)
end

--判断技能是否在研究中
function planeZjgxVoApi:isNewSkillStudying(sid)
	local sinfo,maxLv=self:getNewSkillInfoById(sid)
	if sinfo.q and sinfo.q>base.serverTime then
		return true,(sinfo.q-base.serverTime)
	end
	return false
end

-- 技能立即研究补足各种条件需要花费的钻石数量
function planeZjgxVoApi:getQuickGemCost(sid, lv)
	local costGemTotal = 0
	-- 时间消耗
	local totalTime = self:studyNewSkillNeedTime(sid, lv)
	local costTimeGem = TimeToGems(totalTime-playerVoApi:getFreeTime())

	-- 补足道具以及资源需要消耗的钻石数
	local otherCostNum = 0
	local needTb = self:getUpgradeNeedResTb(sid, lv)
    for k,v in pairs(needTb) do
        local hasNum=v.ownNum -- 拥有数量
        local needNum=v.needNum -- 需要的数量
        local pid=v.pid -- 资源或道具的key
        if pid then
            otherCostNum=otherCostNum+G_getQuickGem(pid, needNum-hasNum)
        end
    end

	-- 总钻石数量
	costGemTotal = costTimeGem + otherCostNum
	return costGemTotal
end

-- 升级需要消耗资源或道具的需求列表
function planeZjgxVoApi:getUpgradeNeedResTb(sid, lv)
	local needTb = {}
	local skillInfo = self:getNewSkillCfgByLv(sid,lv)
	local resData = skillInfo.r
	local propData = skillInfo.p
	for k, v in pairs(resData) do
		if v then
			local data = {ownNum=playerVoApi:getResByType(k), needNum=v, pid=k}
			table.insert(needTb, data)
		end
	end

	for k1, v1 in pairs(propData) do
		if v1 then
			local curNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(k1)))
			local data = {ownNum=curNum, needNum=v1, pid=k1}
			table.insert(needTb, data)
		end
	end
	return needTb
end

-- 判断某个科技的研究条件是否满足
function planeZjgxVoApi:checkUpgradeRequire(sid)
	local result=true
	local sinfo,maxLv=self:getNewSkillInfoById(sid)
    local curLevel=sinfo.lv or 0
    local lvinfo=planeZjgxVoApi:getNewSkillCfgByLv(sid,curLevel+1)
	if lvinfo then
		-- 前置科技
		if lvinfo.preSkill then
			for k, v in pairs(lvinfo.preSkill) do
				local needSid = v[1]
				local needLv = v[2]
				local _curLv=planeZjgxVoApi:getNewSkillInfoById(needSid).lv or 0
				if _curLv<needLv then
					result = false
					do break end
				end
			end
		end

		-- 资源以及道具
		local needTb = self:getUpgradeNeedResTb(sid,curLevel+1)
		for k, v in pairs(needTb) do
			local hasNum=v.ownNum -- 拥有数量
			local needNum=v.needNum -- 需要的数量
			if hasNum < needNum then
				result = false
				do break end
			end
		end
	end
	
	return result
end

--获取主动技能的使用状态 0：未使用，1：生效中，2：冷却中
function planeZjgxVoApi:getNewActiveSkillUseFlag(sid)
	local sinfo,maxLv=self:getNewSkillInfoById(sid)
	if sinfo and sinfo.l and sinfo.t then
		local scfg=self:getNewSkillCfgByLv(sid,sinfo.l)
		if scfg then
			if scfg.buffTime and (base.serverTime<(sinfo.t+scfg.buffTime)) then -- 生效时间之内
				-- if (sid=="s10" or sid=="s20" or sid=="s30") and sinfo.n and sinfo.n>0 then --如果是击飞和戏谑技能的话，需要判断生效次数，次数大于0说明已经生效过，则不生效
				-- 	if scfg.cd and (base.serverTime<(sinfo.t+scfg.cd)) then
				-- 		return 2,(sinfo.t+scfg.cd),scfg.cd
				-- 	end
				-- end		
				-- return 1,(sinfo.t+scfg.buffTime),scfg.buffTime

				if (sid=="s10" or sid=="s20" or sid=="s30") and sinfo.n and sinfo.n>0 then --如果是击飞和戏谑技能的话，需要判断生效次数，次数大于0说明已经生效过，则不生效
					if scfg.cd and (base.serverTime<(sinfo.t+scfg.cd)) then -- 在cd时间之内
						return 2,(sinfo.t+scfg.cd),scfg.cd
					end
				else
					return 1,(sinfo.t+scfg.buffTime),scfg.buffTime
				end	
			elseif scfg.cd and (base.serverTime<(sinfo.t+scfg.cd)) then
				return 2,(sinfo.t+scfg.cd),scfg.cd
			end
		end
	end
	return 0
end

--战机革新主动技能是否有空闲的使用队列
function planeZjgxVoApi:isNewActiveSkillUseSlotEmpty()
	local nscfg=self:getNewSkillCfg()
	for k,sid in pairs(nscfg.activeSkill) do
		local sinfo=self:getNewSkillInfoById(sid)
		if sinfo and sinfo.lv and tonumber(sinfo.lv)>0 then
			if sinfo.l==nil or sinfo.l==0 then --没有使用等级，说明没有使用过
				return true
			elseif sinfo.t and sinfo.l then
				local lvinfo=self:getNewSkillCfgByLv(sid,sinfo.l)
				if lvinfo and lvinfo.cd and (base.serverTime>(sinfo.t+lvinfo.cd)) then --已过了冷却时间，则可以使用
					return true
				end 
			end
		end
	end
	return false
end

--获取飞机的各个buff的加成
function planeZjgxVoApi:getPlaneAddBuffByPlaneId(planeId)
	local pid=(type(planeId)=="number") and planeId or tonumber(RemoveFirstChar(planeId))
	local buffTb={}
	local nscfg=self:getNewSkillCfg()
	for sid,v in pairs(self.nsinfo) do
		local scfg=nscfg.skill[sid]
		if tonumber(scfg.schoolId)==pid then
			local buff=self:getPlaneNewSkillAddBuff(sid)
			for k,v in pairs(buff) do
				buffTb[k]=(buffTb[k] or 0)+v --相同属性相加
			end
		end
	end
	return buffTb
end

--获取战机革新功能增加的飞机的威力值
function planeZjgxVoApi:getAddStrengthByPlaneId(planeId)
	local pid=(type(planeId)=="number") and planeId or tonumber(RemoveFirstChar(planeId))
	local strength=0
	local nscfg=self:getNewSkillCfg()
	for sid,v in pairs(self.nsinfo) do
		local scfg=nscfg.skill[sid]
		--schoolId=0表示给所有类型飞机加成
		if tonumber(scfg.schoolId)==pid or tonumber(scfg.schoolId)==0 then
			local sinfo=self:getNewSkillInfoById(sid)
			if sinfo and sinfo.lv and tonumber(sinfo.lv)>0 then
				local lvinfo=self:getNewSkillCfgByLv(sid,sinfo.lv)
				if lvinfo and lvinfo.skillStrength and tonumber(lvinfo.skillStrength)>0 then
					strength=strength+tonumber(lvinfo.skillStrength)
				end
			end
		end
	end
	return strength
end

--获取指定技能的buff加成
function planeZjgxVoApi:getPlaneNewSkillAddBuff(sid)
	local buffTb={}
	if base.plane==0 then --飞机未解锁
		do return buffTb end
	end
	local nscfg=self:getNewSkillCfg()
	local sinfo=self:getNewSkillInfoById(sid)
	local scfg=nscfg.skill[sid]
	if scfg and sinfo and sinfo.lv and sinfo.lv>0 and scfg.lvinfo[sinfo.lv] then
		local lvinfo=scfg.lvinfo[sinfo.lv] --属性相关
		if scfg.type==0 then --被动技能（始终生效）
			buffTb=lvinfo.attUp
		elseif scfg.type==1 and sinfo.l and sinfo.l>0 and sinfo.t and lvinfo.addTroops then --主动技能（有生效时间）buff效果目前只考虑增加带兵量（因需要显示带兵量），其他的buff效果都是后台处理
			local einfo=self:getNewSkillCfgByLv(sid,sinfo.l) --技能生效等级的配置
			if einfo and einfo.buffTime and base.serverTime<(sinfo.t+einfo.buffTime) then
				buffTb.add=einfo.addTroops.num --增加的带兵量
			end
		end
	end

	return buffTb
end

--获取最大研究队列数
function planeZjgxVoApi:getMaxStudyListNum()
	local nscfg=self:getNewSkillCfg()
	return nscfg.process or 1
end

--初始化研究队列
function planeZjgxVoApi:initStudyList()
	if self.nsinfo then
		local perNum,curNum=0,0
		if self.studyList then
			perNum=SizeOfTable(self.studyList)
		end
		self.studyList=nil
		for k, v in pairs(self.nsinfo) do
			if v and type(v.q)=="number" and v.q>0 and base.serverTime<v.q then
				if self.studyList==nil then
					self.studyList={}
				end
				self.studyList[k]=v
				curNum=curNum+1
			end
		end
		if perNum~=curNum then --有技能研究队列发生变化
			eventDispatcher:dispatchEvent("plane.newskill.refresh",{})
		end
	end
end

--获取研究队列
function planeZjgxVoApi:getStudyList()
	if base.plane==0 then
		do return nil end
	end
	local studyTb=nil
	if self.studyList then
		for k, v in pairs(self.studyList) do
			if studyTb==nil then
				studyTb={}
			end
			table.insert(studyTb,{sid=k,lv=v.lv,q=v.q})
		end
	end
	return studyTb
end

function planeZjgxVoApi:getNewSkillDesc(sid,lv,isShowPlaneName,isBuffDialog)
	local addStr=""
	local lvinfo=self:getNewSkillCfgByLv(sid,lv)
	if lv==0 then
		lvinfo=self:getNewSkillCfgByLv(sid,1)
	end
	if lvinfo then
		if lvinfo.attUp then --被动技能
			local attUpTb = {}
			local num = 1
			local value,key
			for k,v in pairs(lvinfo.attUp) do
				local str = ""
				value = v
				key = k
				if k=="critical" then --暴击
					str=getlocal("plane_skill_criticalRate").."+"..(lv==0 and 0 or (v*100)).."%"
				elseif k=="accurate" then --精准
					str=getlocal("alliance_skill_name_11").."+"..(lv==0 and 0 or (v*100)).."%"
				elseif k=="avoid" then --闪避
					str=getlocal("alliance_skill_name_12").."+"..(lv==0 and 0 or (v*100)).."%"
				elseif k=="decritical" then --坚韧
					str=getlocal("property_anticrit").."+"..(lv==0 and 0 or (v*100)).."%"
				elseif k=="restrain" then --克制系数
					str=getlocal("restrain_coefficient").."+"..(lv==0 and 0 or (v*100)).."%"
				elseif k=="energy" then --能量点上限
					str=getlocal("power_spot").."+"..(lv==0 and 0 or v)
				elseif k=="atk" then --伤害
					str=getlocal("BossBattle_damagePoint").."+"..(lv==0 and 0 or (v*100)).."%"
				elseif k=="ch" then --抵挡真伤护盾
					str=getlocal("ch_skillDes").." x "..(lv==0 and 0 or v)
				else
					if k=="first" or k=="add" or k == "antifirst" or k == "ai_reduce" or k=="arp" or k=="armor" then
						str=getlocal(buffEffectCfg[buffKeyMatchCodeCfg[k]].name).."+"..(lv==0 and 0 or v)
						-- if k=="first" then
						-- 	str=getlocal("plane_skill_nsdesc_first",{planeName,getlocal(buffEffectCfg[buffKeyMatchCodeCfg[k]].name),(lv==0 and 0 or v)})  
						-- end
					else
						str=getlocal(buffEffectCfg[buffKeyMatchCodeCfg[k]].name).."+"..(lv==0 and 0 or (v*100)).."%"
						-- if k == "dmg_reduce" then
						-- 	str=getlocal("plane_skill_nsdesc_dmg_reduce",{planeName,(lv==0 and 0 or (v*100))})  
						-- end
					end
				end
				attUpTb[num] = str
				num = num + 1
			end
			for k,v in pairs(attUpTb) do
				if k~=1 then
					addStr = addStr..","..v
				else
					addStr = v
				end
			end
			if isShowPlaneName and addStr~="" then
				local nscfg=self:getNewSkillCfg()
				local planeName=getlocal("plane_name_p"..nscfg.skill[sid].schoolId)..", "
				local id=tonumber(RemoveFirstChar(sid))
				if id>=1 and id<=4 or id==36 then
					planeName=planeName..getlocal("fleetInfoTitle2")..": "
				elseif id>=16 and id<=19 or id==39 then
					planeName=planeName..getlocal("self_text")
					if G_isLongLanguage() == true then
						planeName=planeName.." "
					end
				end

				if G_getCurChoseLanguage()=="cn" or G_getCurChoseLanguage()=="tw" then
					planeName=getlocal("plane_name_p"..nscfg.skill[sid].schoolId)
					local id=tonumber(RemoveFirstChar(sid))
					if id>=1 and id<=4 or id==36 then
						planeName=planeName..getlocal("fleetInfoTitle2")
					elseif id>=16 and id<=19 or id==39 then
						planeName=planeName..getlocal("self_text")
						if G_isLongLanguage() == true then
							planeName=planeName.." "
						end
					end
				end

				if planeName then
					addStr=planeName..addStr
				end
				if id >=21 and id<=24 then
					addStr=getlocal("plane_skill_nsdesc_ch",{planeName,getlocal("ch_plane"),(lv==0 and 0 or value)})
				elseif id == 38 then
					addStr=getlocal("plane_skill_nsdesc_ch38",{planeName,getlocal("ch_plane"),(lv==0 and 0 or value)})
				elseif id >=26 and id<=29 then
					addStr=getlocal("plane_skill_nsdesc_dmg_reduce",{planeName,(lv==0 and 0 or (value*100))})  
				elseif id >=31 and id<=34 then
					addStr = getlocal("plane_skill_nsdesc_first",{planeName,getlocal(buffEffectCfg[buffKeyMatchCodeCfg[key]].name),(lv==0 and 0 or value)})  
				end
			end
		elseif lvinfo.addBox then --增加坦克,pool随机,与道具箱子一致,num抽取的次数
			if sid == "s5" then
				local cd = GetTimeStr(lv==0 and 0 or lvinfo.cd,true)
				local num = (lv==0 and 0 or lvinfo.addBox.num*2)
				addStr=getlocal("plane_skill_nsdesc_s5",{num,cd})
			elseif sid == "s35" then   --空投技能
				local num = (lv==0 and 0 or lvinfo.addBox.num)
				local cd = GetTimeStr(lv==0 and 0 or lvinfo.cd,true)
				addStr=getlocal("plane_skill_nsdesc_s35",{num,cd})
			end
		elseif lvinfo.hitFly then --hitFly: 击飞,prosperous 繁荣度,低于此繁荣度击飞,haveTime 拥有敌方产量的时间,单位's
			local buffTime = GetTimeStr(lv==0 and 0 or lvinfo.buffTime,true)
			local prosperous = (lv==0 and 0 or (lvinfo.hitFly.prosperous*100))
			local haveTime = GetTimeStr(lv==0 and 0 or lvinfo.hitFly.haveTime,true)
			local cd = GetTimeStr(lv==0 and 0 or lvinfo.cd,true)
			addStr=getlocal("plane_skill_nsdesc_s10",{buffTime,prosperous,haveTime,cd})
		elseif lvinfo.addTroops then --addTroops:临时增加带兵量,num 增加的数量
			local num = (lv==0 and 0 or lvinfo.addTroops.num)
			local buffTime = GetTimeStr(lv==0 and 0 or lvinfo.buffTime,true)
			local cd = GetTimeStr(lv==0 and 0 or lvinfo.cd,true)
			addStr=getlocal("plane_skill_nsdesc_s15",{num,buffTime,cd})
		elseif lvinfo.killProtect then --killProtect:破保护杀兵,myLost 我方损兵率, enemyLost 敌方损兵率
			local buffTime = GetTimeStr(lv==0 and 0 or lvinfo.buffTime,true)
			-- local myLost = (lv==0 and 0 or (lvinfo.killProtect.myLost*100))
			-- local enemyLost = (lv==0 and 0 or (lvinfo.killProtect.enemyLost*100))
			local cd = GetTimeStr(lv==0 and 0 or lvinfo.cd,true)
			local lowPower = self:getNewSkillCfg("s20LowPower")
			local protectLimit = self:getNewSkillCfg("protectLimit")
			addStr=getlocal("plane_skill_nsdesc_s20",{buffTime,cd,FormatNumber(lowPower),protectLimit})
		elseif lvinfo.shadow then --隐匿技能,num回合数
			local num = (lv==0 and 0 or lvinfo.shadow.num)
			local buffTime = GetTimeStr(lv==0 and 0 or lvinfo.buffTime,true)
			local cd = GetTimeStr(lv==0 and 0 or lvinfo.cd,true)
			addStr=getlocal("plane_skill_nsdesc_s25",{buffTime,num,cd})
		elseif lvinfo.funeral then --薄葬技能
			local rescue = (lv==0 and 0 or lvinfo.funeral.rescue*100)
			local buffTime = GetTimeStr(lv==0 and 0 or lvinfo.buffTime,true)
			local cd = GetTimeStr(lv==0 and 0 or lvinfo.cd,true)
			addStr=getlocal("plane_skill_nsdesc_s30",{buffTime,rescue,cd})
		elseif lvinfo.cheerUp then --振奋技能
			local num = (lv==0 and 0 or lvinfo.cheerUp.num)
			local buffTime = GetTimeStr(lv==0 and 0 or lvinfo.buffTime,true)
			local cd = GetTimeStr(lv==0 and 0 or lvinfo.cd,true)
			addStr=getlocal("plane_skill_nsdesc_s40",{num,buffTime,cd})
			if isBuffDialog then
				addStr=getlocal("plane_skill_nsdesc_s40_1",{num,buffTime,cd})
			end
		end
	end
	return addStr
end

-- 获取被动技能飞机能量点增加的上限
function planeZjgxVoApi:getAddEnergyPointNum(planeId)
	local addNum = 0
	local buffTb = self:sumPlaneBattleBuff(planeId)
	for k, v in pairs(buffTb) do
		if v.key == "energy" then
			addNum = addNum + v.value
		end
	end
	return addNum
end

--判断一个技能是否已经解锁
function planeZjgxVoApi:isNewSkillUnlock(sid)
	local unlockFlag=true
	local nscfg=self:getNewSkillCfg()
	local scfg=nscfg.skill[sid]
	local lvinfo=self:getNewSkillCfgByLv(sid,1)
	if lvinfo and lvinfo.preSkill then
		for k,v in pairs(lvinfo.preSkill) do
			local id,lv=v[1],v[2]
			local sinfo=self:getNewSkillInfoById(id)
			if sinfo and tonumber(sinfo.lv or 0)<tonumber(lv) then --前置技能等级达不到的话就未解锁
				unlockFlag=false
				do break end
			end
		end
	end
	if lvinfo and lvinfo.preSum then
		if tonumber(self:getNewSkillSunNum() or 0)<tonumber(lvinfo.preSum) then  --前置点数不满足未解锁
			unlockFlag=false
		end
	end
	return unlockFlag
end

--获取技能研究剩余时间
function planeZjgxVoApi:getStudyLeftTime(sid)
	local leftTime=0
	if self.studyList and self.studyList[sid] then
		local skill=self.studyList[sid]
		leftTime=skill.q-base.serverTime
	end
	return leftTime
end

function planeZjgxVoApi:getStudySlotById(sid)
	if self.studyList and self.studyList[sid] then
		return self.studyList[sid]
	end
	return nil
end

--是否有空闲的研究队列
function planeZjgxVoApi:isStudySlotEmpty()
	if self.studyList==nil or SizeOfTable(self.studyList)==0 then
		return true
	end
	return false
end

function planeZjgxVoApi:isOpen()
	if base.plane==0 then
		return false
	end
	local openLv=self:getOpenLevel()
	if playerVoApi:getPlayerLevel()>=openLv then
		return true
	end
	return false
end

--获取免费数据
--[[@return
	{ 
		{ 当前免费次数, 最大免费次数(写死1次) },
	}
--]]
function planeZjgxVoApi:getFreeData()
	local num = 0
	if self:checkIfHadFreeCost()==true then
		num = 1
	end
	return { {num, 1} }
end

--获取水晶购买的数据
--[[@return
	{
		{ 当前可购买次数, 最大购买次数, 所需消耗的水晶数 },
	}
--]]
function planeZjgxVoApi:getR5BuyNum()
	local num = 0
	local maxNum = self:getSkillNumCfg()[2][2]
	if self.lastGetTs and self.lastGetTs[2] and self.lastGetTs[2] > 0 and G_getWeeTs(base.serverTime) > G_getWeeTs(self.lastGetTs[2]) then
		self.getTimes[2] = 0--当前的领取次数重置
	end
	if self.getTimes then
		if type(self.getTimes[2]) == "number" then
			num = num + self.getTimes[2]
		end
	end
	num = maxNum - num
	if num < 0 then
		num = 0
	end
	local r5CostNum, r5CostMinNum = 0, nil
	for i = maxNum - num + 1, maxNum do
		r5CostNum = r5CostNum + planeGetCfg.r5Cost[i]
		if r5CostMinNum == nil then
			r5CostMinNum = planeGetCfg.r5Cost[i]
		end
	end 
	return { {num, maxNum, r5CostNum, r5CostMinNum} }
end

--获取水晶购买的消耗数据
--[[@return
	水晶购买的次数, 总共消耗的水晶数
--]]
function planeZjgxVoApi:getR5Cost(num, maxNum)
	local gold = playerVoApi:getGold()
	local r5Cost = 0
	local r5CostNum = 0
	for i = maxNum - num + 1, maxNum do
		if gold >= planeGetCfg.r5Cost[i] then
			gold = gold - planeGetCfg.r5Cost[i]
			r5Cost = r5Cost + planeGetCfg.r5Cost[i]
			r5CostNum = r5CostNum + 1
		end
	end
	return r5CostNum, r5Cost
end

function planeZjgxVoApi:updateLastGetTimes(getType, num)
	self.lastGetTs[getType] = base.serverTime
	if(self.getTimes[getType])then
		self.getTimes[getType] = self.getTimes[getType] + num
	else
		self.getTimes[getType]=num
	end
end

--是否已经有飞机装配了主动技能
function planeZjgxVoApi:hasPlaneEquip()
    local curPlaneList = planeVoApi:getPlaneList()
	for k,v in pairs(curPlaneList) do
		if v.aSkillTb and SizeOfTable(v.aSkillTb)>0 then --只判断主动技能
			return true
		end
	end
	return false
end

function planeZjgxVoApi:getPlanePic(pid)
	return "plane_icon_"..pid..".png"
end

function planeZjgxVoApi:getPlaneSmallPic(pid)
	return "plane_smallicon_"..pid..".png"
end

--同步飞机的出征状态
function planeZjgxVoApi:syncStats(stats)
	if stats and next(stats) then
		-- 基地防守
		if stats.d then
			-- 设置飞机
			self:setBattleEquip(1,stats.d[1])
		end
		-- 出征
		if stats.a then
			self:clearBattleEquipList()
			--添加出征数量
			self:setBattleEquipList(stats.a)
		end
		-- 军事演习
		if stats.m then
			-- -- 设置飞机
			self:setBattleEquip(5,stats.m[1])
		end
		-- 超级武器飞机
		if stats.w then
			self:setBattleEquip(20,stats.w[1])
		end
	end
end

--更新研究值数据
function planeZjgxVoApi:updateStudyPoint()
	local nscfg = self:getNewSkillCfg()
	local point = self.study.v or nscfg.useCostLimit
	if self.study.t and self.study.t > 0 and point < nscfg.useCostLimit then
		local returnSpeed = self:getStudyPointReturnSpeed()
		local addPoint = math.floor((base.serverTime - self.study.t) / returnSpeed)
		if addPoint > 0 then --如果按照恢复速度矫正一下更新时间戳和研究值
			self.study.t = self.study.t + addPoint * returnSpeed
			self.study.v = point + addPoint
		end
		if self.study.v > nscfg.useCostLimit then --累计增加的研究值不能大于最大值
			self.study.v = nscfg.useCostLimit
		end
	end
end

--获取能量点回复速度
function planeZjgxVoApi:getStudyPointReturnSpeed()
	local nscfg=self:getNewSkillCfg()
	local rs = nscfg.returnSpeed

	-- local drate = planeRefitVoApi:getSkvByType(56)
	-- rs = rs * (1 - drate)

	return rs
end

--战机改装刷新回调
function planeZjgxVoApi:planeRefitHandler(skvtype)
	-- local lastSkv = planeRefitVoApi:getSkvByType(skvtype)
	-- local skv = planeRefitVoApi:getSkillAttribute(skvtype)
	-- -- print("skvtype,lastSkv,skv===>",skvtype,lastSkv,skv)
	-- if lastSkv ~= skv then --技能属性发生变化先用老的技能属性结算一下
	-- 	if skvtype == 56 then --战机革新研究值回复
	-- 		planeZjgxVoApi:updateStudyPoint()
	-- 	elseif skvtype == 61 then --体力恢复
	-- 		superWeaponVoApi:setCurEnergy(true)
	-- 	elseif skvtype == 62 then --能量恢复
	-- 	elseif skvtype == 63 then --叛军行动力恢复
	-- 		rebelVoApi:getRebelEnergy(true)
	-- 	end

	-- 	planeRefitVoApi:setSkvByType(skvtype, skv) --同步技能属性

	-- 	if skvtype == 62 then
	-- 		--能量恢复改为后端同步了，所以类型为62的代码逻辑注释掉
	-- 	elseif skvtype == 66 then -- 采集金币上限
	-- 		goldMineVoApi:setRefreshGemsFlag(true)
	-- 	end
	-- end
end

--战机革新技能研究消耗资源的buff加成
function planeZjgxVoApi:getSkillStudyResCostBuff()
	-- local rate = planeRefitVoApi:getSkvByType(57)
	-- return rate
	return 0
end

function planeZjgxVoApi:getSkillNumsAndPlanePower()
	local allPowers = 0
	local nums1,nums2 = 0,0--紫色，橙色 技能数量
    local curPlaneList = planeVoApi:getPlaneList()
	for k,vo in pairs(curPlaneList) do
		local cfg=planeVoApi:getPlaneCfgById(vo.pid)
		if cfg then
			local strengthV=vo:getStrength()	
			allPowers = allPowers + strengthV
		end

		for kk,vv in pairs(vo.aSkillTb) do
			local scfg,gcfg = planeVoApi:getSkillCfgById(vv)
			if gcfg then
				if gcfg.color == 4 then
					nums1 = nums1 + 1
				elseif gcfg.color == 5 then
					nums2 = nums2 + 1
				end
			end
		end

		for kk,vv in pairs(vo.pSkillTb) do
			if vv ~= 0 then
				local scfg,gcfg = planeVoApi:getSkillCfgById(vv)
				if gcfg then
					if gcfg.color == 4 then
						nums1 = nums1 + 1
					elseif gcfg.color == 5 then
						nums2 = nums2 + 1
					end
				end
			end
		end
	end
	return nums2,nums1, allPowers
end

--当前战机的革新属性总览界面
function planeZjgxVoApi:showPlaneEquipedDetillSmallDialog(pid,layerNum,callback)
    require "luascript/script/game/scene/gamedialog/plane/planeEquipedDetillSmallDialog"
    planeEquipedDetillSmallDialog:showPlaneEquipedDetillSmallDialog(pid,layerNum,callback)
end

--计算该飞机的总属性
function planeZjgxVoApi:sumPlaneBattleBuff( pid )
	local battleBuffTb = {}
	local skillcfg=self:getNewSkillCfg().skill
	local planeId = tonumber(RemoveFirstChar(pid))
	for k,v in pairs(skillcfg) do
		if v.schoolId==planeId then
			
			local skillInfo,maxLv=self:getNewSkillInfoById(k)
		    local lv=skillInfo.lv or 0
		    local lvinfo=self:getNewSkillCfgByLv(k,lv)
		    if lv==0 then
				lvinfo=self:getNewSkillCfgByLv(k,1)
			end
			if lvinfo then
				if lvinfo.attUp then --被动技能
					for i,j in pairs(lvinfo.attUp) do
						local nameStr = ""
						local valueStr = ""
						local per = 0
						if i=="critical" then --暴击
							nameStr=getlocal("alliance_skill_name_13")
							value=(lv==0 and 0 or (j*100))
							per = 1
						elseif i=="accurate" then --精准
							nameStr=getlocal("alliance_skill_name_11")
							value=(lv==0 and 0 or (j*100))
							per = 1
						elseif i=="avoid" then --闪避
							nameStr=getlocal("alliance_skill_name_12")
							value=(lv==0 and 0 or (j*100))
							per = 1
						elseif i=="decritical" then --坚韧
							nameStr=getlocal("property_anticrit")
							value=(lv==0 and 0 or (j*100))
							per = 1
						elseif i=="restrain" then --克制系数
							nameStr=getlocal("restrain_coefficient")
							value=(lv==0 and 0 or (j*100))
							per = 1
						elseif i=="energy" then --能量点上限
							nameStr=getlocal("power_spot")
							value=(lv==0 and 0 or j)
							per = 0
						elseif i=="atk" then --伤害
							nameStr=getlocal("self_text")..getlocal("BossBattle_damagePoint")
							if G_isLongLanguage() == true then
								nameStr=getlocal("self_text").." "..getlocal("BossBattle_damagePoint")
							end
							value=(lv==0 and 0 or (j*100))
							per = 1
						elseif i=="ch" then --抵挡真伤护盾
							nameStr=getlocal("ch_plane")
							value=(lv==0 and 0 or j)
							per = 0
						else
							nameStr=getlocal(buffEffectCfg[buffKeyMatchCodeCfg[i]].name)
							if i=="first" or i=="add" or i == "antifirst" or i == "ai_reduce" or i=="arp" or i=="armor" then
								value=(lv==0 and 0 or j)
								per = 0
							else
								value=(lv==0 and 0 or j*100)
								per = 1
							end
						end
						if #battleBuffTb~=0 then
							local tripNum = 1
							for kk,vv in pairs(battleBuffTb) do
								if i==vv.key then
									vv.value = vv.value+value
									break
								else
									if tripNum == #battleBuffTb then
										local num = #battleBuffTb
										battleBuffTb[num+1] = {key = i, value = value, per = per, nameStr = nameStr}
										break
									end
								end
								tripNum=tripNum+1
							end
						else
							local num = #battleBuffTb or 0
							battleBuffTb[num+1] = {key = i, value = value, per = per, nameStr = nameStr}
						end
					end
				end
			end
		end
	end
	return battleBuffTb
end

--增益信息界面的描述
function planeZjgxVoApi:buffStateDesc( sid )
	local skillInfo,maxLv = self:getNewSkillInfoById(sid)
	local randomTb = skillInfo.r
    local lvinfo = self:getNewSkillCfgByLv(sid,skillInfo.lv).cheerUp.pool[3]
    local descTb = {}
    if randomTb then
	    for k,v in pairs(randomTb) do
	    	for i,j in pairs(lvinfo) do
	    		if j[1]==v then
	    			local per = 1
	    			if j[2]=="first" or j[2]=="add" or j[2] == "antifirst" or j[2] == "ai_reduce" or j[2] == "arp" or j[2] == "armor" or j[2] == "ch" then
	    				per = 0
	    			end
	    			descTb[k] = {buffId=j[2], value=j[3], per=per}
	    			break
	    		end
	    	end
	    end
	end
    local descLb = ""
    local clone_descTb = G_clone(descTb)
    for k,v in pairs(clone_descTb) do
    	local name = getlocal(buffEffectCfg[buffKeyMatchCodeCfg[v.buffId]].name)
    	if v.per == 1 then
    		v.value = 100*v.value.."%%"
    	end
    	local str = getlocal("buff_random_des",{name,v.value})
    	if k==1 then
    		descLb = descLb..str
    	else
    		descLb = descLb..","..str
    	end
    end
    return descLb,descTb
end

--s25隐匿技能的配置回合数，用于战报的文字显示
function planeZjgxVoApi:planeSkillNumS25( lv )
	local num = 1
	if lv then
		local lvinfo = self:getNewSkillCfgByLv("s25",lv)
		if lvinfo and lvinfo.shadow then
			num = lvinfo.shadow.num
		end
	end
	return num
end

-- 研究值对应道具的配置
function planeZjgxVoApi:getStudyPointProp()
	local key = self:getNewSkillCfg("planSkillPoint")
	return key
end

--战机革新主动技能激活后部分弹板
function planeZjgxVoApi:showPlaneSkillTreeActiveSmallDialog(sid,layerNum,callback,reward)
    require "luascript/script/game/scene/gamedialog/plane/planeSkillTreeActiveSmallDialog"
    planeSkillTreeActiveSmallDialog:showPlaneSkillTreeActiveSmallDialog(sid,layerNum,callback,reward)
end

-- 购买并使用研究值道具
function planeZjgxVoApi:buyStudyProp(callback,layerNum, propKey)
    local pid=tonumber(RemoveFirstChar(propKey))
	local costGemsOne=tonumber(propCfg[propKey].gemCost)

	local function realUseProp(buyFlag)
        local function useNumProps(num) -- 使用道具
        	local function useProp()
            	local function callbackUseProc(fn,data)
		      		local ret,sData=base:checkServerData(data)
	                if ret==true then
	                	--刷新研究值数据
	                	self:initData(sData.data)
	       				if buyFlag==1 then
	       					--统计购买物品
	        				statisticsHelper:buyItem(propKey,propCfg[propKey].gemCost,num,propCfg[propKey].gemCost)
	       				end
				        --统计使用物品
				        statisticsHelper:useItem(propKey,num)
	                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("use_prop_success",{getlocal(propCfg[propKey].name)}),28)
	              
	                    if callback then
	                    	callback()
	                    end
	                end
	            end
				socketHelper:useProc(pid,buyFlag,callbackUseProc,nil,nil,num)
        	end
        	if buyFlag==1 then
        		local costGems=num*propCfg[propKey].gemCost
				local popKey="plskill.buy.study"

				local tipStr = getlocal("buyAndUsePropStr",{costGems,getlocal(propCfg[propKey].name)})

				-- 今日不再提示的处理
				-- local function secondTipFunc(sbFlag)
		        --     local sValue=base.serverTime .. "_" .. sbFlag
		        --     G_changePopFlag(popKey,sValue)
		        -- end
			    -- if G_isPopBoard(popKey) then 
            	-- 	G_showSecondConfirm(layerNum,true,true,getlocal("dialog_title_prompt"),getlocal("buyAndUsePropStr",{costGems,getlocal(propCfg[propKey].name)}),true,useProp,secondTipFunc)
				-- 	do return end
				-- else
				-- 	useProp()
				-- end
				
				smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),useProp,getlocal("dialog_title_prompt"), tipStr,nil,layerNum+1,nil,nil,nil,getlocal("confirm"))
        	else
				useProp()
        	end
        end
        if buyFlag==1 then --批量购买并使用
			local prop1=propCfg[propKey]
			local itemData={p={}}
			itemData.p[propKey]=1
			local itemTb=FormatItem(itemData,false)
			local costTb = {}
			costTb["gem"] = costGemsOne

            -- 可以购买的道具数量
            local canBuyNum = math.floor(playerVoApi:getGems()/costGemsOne)

            -- 批量购买的弹板
            -- smallDialog:showBuyPropsDialogWithSlider(layerNum,itemTb[1],costTb,useNumProps,math.min(canBuyNum, 99))
			G_showNewPropsBuyWithSliderSD(layerNum,getlocal("dialog_title_prompt"),itemTb[1],costTb,useNumProps,math.min(canBuyNum, 99),nil,nil)
		else --批量使用
       	 	bagVoApi:showBatchUsePropSmallDialog(propKey,layerNum,useNumProps)
        end
	end
	local ownNum=bagVoApi:getItemNumId(pid)
	if ownNum>0 then --使用道具
		realUseProp()
	else --弹出购买二次确认
    	if playerVoApi:getGems()<costGemsOne then --购买金币不足
    		local function buyGems()
				G_goToDialog("gb",layerNum,true)
    		end
			smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("ac_xrqd_lab24",{costGemsOne}), nil, layerNum)
    	else
			realUseProp(1) --购买并使用
    	end
	end
end

-- 购买升级技能道具
function planeZjgxVoApi:buyUpgradeProp(callback,layerNum, _pid, closeFunc)
	local prop1=propCfg[_pid]
	local _price = prop1.gemCost
	if playerVoApi:getGems() < _price then
		local function buyGems()
			G_goToDialog("gb",layerNum,true)
			if closeFunc then
				closeFunc()
			end
		end
		smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("ac_xrqd_lab24",{_price}), nil, layerNum)
		do return end
	end
	local function touchBuy(num)
		local function realBuy()
			local function callbackBuyprop(fn, data)
				if base:checkServerData(data) == true then
					--统计购买物品
					statisticsHelper:buyItem(_pid, _price, 1, _price)
					-- 购买成功提示
					smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("buyPropPrompt", {getlocal(prop1.name)}), 28)

					local getAward = {p={}}
					getAward.p[_pid]=num
					
					FormatItem2(getAward, false, true)

					if callback then
						callback()
					end
				end
			end
			socketHelper:buyProc(RemoveFirstChar(_pid), callbackBuyprop, num)
		end
		local costGems = num * _price
		local tipStr = getlocal("championshipWar_second_tip_des", {costGems})
		smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),realBuy,getlocal("dialog_title_prompt"), tipStr,nil,layerNum+1,nil,nil,nil,getlocal("confirm"))
	end

	local itemData={p={}}
	itemData.p[_pid]=1
	local itemTb=FormatItem(itemData,false)
	local costTb = {}
	costTb["gem"] = _price

	-- 可以购买的道具数量
	local canBuyNum = math.floor(playerVoApi:getGems()/_price)

	-- 批量购买的弹板
	-- smallDialog:showBuyPropsDialogWithSlider(layerNum,itemTb[1],costTb,touchBuy,math.min(canBuyNum, 99))
	G_showNewPropsBuyWithSliderSD(layerNum,getlocal("dialog_title_prompt"),itemTb[1],costTb,touchBuy,math.min(canBuyNum, 99),nil,nil)
end

-- 战机革新主界面
function planeZjgxVoApi:showMainDialog(layerNum)
	local function show()
		require "luascript/script/game/scene/gamedialog/planeZjgx/planeZjgxDialog"
		local td=planeZjgxDialog:new()
		local tbArr=nil
		local vd=td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("plane2_sub_title3"),true,layerNum)

		sceneGame:addChild(vd,layerNum)
	end
	show()
end

-- 研究技能小弹板
function planeZjgxVoApi:showStudySD(layerNum, sid, titleStr, parent, callBack)
	require "luascript/script/game/scene/gamedialog/planeZjgx/planeSkillStudyDialog"
	local td = planeSkillStudyDialog:new()
	local params = {layerNum = layerNum, parent=parent, closeCallBack = callBack, titleStr = titleStr, width = 540, height = 720, dataTb={sid=sid}}
	td:init(params)
end

-- 技能详情小弹板
function planeZjgxVoApi:showSkillDetailSD(layerNum, sid, titleStr)
	require "luascript/script/game/scene/gamedialog/planeZjgx/planeSkillDetailDialog"
	local td = planeSkillDetailDialog:new()
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 730, dataTb={sid=sid}}
	td:init(params)
end

-- 战机革新设置死斗防守阵容界面
function planeZjgxVoApi:showSetFormationDialog(layerNum, callBack)
	require "luascript/script/game/scene/gamedialog/planeZjgx/planeZjgxDFSetFormationDialog"
	local td=planeZjgxDFSetFormationDialog:new(callBack)
	local vd=td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("ac_hglx_lb3"),true,layerNum)
	sceneGame:addChild(vd,layerNum)
end