acHhzfMapBuildingInfoSd2=smallDialog:new()

--param type: 面板类型, 1是自己, 2是玩家, 3是矿点  4是入侵军
--param data: 数据, 坐标 ID等
function acHhzfMapBuildingInfoSd2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.dialogWidth=508
	self.dialogHeight=480
	self.thisW=self.dialogWidth
	self.thisH=self.dialogHeight

	G_ap("public/newNearSearchImage")
	G_ap("boatImage/worldMap/worldMapBtn")
	return nc
end

--因为要释放图片，所以重写realclose方法
function acHhzfMapBuildingInfoSd2:dispose()
	base:removeFromNeedRefresh(self)

	if self.timeLb then
		self.timeLb:removeFromParentAndCleanup(true)
		self.timeLb = nil
	end
	if self.timeLb2 then
		self.timeLb2:removeFromParentAndCleanup(true)
		self.timeLb2 = nil
	end
	if self.wcAttBtn then
		self.wcAttBtn:removeFromParentAndCleanup(true)
		self.wcAttBtn = nil
	end
	if self.disposeTimeLb then
		self.disposeTimeLb:removeFromParentAndCleanup(true)
		self.disposeTimeLb = nil
	end
	self.sjName = nil
	self.data = nil

	G_rp("public/newNearSearchImage")
	G_rp("boatImage/worldMap/worldMapBtn")
end

