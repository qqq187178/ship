-- 活动幽灵船 第1页
acYlcDialogTab1={}

function acYlcDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acYlcDialogTab1:tick()
	local nextTimeStr=acYlcVoApi:getNextRefreshTime()
	if self.nextTimeLb and G_isNull(self.nextTimeLb) == false then
		self.nextTimeLb:setString(getlocal("infoStation_hsx", {nextTimeStr}))
	end
end

function acYlcDialogTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	local vo = acYlcVoApi:getAcVo()
    local cfg = acYlcVoApi:getCfg()

    local bg = G_addSp_noPlist(self.bgLayer, "public/acYlc/acYlc_bg1.jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1), childNum=0})
	self.bg = bg

	local nextTimeStr=acYlcVoApi:getNextRefreshTime()
    self.nextTimeLb=G_addLb(self.bgLayer, ccp(G_SW*0.5, G_SH-205), getlocal("infoStation_hsx", {nextTimeStr}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

    local paramTb = {{},{},{},{},{FormatItem(cfg.pieceNeed)[1].num}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-180), 9, "acYlc_tab1_info", {touchNum=6,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=5})

	self:showAni(bg)
	self:initContent()

	return self.bgLayer
end

function acYlcDialogTab1:refresh(needAni,bossAni)
	self:showAni(self.bg,needAni,bossAni)
	self:initContent()
end

function acYlcDialogTab1:showAni(parent,needAni,bossAni)
	if self.aniNode~=nil then
		self.aniNode:removeFromParentAndCleanup(true)
		self.aniNode=nil
	end
	self.aniNode = CCNode:create()
    self.aniNode:setPosition(G_getW(parent)/2, G_getH(parent)-450)
    parent:addChild(self.aniNode,2)

	local vo = acYlcVoApi:getAcVo()
    local cfg = acYlcVoApi:getCfg()

	local glow = G_addSp(self.aniNode, ccp(0,0), "acYlcAni_radarGlow.png", {anchorCcp=ccp(0.5,0.5), childNum=5})
	local blendFunc = ccBlendFunc:new()
	blendFunc.src = GL_SRC_ALPHA
	blendFunc.dst = GL_ONE
	glow:setBlendFunc(blendFunc)
	glow:setScale(0.85)
	glow:setOpacity(255*0.5)

	local lightScale1 = CCScaleTo:create(1, 1, 1)
	local lightFade1 = CCFadeTo:create(1, 255)
	local lightSpawn1 = CCSpawn:createWithTwoActions(lightScale1, lightFade1)
	local lightScale2 = CCScaleTo:create(1, 0.85, 0.85)
	local lightFade2 = CCFadeTo:create(1, 255*0.5)
	local lightSpawn2 = CCSpawn:createWithTwoActions(lightScale2, lightFade2)
	local lightShowSeq = G_getActionSequence({lightSpawn1, lightSpawn2})
	glow:runAction(CCRepeatForever:create(lightShowSeq))

	local radar = G_addSp(self.aniNode, ccp(0,0), "acYlcAni_radar1.png", {anchorCcp=ccp(0.5,0.5), childNum=4})
	local acRotate = CCRotateBy:create(4,360)
	local repeatForever = CCRepeatForever:create(acRotate)
	radar:runAction(repeatForever)
	radar:setBlendFunc(blendFunc)

	local taskTb = {}
	local BossData
	for k, v in pairs(acYlcVoApi:getTaskTb()) do
		if v[3] == 0 and v[2][1] ~= 4 then
			table.insert(taskTb, v)
		end
		if v[3] == 0 and v[2][1] == 4 then
			BossData = v
		end
	end

	self.taskIconTb = {}
	self.bossIcon = nil
	for k, v in pairs(taskTb) do
		if v and v[2] and v[2][1] then
			local taskType = v[2][1]
			local deg = vo.degTb[k]
			local radius = vo.radiusTb[k]
			local taskCfg = cfg.taskList[v[2][2]]
			local taskPic = "acYlc_taskBg_t"..(taskCfg.quality)..".png"
			local delayTime = ((90-deg) < 0 and (450-deg) or (90-deg))/360*4
			local ccDelay = CCDelayTime:create(delayTime+0)

			local function openTaskSD()
				local function vanishFunc()
					if self.taskIconTb[k] and G_isNull(self.taskIconTb[k]) == false then
						self.taskIconTb[k]:stopAllActions()
						local function showSmoke()
							G_addOneEff(self.taskIconTb[k], ccp(G_getW(self.taskIconTb[k])/2,G_getH(self.taskIconTb[k])/2+12), 9, "acYlcAni_smoke"..taskType.."_", {delay = 0.1, childNum=5,blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true})
						end
						local function remove()
							self.taskIconTb[k]:removeFromParentAndCleanup(true)
							self.taskIconTb[k] = nil
						end
						local ccCallfunc1 = CCCallFunc:create(showSmoke)
						local ccCallfunc2 = CCCallFunc:create(remove)
						local ccFadeTo1 = CCFadeTo:create(0.4,0)
						local delayTime1 = CCDelayTime:create(0.1)
						local delayTime2 = CCDelayTime:create(0.6)
						local spwanp1 = CCSpawn:createWithTwoActions(ccFadeTo1,ccCallfunc1)
						local acArr=CCArray:create()
						acArr:addObject(delayTime1)
						acArr:addObject(spwanp1)
						acArr:addObject(delayTime2)
						acArr:addObject(ccCallfunc2)
						local seq=CCSequence:create(acArr)
						self.taskIconTb[k]:runAction(CCRepeatForever:create(seq))
					end
					if self.parent["acTab2"] and self.parent["acTab2"].refresh then
						self.parent["acTab2"].refresh()
					end
					self:initContent()
				end
				require "luascript/script/game/scene/gamedialog/activityAndNote/acYlcTaskSD"
				local sd=acYlcTaskSD:new()
				sd:init(self.layerNum+1, v,nil,nil,vanishFunc)
			end

			local function func1()
				if needAni and needAni == true then
					G_addOneEff(self.aniNode, ccp(radius*math.cos(math.rad(deg)),radius*math.sin(math.rad(deg))), 9, "acYlcAni_taskShow_", {delay = 0.1, childNum=5,blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true})
					self.taskIconTb[k] = G_addSp(self.aniNode, ccp(radius*math.cos(math.rad(deg)),radius*math.sin(math.rad(deg))), taskPic, {anchorCcp=ccp(0.5,0.5), childNum=4, scale = 0,layerNum = self.layerNum, touchNum = 5, callFun = openTaskSD})
					G_addSp(self.taskIconTb[k], ccp(G_getW(self.taskIconTb[k])/2,G_getH(self.taskIconTb[k])/2+18), "acYlc_taskIcon_t"..taskType..".png", {anchorCcp=ccp(0.5,0.5), childNum=4})
					if v[3] ~= 0 then
					elseif v[1] >= (type(taskCfg.value) == "number" and taskCfg.value or 1) then
						G_addSp(self.taskIconTb[k], ccp(G_getW(self.taskIconTb[k])-20,G_getH(self.taskIconTb[k])-20), "newNumBg.png", {anchorCcp=ccp(0.5,0.5), childNum=4})
					end
				else
				end
				
				local scaleTo = CCScaleTo:create(0.2,1)
				local rotateBy1 = CCRotateBy:create(0.2,-30)
				local rotateBy2 = CCRotateBy:create(0.2,60)
				local rotateBy3 = CCRotateBy:create(0.2,-60)
				local rotateBy4 = CCRotateBy:create(0.2,30)
				local delayTime1 = CCDelayTime:create(3.2)
				local spwanp1 = CCSpawn:createWithTwoActions(scaleTo,rotateBy1)
				local acArr=CCArray:create()
				acArr:addObject(spwanp1)
				-- acArr:addObject(rotateBy1)
				acArr:addObject(rotateBy2)
				acArr:addObject(rotateBy3)
				acArr:addObject(rotateBy4)
				acArr:addObject(delayTime1)
				local seq=CCSequence:create(acArr)
				if self.taskIconTb[k] and G_isNull(self.taskIconTb[k]) == false then
					self.taskIconTb[k]:runAction(CCRepeatForever:create(seq))
				end
			end

			if needAni and needAni == true then
			else
				self.taskIconTb[k] = G_addSp(self.aniNode, ccp(radius*math.cos(math.rad(deg)),radius*math.sin(math.rad(deg))), taskPic, {anchorCcp=ccp(0.5,0.5), childNum=4, scale = 1,layerNum = self.layerNum, touchNum = 5, callFun = openTaskSD})
				G_addSp(self.taskIconTb[k], ccp(G_getW(self.taskIconTb[k])/2,G_getH(self.taskIconTb[k])/2+18), "acYlc_taskIcon_t"..taskType..".png", {anchorCcp=ccp(0.5,0.5), childNum=4})
				if v[3] ~= 0 then
				elseif v[1] >= (type(taskCfg.value) == "number" and taskCfg.value or 1) then
					G_addSp(self.taskIconTb[k], ccp(G_getW(self.taskIconTb[k])-20,G_getH(self.taskIconTb[k])-20), "newNumBg.png", {anchorCcp=ccp(0.5,0.5), childNum=4})
				end
			end

			local ccCallfunc = CCCallFunc:create(func1)
			local sArr = CCArray:create()
			sArr:addObject(ccDelay)
			sArr:addObject(ccCallfunc)
			local sSeq = CCSequence:create(sArr)
			self.aniNode:runAction(sSeq)
		end
	end

	if BossData then
		local function openBossSD()
			local function vanishFunc()
				if self.bossIcon then
					self.bossIcon:stopAllActions()
					local function showSmoke()
						G_addOneEff(self.bossIcon, ccp(G_getW(self.bossIcon)/2,G_getH(self.bossIcon)/2+12), 9, "acYlcAni_smoke2_", {delay = 0.1, childNum=5,blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true})
					end
					local function remove()
						self.bossIcon:removeFromParentAndCleanup(true)
						self.bossIcon = nil
					end
					local ccCallfunc1 = CCCallFunc:create(showSmoke)
					local ccCallfunc2 = CCCallFunc:create(remove)
					local ccFadeTo1 = CCFadeTo:create(0.4,0)
					local delayTime1 = CCDelayTime:create(0.1)
					local delayTime2 = CCDelayTime:create(0.6)
					local spwanp1 = CCSpawn:createWithTwoActions(ccFadeTo1,ccCallfunc1)
					local acArr=CCArray:create()
					acArr:addObject(delayTime1)
					acArr:addObject(spwanp1)
					acArr:addObject(delayTime2)
					acArr:addObject(ccCallfunc2)
					local seq=CCSequence:create(acArr)
					self.bossIcon:runAction(CCRepeatForever:create(seq))
				end
				if self.parent["acTab2"] and self.parent["acTab2"].refresh then
					self.parent["acTab2"].refresh()
				end
				self:initContent()
			end
			require "luascript/script/game/scene/gamedialog/activityAndNote/acYlcBossSD"
			local sd=acYlcBossSD:new()
			sd:init(self.layerNum+1, BossData,nil,nil,vanishFunc)
		end
		if bossAni and bossAni == true then
			G_addOneEff(self.aniNode, ccp(0,-150), 9, "acYlcAni_bossShow_", {delay = 0.1, childNum=5,blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true})
			self.bossIcon = G_addSp(self.aniNode, ccp(0,-170), "acYlc_bossIcon.png", {anchorCcp=ccp(0.5,0.5), childNum=4, scale = 0,layerNum = self.layerNum, touchNum = 5, callFun = openBossSD})
			self.bossIcon:runAction(CCScaleTo:create(0.2,1))
		else
			self.bossIcon = G_addSp(self.aniNode, ccp(0,-170), "acYlc_bossIcon.png", {anchorCcp=ccp(0.5,0.5), childNum=4, scale = 1,layerNum = self.layerNum, touchNum = 5, callFun = openBossSD})
		end
	end

end

function acYlcDialogTab1:initContent()
	if self.rNode~=nil then
		self.rNode:removeFromParentAndCleanup(true)
		self.rNode=nil
	end
	self.rNode = CCNode:create()
    self.rNode:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.rNode,2)

	local vo = acYlcVoApi:getAcVo()
    local cfg = acYlcVoApi:getCfg()

	local taskTb = {}
	for k, v in pairs(acYlcVoApi:getTaskTb()) do
		if v[3] == 0 and v[2][1] ~= 4 then
			table.insert(taskTb, v)
		end
	end

	local bg = G_addSp(self.rNode, ccp(G_SW/2,0), "acYlc_bg2.png", {anchorCcp=ccp(0.5,0), childNum=0})
	G_addLb(bg, ccp(G_getW(bg)/2, G_getH(bg)-144), getlocal("acYlc_lb4"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

	G_addLb(bg, ccp(G_getW(bg)/2, G_getH(bg)+15), getlocal("acYlc_lb2",{#taskTb,cfg.eventlimit}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

	local numbg1 = G_addSp(bg, ccp(G_getW(bg)-20, G_getH(bg)+15), "acYlc_numBg.png", {anchorCcp=ccp(1,0.5)})
	G_addSp(numbg1, ccp(35, G_getH(numbg1)/2+7), FormatItem(cfg.buyTaskProp)[1].pic, {anchorCcp=ccp(1,0.5), childNum=1,scale = 0.6})
	G_addLb(numbg1, getCenterPoint(numbg1), FormatNumber(vo.p1).."/1", G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

	local function openTjlb()
		mainUiQuickBtn:showDailyHappy("tjlb",self.layerNum+1)
		self.parent:close()
	end
	G_addBtn(numbg1, self.layerNum, ccp(G_getW(numbg1)-10, G_getH(numbg1)/2), nil, "acYlc_add.png", "acYlc_add.png", openTjlb, {anchorCcp=ccp(0,0.5),scale=1})

	local function refreshTask()
		if vo.p1 < 1 then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acYlc_lb10",{FormatItem(cfg.buyTaskProp)[1].name}),30,nil)
			return
		end
		local function sureFunc()
			local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.ylc then
					-- worldBaseVoApi:clear()
                	-- worldScene:dispose()
					worldScene:refreshShow()
					vo:initRadius()
                    acYlcVoApi:updateData(sData.data.ylc)
                    self:refresh(true)
                end
            end
            socketHelper:acYlc_refreshall(realSwitchSubTab)
		end
		smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFunc,getlocal("dialog_title_prompt"),getlocal("acYlc_lb3",{FormatItem(cfg.buyTaskProp)[1].name}),nil,self.layerNum+1)
	end
	G_addBtn(numbg1, self.layerNum, ccp(G_getW(numbg1)/2,G_getH(numbg1)+5), nil, "acYlc_refreshBtn.png", "acYlc_refreshBtn.png", refreshTask, {anchorCcp=ccp(0.5,0)})

	local numbg2 = G_addSp(bg, ccp(40, G_getH(bg)-30), "acYlc_numBg.png", {anchorCcp=ccp(0,0.5)})
	G_addSp(numbg2, ccp(25, G_getH(numbg2)/2+3), FormatItem(cfg.pieceNeed)[1].pic, {anchorCcp=ccp(1,0.5), childNum=1,scale = 0.6})
	G_addLb(numbg2, getCenterPoint(numbg2), FormatNumber(vo.p3), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
	G_addBtn(numbg2, self.layerNum, ccp(G_getW(numbg2)-10, G_getH(numbg2)/2), nil, "acYlc_add.png", "acYlc_add.png", openTjlb, {anchorCcp=ccp(0,0.5),scale=1})

	local summonItem = FormatItem(cfg.pieceNeed)[1]
	local BossFlag = false
	for k, v in pairs(acYlcVoApi:getTaskTb()) do
		if v[3] == 0 and v[2][1] ~= 4 then
			table.insert(taskTb, v)
		end
		if v[3] == 0 and v[2][1] == 4 then
			BossFlag = true
		end
	end
	local function summonFunc()
		if BossFlag == true then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acYlc_lb12"),30,nil)
			return
		end
		if vo.p3 < summonItem.num then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_gpsj_lb8",{summonItem.name}),30,nil)
			return
		end
		local function sureFunc()
			local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.ylc then
                    acYlcVoApi:updateData(sData.data.ylc)
                    self:refresh(nil,true)
					worldScene:refreshShow()
                end
            end
            socketHelper:acYlc_call(realSwitchSubTab)
		end
		smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFunc,getlocal("dialog_title_prompt"),getlocal("acYlc_lb5",{summonItem.num,summonItem.name}),nil,self.layerNum+1)
	end
	local btnPic = "acYlc_btn2.png"
	if (BossFlag == true) or (vo.p3 < summonItem.num) then
		btnPic = "acYlc_btn1.png"
	end
	G_addBtn(bg, self.layerNum, ccp(G_getW(bg)/2, 40), nil, btnPic, btnPic, summonFunc, {anchorCcp=ccp(0.5,0.5)})

	G_addSp(bg, ccp(G_getW(bg)/2+5, 55), summonItem.pic, {anchorCcp=ccp(1,0.5), childNum=3,scale = 0.55})
	local numLb1 = G_addLb(bg, ccp(G_getW(bg)/2+5, 55), summonItem.num, 20, {anchorCcp=ccp(0,0.5), childNum=3})
	G_addLb(bg, ccp(G_getW(bg)/2, 25), getlocal("acYlc_lb6"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=3})
	if vo.p3 < summonItem.num then
		numLb1:setColor(G_ColorRed)
	end
	local function checkGatherList()
		armyGatherVoApi:showListDialog(self.layerNum + 1,callBack,G_landType_acYlc_t3)
	end
	G_addBtn(bg, self.layerNum, ccp(G_getW(bg)-10, G_getH(bg)-18), nil, "acYlc_mListBtn.png", "acYlc_mListBtn.png", checkGatherList, {anchorCcp=ccp(1,1),scale=0.99})
end

function acYlcDialogTab1:dispose()
	if self.taskIconTb then
		for k,v in pairs(self.taskIconTb) do
			if v and v.stopAllActions then
				v:stopAllActions()
			end
		end
	end
    self.tv = nil
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

    G_rj("public/acYlc/acYlc_bg1.jpg")
	self = nil
end