function acHhzfMapBuildingInfoSd2:init(layerNum, cellData, isDiaoLuo, detailInfo)
    self.isTouch=nil
    layerNum = layerNum + 1
	self.layerNum=layerNum
	self.data = cellData
	self.isDiaoLuo = isDiaoLuo
	self.detailInfo = detailInfo

	if cellData.type==1 or isDiaoLuo==true or cellData.type==4 then
		self.dialogHeight=400
		self.thisH=400
	end

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_hhzf_fight_info_bkg.png", CCRect(266, 100, 1, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(self.thisW, self.thisH)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))

	-- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)
	
	local titleStr = getlocal("ac_hhzf_map_islane_"..self.data.type)
	local titleLb=GetTTFLabelWrap(titleStr,G_getLS(25,20),CCSizeMake(280,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
	titleLb:setAnchorPoint(ccp(1,0.5))
	titleLb:setPosition(ccp(self.dialogWidth-40,self.dialogHeight-32))
	dialogBg:addChild(titleLb,1)
    
    -- 起始x坐标
	local startPosX = 28
	local posY=dialogBg:getContentSize().height-60
	-- 头像图片
	local baseSp
	local picName = self:getBasePic(self.data)
	local pos = ccp(130,self.dialogHeight-70)
	if isDiaoLuo==true then
		G_addSp(dialogBg, ccp(pos.x-30, pos.y), "ac_hhzf_item_p4.png", {anchorCcp=ccp(0.5,0.5), childNum=1, scale=1.8})
	elseif self.data.type==1 then --野怪
        G_addSp(dialogBg, pos, picName, {anchorCcp=ccp(0.5,0.5), childNum=1})
    elseif self.data.type==2 or self.data.type==3 then --矿井
        local baseSp = G_addSp(dialogBg, pos, picName, {anchorCcp=ccp(0.5,0.5), childNum=1})
        if self.data.type==3 or self.data.protect>0 then --保护矿井
            G_addSp(baseSp, ccp(G_getW(baseSp)*0.5-30, G_getH(baseSp)*0.5), "ac_hhzf_map_protect.png", {anchorCcp=ccp(0.5,0.5), childNum=2, tag=2003})
        end
    elseif self.data.type==4 then
    	G_addSp(dialogBg, pos, picName, {anchorCcp=ccp(0.5,0.5), childNum=1})
    elseif self.data.type==5 then --限时矿井
        G_addSp(dialogBg, pos, picName, {anchorCcp=ccp(0.5,0.5), childNum=1})
    end

	-- 等级
	local level = tonumber(self.data.level)
	local lStr = G_LV()..level
	if self.data.type==4 then
		lStr = G_LV().."99"
	end
	fontSize = G_getLS(20,18)
	local levelLb = GetTTFLabel(lStr,fontSize)
	levelLb:setAnchorPoint(ccp(1,0.5))
	levelLb:setPosition(ccp(self.dialogWidth-30,self.dialogHeight-120))
	dialogBg:addChild(levelLb,1)
	local levelLb2 = GetTTFLabel(getlocal("RankScene_level"),fontSize)
	levelLb2:setAnchorPoint(ccp(1,0.5))
	levelLb2:setPosition(ccp(self.dialogWidth-125,self.dialogHeight-120))
	dialogBg:addChild(levelLb2,1)

	-- 坐标文字
	local posFontLb = GetTTFLabel(getlocal("city_info_coordinate"),fontSize)
	posFontLb:setAnchorPoint(ccp(1,0.5))
	posFontLb:setPosition(ccp(self.dialogWidth-125,self.dialogHeight-90))
	dialogBg:addChild(posFontLb)
	-- 坐标数值
	local posLb=GetTTFLabel(getlocal("city_info_coordinate_style",{self.data.x,self.data.y}),fontSize)
	posLb:setAnchorPoint(ccp(1,0.5))
	posLb:setPosition(ccp(self.dialogWidth-30,self.dialogHeight-90))
	dialogBg:addChild(posLb)

	if isDiaoLuo==true then
		levelLb:setString("")
		levelLb2:setString("")
		posFontLb:setPositionY(G_getPy(posFontLb)-20)
		posLb:setPositionY(G_getPy(posLb)-20)
		titleLb:setString(getlocal("ac_hhzf_map_fight_drop_res_title2"))
	end

	if self.data.type==1 then
		self:initMonsterInfo()
	elseif isDiaoLuo==true then
		self:initDiaoLuoInfo()
	elseif self.data.type==4 then
		self:initWC(detailInfo)
	else
		self:initResInfo(detailInfo)
	end
	self:initBtn()
	
	self:tick()
	base:addNeedRefresh(self)
end

-- 设置部队界面
function acHhzfMapBuildingInfoSd2:showSetTroops(isShiQu)
	-- local vo = acHhzfVoApi:getAcVo()
	-- local cfg = acHhzfVoApi:getCfg()
	-- local cacheTroopsInfo = {fightSt=vo.ast, troopsTb={{999,999,999,999,999,999},{1,1,1,1,1,1},{999999999,999999999,999999999,999999999,999999999,999999999}}}
	-- -- 默认是战斗外设置的部队数量，如果保存了临时队列，修改当前数量
	-- if cacheTroopsInfo.fightSt==vo.ast then
	-- 	local troopType = G_FIGHT_TYPE_hhzfb1
	--     for tIdx = 1, 3, 1 do
	--     	local troopsTb = tankVoApi:getTanksTbByType(troopType+tIdx-1)
	--         for k, v in pairs(troopsTb) do
 --                local tid=(tonumber(v[1]) or tonumber(RemoveFirstChar(v[1])))
 --                local num=tonumber(cacheTroopsInfo.troopsTb[tIdx][k])
 --                tankVoApi:setTanksByType(troopType+tIdx-1,k,tid,num)
 --            end
	--     end
	-- end

	acHhzfFightVoApi:getUserInfo(function()
		local vo = acHhzfVoApi:getAcVo()
	    local troopsTb = vo.tinfo and vo.tinfo.troops
	    G_ap("public/crossDrill/crossDrillImage1")
	    G_ap("public/crossDrill/crossDrillImage2")
	    require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfSetTroopDialog2"
	    local td=acHhzfSetTroopDialog2:new(self.data, self, isShiQu)
	    local tabStr = {getlocal("world_war_sub_title22"),getlocal("world_war_sub_title23"),getlocal("world_war_sub_title24")}
	    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabStr,nil,nil,getlocal("fleetCard"),nil,self.layerNum+2)
	    sceneGame:addChild(dialog,self.layerNum+1)
	    self:close()
	end)
end

function acHhzfMapBuildingInfoSd2:initWC(detailInfo)
	local vo = acHhzfVoApi:getAcVo()

	self.sjName = getlocal("alliance_info_content") --守军名字
	if self.data.oid>0 then
		self.sjName = self.data.name=="" and detailInfo.tnickname or self.data.name
	end

	local titleBkg1 = G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-230), "ac_hhzf_fight_info_title_bkg.png", {anchorCcp=ccp(0.5,0.5)})
	G_addLb(titleBkg1, G_getC(titleBkg1), getlocal("ac_hhzf_map_islane_sd_sbNam9"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=3, fColor=ccc3(243,209,92)})
	
	G_addLb(self.bgLayer, ccp(self.thisW*0.5, self.thisH-280), getlocal("ac_hhzf_map_islane_sd_sbNam10", {self.sjName}), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=3})
	self.timeLb = G_addLb(self.bgLayer, ccp(self.thisW*0.5, self.thisH-320), "", G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=3, fColor=ccc3(243,209,92)})

	self.timeLb2 = G_addLb(self.bgLayer, ccp(self.thisW*0.5, self.thisH-350), "", G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=3, fColor=ccc3(243,209,92)})
end

function acHhzfMapBuildingInfoSd2:initMonsterInfo()
	local titleBkg1 = G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-180), "ac_hhzf_fight_info_title_bkg.png", {anchorCcp=ccp(0.5,0.5)})
	G_addLb(titleBkg1, G_getC(titleBkg1), getlocal("ac_hhzf_map_islane_sd_title3"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=3, fColor=ccc3(243,209,92)})

	local iconSp = G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-260), "ac_hhzf_item_p4.png", {anchorCcp=ccp(0.5,0.5)})
	local cfg = acHhzfVoApi:getCfg().mapElemtList
	local tlist = cfg[self.data.type]
	if tlist then
		local lList=tlist[self.data.level]
		if lList then
			G_addLb(iconSp, ccp(G_getW(iconSp)*0.5, 0), FormatNumber(lList.fm), 25, {anchorCcp=ccp(0.5,1)})
		end
	end
	
end

function acHhzfMapBuildingInfoSd2:initDiaoLuoInfo()
	local titleBkg1 = G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-180), "ac_hhzf_fight_info_title_bkg.png", {anchorCcp=ccp(0.5,0.5)})
	G_addLb(titleBkg1, G_getC(titleBkg1), getlocal("ac_hhzf_map_islane_sd_title3"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=3, fColor=ccc3(243,209,92)})

	G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-260), "ac_hhzf_item_p4.png", {anchorCcp=ccp(0.5,0.5)})
end

function acHhzfMapBuildingInfoSd2:initResInfo(detailInfo)
	local vo = acHhzfVoApi:getAcVo()
	local cfg = acHhzfVoApi:getCfg()
	local info = self.data
	local kcfg = cfg.mapElemtList[info.type][math.max(info.level, 1)]
	local clNum = kcfg.m - info.rob --储量
	local cjSpeed = kcfg.p --采集速度
	local cjTime = G_formatActiveDate(math.ceil(clNum/cjSpeed)) --采集时间
	local troopsTb = info.troopsTb --矿点守军
	local hasTroops = SizeOfTable(troopsTb)>0

	local titleBkg1 = G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-180), "ac_hhzf_fight_info_title_bkg.png", {anchorCcp=ccp(0.5,0.5)})
	G_addLb(titleBkg1, G_getC(titleBkg1), getlocal("mine_base_output"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=3, fColor=ccc3(227,139,105)})

	G_addSp(self.bgLayer, ccp(60, self.thisH-260), "ac_hhzf_item_p4.png", {anchorCcp=ccp(0.5,0.5)})
	local clLb = G_addLb(self.bgLayer, ccp(120, self.thisH-220), getlocal("ac_hhzf_map_islane_sd_sbNam3", {FormatNumber(clNum), math.ceil((1-info.rob/kcfg.m)*100)}), G_getLS(20,18), {anchorCcp=ccp(0,0.5), childNum=3})
	local speedLb = G_addLb(self.bgLayer, ccp(120, self.thisH-260), getlocal("ac_hhzf_map_islane_sd_sbNam4", {cjSpeed}), G_getLS(20,18), {anchorCcp=ccp(0,0.5), childNum=3})
	self.timeLb = G_addLb(self.bgLayer, ccp(120, self.thisH-300), getlocal("ac_hhzf_map_islane_sd_sbNam5", {cjTime}), G_getLS(20,18), {anchorCcp=ccp(0,0.5), childNum=3})
	-- 有玩家驻守的
	if detailInfo and detailInfo.resource and info.oid>0 then
		local st = detailInfo.resource.gts or 0 --玩家采集开始时间
		local et = detailInfo.resource.ges or 0 --玩家采集结束时间

		if info.oid == playerVoApi:getUid() then
			cjTime = G_formatActiveDate(et - base.serverTime)
			self.timeLb:setString(getlocal("ac_hhzf_map_islane_sd_sbNam6", {cjTime}))
		else
			cjTime = G_formatActiveDate(base.serverTime - st)
			self.timeLb:setString(getlocal("ac_hhzf_map_islane_sd_sbNam5", {cjTime}))
		end
	end

	local titleBkg2 = G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-350), "ac_hhzf_fight_info_title_bkg.png", {anchorCcp=ccp(0.5,0.5)})
	G_addLb(titleBkg2, G_getC(titleBkg2), getlocal("ac_hhzf_map_islane_sd_title2"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=3, fColor=ccc3(227,139,105)})

	local sjName = "" --守军名字
	if info.oid==0 and hasTroops==false and info.type~=5 then
		-- 未被攻打过的
		sjName = getlocal("ac_hhzf_map_islane_sd_sbName")..info.level
	elseif hasTroops==true then
		-- 被打过的有残存守军的
		sjName = getlocal("ac_hhzf_map_islane_sd_sbName")..info.level
	elseif info.oid==-1 or (info.type==5 and tonumber(info.oid)==0) then
		-- 被打过无守军的
		sjName = getlocal("ac_hhzf_map_islane_sd_sbNam2")
	elseif info.oid>0 then
		sjName = info.name=="" and detailInfo.tnickname or info.name
	end
	self.sjName = sjName
	G_addLb(self.bgLayer, ccp(self.thisW*0.5, self.thisH-400), getlocal("ac_hhzf_map_islane_sd_sbTitle", {sjName}), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=3})

	if info.type==5 then
		local timeStr = G_formatActiveDate(self.data.protect-base.serverTime)
		self.disposeTimeLb = G_addLb(self.bgLayer, ccp(self.thisW*0.5, self.thisH-430), getlocal("ac_hhzf_map_islane_sd_sbNam8", {timeStr}), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=3})
	end
end

function acHhzfMapBuildingInfoSd2:tick()
	if self.data and self.data.type==4 and self.wcAttBtn and self.timeLb then
		local cfg = acHhzfVoApi:getCfg()
		local vo = acHhzfVoApi:getAcVo()
		local timeNum = vo.ast+cfg.bulidUnlockTime -base.serverTime
		local cdNum = base.serverTime - (vo.mapdata.at or 0)
		if timeNum>0 then
			self.wcAttBtn:setEnabled(false)
			self.timeLb:setString(getlocal("ac_hhzf_map_islane_sd_sbNam11", {G_formatActiveDate(timeNum)}))
		elseif cdNum<cfg.loseCD then
			self.wcAttBtn:setEnabled(false)
			self.timeLb:setString(getlocal("ac_hhzf_fight_wc_fail_cd", {G_formatActiveDate(cfg.loseCD-cdNum)}))
		else
			self.wcAttBtn:setEnabled(true)
			self.timeLb:setString("")
		end
	elseif self.data and self.data.type==5 and self.disposeTimeLb then
		local timeStr = G_formatActiveDate(self.data.protect-base.serverTime)
		self.disposeTimeLb:setString(getlocal("ac_hhzf_map_islane_sd_sbNam8", {timeStr}))
	end
	if self.data and self.data.type==4 and self.timeLb2 and self.detailInfo then
		local gtsTime = self.detailInfo.resource and self.detailInfo.resource.wkts
		if gtsTime then
			self.timeLb2:setString(getlocal("ac_hhzf_fight_rank_lb3", {G_formatActiveDate(base.serverTime-gtsTime)}))
			if self.timeLb:getString()=="" then
				self.timeLb2:setPositionY(self.thisH-320)
			else
				self.timeLb2:setPositionY(self.thisH-350)
			end
		else
			self.timeLb2:setString("")
		end
	end
	if self.data and (self.data.type==2 or self.data.type==3 or self.data.type==5) and isDiaoLuo~=true and detailInfo and detailInfo.resource and self.data.oid>0 and self.timeLb then
		local st = detailInfo.resource.gts or 0 --玩家采集开始时间
		local et = detailInfo.resource.ges or 0 --玩家采集结束时间

		local lastTime = 0
		if self.data.oid == playerVoApi:getUid() then
			lastTime = et - base.serverTime-1
			cjTime = G_formatActiveDate(lastTime)
			self.timeLb:setString(getlocal("ac_hhzf_map_islane_sd_sbNam6", {cjTime}))
		else
			lastTime = base.serverTime - st-1
			cjTime = G_formatActiveDate(lastTime)
			self.timeLb:setString(getlocal("ac_hhzf_map_islane_sd_sbNam5", {cjTime}))
		end
		if lastTime<=1 then
			self:close()
		end
	end
end

-- 获取基地皮肤图片的名称
function acHhzfMapBuildingInfoSd2:getBasePic(info)
    local type = info.type
    if type==1 then --野怪
        return "ac_hhzf_ui_build1_lv"..info.level..".png"
    elseif type==2 then --矿井
        return "ac_hhzf_ui_build2_lv"..info.level..".png"
    elseif type==3 then --保护矿井
        return "ac_hhzf_ui_build2_lv"..info.level..".png"
    elseif type==4 then --中心建筑
        return "ac_hhzf_ui_build4.png"
    elseif type==5 then --限时矿井
        return "ac_hhzf_ui_build5.png"
    end
end

function acHhzfMapBuildingInfoSd2:initBtn(dialogBg)
	local cfg = acHhzfVoApi:getCfg()
	local cNum = 6
	-- 侦察按钮
	local function zhenChaFun()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end

		local vo = acHhzfVoApi:getAcVo()
		local cfg = acHhzfVoApi:getCfg()
		local kcfg = cfg.mapElemtList[self.data.type][math.max(self.data.level, 1)]
		local troopsTb = self.data.troopsTb --矿点守军

		local tmpData = {}
		tmpData.stateStr = getlocal("ac_hhzf_fight_report_lb1", {getlocal("ac_hhzf_map_islane_"..self.data.type), self.data.type==4 and "99" or self.data.level, self.data.x, self.data.y})
        tmpData.troop = self.data.troopsTb or {}
        if self.detailInfo and self.detailInfo.defendShip then
			tmpData.troop =  self.detailInfo.defendShip or {}
		end
        if SizeOfTable(tmpData.troop)<1 and kcfg.tp then
        	for k,v in pairs(kcfg.tp) do
        		table.insert(tmpData.troop, {v, kcfg.a})
        	end 
        end
	    if self.data.type==2 or self.data.type==3 or self.data.type==5 then
			if self.data.oid>0 then
				local cjTime = base.serverTime-self.detailInfo.resource.gts
				local getResNum = math.min(cjTime*self.detailInfo.resource.p, self.detailInfo.resource.maxRes)
				tmpData.defName = getlocal("ac_hhzf_fight_report_lb2", {self.sjName})
				tmpData.timeStr = getlocal("ac_hhzf_fight_report_lb3", {G_formatActiveDate(cjTime)})
				tmpData.getNumLb = getlocal("ac_hhzf_fight_report_lb5", {getResNum})
			end
			local clNum = kcfg.m - self.data.rob --储量
			tmpData.resNumLb = getlocal("ac_hhzf_fight_report_lb4", {clNum})
		elseif self.data.type==4 then
			local nameStr = self.sjName or ""
			if nameStr=="" then
				nameStr = getlocal("ac_hhzf_fight_log_lb12")
			end
			tmpData.defName = getlocal("ac_hhzf_map_islane_sd_sbNam10", {nameStr})
	    end


        require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfMapIslandInfoSD"
	    local td=acHhzfMapIslandInfoSD:new()
	    td:init(self.layerNum,tmpData)
	    self:close()
	end
	local function showBtn_zhenCha(bx)
		G_addBtn(self.bgLayer, self.layerNum, ccp(bx, 0), "", "newBtn_lookAt.png", "newBtn_lookAt.png", zhenChaFun, {anchorCcp=ccp(0.5,0.5), childNum=cNum+1, touchNum=5, lbTag=1136})
	end

	local function showBtn_xiangQing(bx)
		G_addBtn(self.bgLayer, self.layerNum, ccp(bx, 0), "", "newBtn_lookAt2.png", "newBtn_lookAt2.png", zhenChaFun, {anchorCcp=ccp(0.5,0.5), childNum=cNum+1, touchNum=5, lbTag=1136})
	end

	-- 攻击
	local function gongJiFun()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end

		if self.data and self.data.type==4 then
			local attack = acHhzfVoApi:getAcVo().attack or {}
		    for k,v in pairs(attack) do
		        if v.targetid and v.targetid[1]==cfg.center[1] and v.targetid[2]==cfg.center[2] and v.bs==nil then
		            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhzf_map_fight_wc_attack_tips"),30)
					return
		        end
		    end
		end

		self:showSetTroops()
	end
	local function showBtn_gongJi(bx)
		local attBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(bx, 0), "", "newBtn_att.png", "newBtn_att.png", gongJiFun, {anchorCcp=ccp(0.5,0.5), childNum=cNum+1, touchNum=5, lbTag=1136})
		if self.data.type==4 then
			self.wcAttBtn = attBtn
		end
	end

	-- 召回
	local function zhaoHuiFun()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		eventDispatcher:dispatchEvent("socket2.hhzf.fight.slotList", {self.data.x, self.data.y})
		self:close()
	end
	local function showBtn_zhaoHui(bx)
		G_addBtn(self.bgLayer, self.layerNum, ccp(bx, 0), "", "ac_hhzf_fight_btn_zhaoHui.png", "ac_hhzf_fight_btn_zhaoHui.png", zhaoHuiFun, {anchorCcp=ccp(0.5,0.5), childNum=cNum+1, touchNum=5, lbTag=1136})
	end

	-- 排行榜
	local function rankFun()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end

		self:close()
        acHhzfVoApi:showFightRankSD(self.layerNum+1, true)
	end
	local function showBtn_rank(bx)
		G_addBtn(self.bgLayer, self.layerNum, ccp(bx, 0), "", "ac_hhzf_fight_btn_rank.png", "ac_hhzf_fight_btn_rank.png", rankFun, {anchorCcp=ccp(0.5,0.5), childNum=cNum+1, touchNum=5, lbTag=1136})
	end

	-- 拾取
	local function shiQuFun()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end

		self:showSetTroops(true)
	end
	local function showBtn_shiQu(bx)
		G_addBtn(self.bgLayer, self.layerNum, ccp(bx, 0), "", "ac_hhzf_fight_btn_shouJi.png", "ac_hhzf_fight_btn_shouJi.png", shiQuFun, {anchorCcp=ccp(0.5,0.5), childNum=cNum+1, touchNum=5, lbTag=1136})
	end

	local btnList = {}
	local function addBtn_zhenCha()
		table.insert(btnList, showBtn_zhenCha)
	end
	local function addBtn_xiangQing()
		table.insert(btnList, showBtn_xiangQing)
	end
	local function addBtn_att()
		table.insert(btnList, showBtn_gongJi)
	end
	local function addBtn_zhaoHui()
		table.insert(btnList, showBtn_zhaoHui)
	end
	local function addBtn_rank()
		table.insert(btnList, showBtn_rank)
	end
	local function addBtn_shiQu()
		table.insert(btnList, showBtn_shiQu)
	end

	if self.isDiaoLuo==true then
		addBtn_shiQu()
	elseif self.data.type==1 then
		-- 野怪 侦察 攻击
		addBtn_zhenCha()
		addBtn_att()
	elseif isDiaoLuo then
		addBtn_shiQu()
	elseif self.data.type==2 or self.data.type==4 or self.data.type==5 then
		-- 矿点
		if self.data.oid==playerVoApi:getUid() then
			-- 自己占领，详情，召回
			addBtn_xiangQing()
			addBtn_zhaoHui()
		elseif self.data.oid>0 then
			-- 别人占领，侦察，攻打
			addBtn_zhenCha()
			if self.data.type==2 and self.data.protect>0 then
			else
				addBtn_att()
			end
		elseif self.data.oid == -1 or self.data.type==5 then
			-- 没人占领, 没有守军
			addBtn_att()
		else
			if self:isGoing() then
				-- 没人占领,自己正在前往
				addBtn_zhenCha()
			else
				-- 没人占领，有守军
				addBtn_zhenCha()
				addBtn_att()	
			end
		end
		if self.data.type==4 then
			addBtn_rank()
		end
	elseif self.data.type==3 then
		-- 矿点
		if self.data.oid==playerVoApi:getUid() then
			-- 自己占领，详情，召回
			addBtn_xiangQing()
			addBtn_zhaoHui()
		elseif self.data.oid>0 then
			-- 别人占领，不显示
		elseif self.data.oid == -1 then
			-- 没人占领, 没有守军
			addBtn_att()
		else
			if self:isGoing() then
				-- 没人占领,自己正在前往
				addBtn_zhenCha()
			else
				-- 没人占领，有守军
				addBtn_zhenCha()
				addBtn_att()	
			end
		end
	end

	local btnLen = #btnList
	if btnLen==1 then
		btnList[1](self.thisW*0.5)
	elseif btnLen == 2 then
		btnList[1](175)
		btnList[2](self.thisW-175)
	elseif btnLen == 3 then
		btnList[1](self.thisW*0.25)
		btnList[2](self.thisW*0.5)
		btnList[3](self.thisW*0.75)
	end
end

-- 是否有部队正在前往
function acHhzfMapBuildingInfoSd2:isGoing()
	return false
end
