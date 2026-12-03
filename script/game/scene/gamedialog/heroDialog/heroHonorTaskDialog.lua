--将领授勋详情面板
heroHonorTaskDialog={}

function heroHonorTaskDialog:new(hero,parent)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.oldHero=hero
	nc.parent = parent
	nc.taskCfg=heroFeatCfg.heroQuest[hero.hid][hero.productOrder - heroFeatCfg.fusionLimit + 1]
	nc.selTabIdx=nil
	nc.isShow=false
	
	G_ap("boatImage/newUI2/newUI_chapterTask", 1)
	return nc
end

function heroHonorTaskDialog:init(layerNum)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum


	local function honorListener(event,data)
		self:dealWithEvent(event,data)
	end
	self.honorListener=honorListener
	eventDispatcher:addEventListener("hero.honor",honorListener)

    self:initTableView()
    return self.bgLayer
end

function heroHonorTaskDialog:dispose()	
	G_rp("boatImage/newUI2/newUI_chapterTask")
	if(self.mvLayer)then
		self.mvLayer:stopAllActions()
	end
	eventDispatcher:removeEventListener("hero.honor",self.honorListener)
end

-- 0不可点 1只显示 2可操作
function heroHonorTaskDialog:showState()
	local canHonor=heroVoApi:checkCanHonor(self.data)
	local honor1,honor2 = heroVoApi:checkHonored(self.data)
	if honor2 then
		return {1,1,0}
	elseif honor1 then
		if canHonor then
			return {1,2,0}
		end
		return {1,0,0}
	else
		return {2,0,0}
	end
end

function heroHonorTaskDialog:refresCfg()
	local honor1,honor2 = heroVoApi:checkHonored(self.data)
	local taskCfg1
	local taskCfg2
	if honor2 then
		taskCfg1=heroFeatCfg.heroQuest[self.data.hid][self.data.productOrder-2 - heroFeatCfg.fusionLimit + 1]
		taskCfg2=heroFeatCfg.heroQuest[self.data.hid][self.data.productOrder-1 - heroFeatCfg.fusionLimit + 1]
	elseif honor1 then
		taskCfg1=heroFeatCfg.heroQuest[self.data.hid][self.data.productOrder-1 - heroFeatCfg.fusionLimit + 1]
		taskCfg2=heroFeatCfg.heroQuest[self.data.hid][self.data.productOrder - heroFeatCfg.fusionLimit + 1]
	else
		taskCfg1=heroFeatCfg.heroQuest[self.data.hid][self.data.productOrder - heroFeatCfg.fusionLimit + 1]
	end

	if self.selTabIdx==nil then
		if honor1==false or (honor2~=true and heroVoApi:checkCanHonor(self.data)==false) then
			self.selTabIdx=1
		else
			self.selTabIdx=2
		end
	end

	if self.selTabIdx==1 then
		self.taskCfg=taskCfg1
	elseif self.selTabIdx==2 then
		self.taskCfg=taskCfg2
	end
end

function heroHonorTaskDialog:initTableView()

	if self.panel and not tolua.isnull(self.panel) then
        self.panel:removeFromParentAndCleanup(true)
    end
    self.panel = CCNode:create()
    self.panel:setAnchorPoint(ccp(0, 0))
    self.panel:setContentSize(CCSizeMake(G_SW,G_SH))
    self.panel:setPosition(0, 0)
    self.bgLayer:addChild(self.panel)

	local heroVo=heroVoApi:getHeroByHid(self.oldHero.hid)
	self.data=heroVo
	local honor1,honor2 = heroVoApi:checkHonored(heroVo)

	local function tabFun(a,b,tag)
        if self:showState()[tag]==0 then
            do return end
        end

        self.selTabIdx=tag
        self:refreshData()
   end
	self:refresCfg()
   for i=1,2 do
       local pic1,pic2="hero_honor_tab1.png","hero_honor_tab2.png"
       local sx=90+230*(i-1)
       local sy=G_SH-210
       if i~=self.selTabIdx then
           local sp1=G_addSp(self.panel, ccp(sx, sy), pic1, {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, touchNum=2, callFun=tabFun, tag=i})
           G_addLb(sp1, G_getC(sp1), getlocal("newUI_hero_honor_smallTab"..i), G_getLS(20,16), {anchorCcp=ccp(0.5, 0.5)})
        else
            local sp2=G_addSp(self.panel, ccp(sx, sy), pic2, {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, touchNum=2, callFun=tabFun, tag=i})
            G_addLb(sp2, G_getC(sp2), getlocal("newUI_hero_honor_smallTab"..i), G_getLS(20,16), {anchorCcp=ccp(0.5, 0.5)})
         
        end
   end

    -- self:refresCfg()
	self:initIcon()
	self:initTask()
end

function heroHonorTaskDialog:initIcon()
	local sy=G_SH-230
	local heroVo=G_clone(self.data)
	local honor1,honor2 = heroVoApi:checkHonored(self.data)
	if honor2 then
		heroVo.productOrder=heroVo.productOrder-1
	end
	local heroBkg=heroVoApi:getHeroIcon2(heroVo.hid, heroVo.productOrder, self.panel)
	heroBkg:setAnchorPoint(ccp(0.5,1))
	heroBkg:setPosition(G_SW*0.25, sy)
	heroBkg:setScale(0.8)

	G_addSp(self.panel, ccp(G_SW*0.5, sy-80), "hero_arrow.png", {anchorCcp=ccp(0.5,0.5)})

	heroVo.level=heroCfg.heroLevel[heroVo.productOrder + 1]
	local heroBkg=heroVoApi:getHeroIcon2(heroVo.hid, heroVo.productOrder+1, self.panel)
	heroBkg:setAnchorPoint(ccp(0.5,1))
	heroBkg:setPosition(G_SW*0.75, sy)
	heroBkg:setScale(0.8)
end

function heroHonorTaskDialog:initTask()
	self.cellHeight=110
	local flag=false
	for k,v in pairs(self.taskCfg) do
		if(v[1]==self.data.taskID)then
			self.curStep=k
			flag=true
			break
		end
	end
	if(flag==false)then
		self.curStep=1
	end
	-- local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("equipBg_gray.png",CCRect(30,30,40,40),function ( ... )end)
	-- tvBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 50,G_VisibleSizeHeight - 440))
	-- tvBg:setAnchorPoint(ccp(0,0))
	-- tvBg:setPosition(25,105)
	-- self.panel:addChild(tvBg)
	if(self.data.taskID == -100)then
		self.curStep=5
	end

	local onlyShow=self:showState()[self.selTabIdx]==1

	if onlyShow then
       self.curStep=5
    end

	local function callback(...)
		return self:eventHandler(...)
	end
	local hd= LuaEventHandler:createHandler(callback)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH-500),nil)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	self.tv:setAnchorPoint(ccp(0,0))
	self.tv:setPosition(ccp(0,80))
	self.panel:addChild(self.tv)
	
	if onlyShow then
       do return end
    end

	local function onClick()
		self:clickBtn(1)
	end
	local function onClick2()
		self:clickBtn(2)
	end
	local btn2V = false
	local btnFinish = false
	local bntAddx=0
	if(heroVoApi:getCurrentHonorHero()~=nil and heroVoApi:getCurrentHonorHero().hid==self.data.hid)then
		bntAddx=140
		if(self.curStep==#self.taskCfg and self.data.taskProceed>=self.taskCfg[#self.taskCfg][2])then
			self.taskBtnItem=GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",onClick,nil,getlocal("hero_honor_doHonor"),22,518)
			btn2V = true
		else
			self.taskBtnItem=GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",onClick,nil,getlocal("dailyTaskCancel"),22,518)
			btnFinish = true
		end
	else
		self.taskBtnItem=GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",onClick,nil,getlocal("daily_scene_get"),22,518)
	end
	self.taskBtn=CCMenu:createWithItem(self.taskBtnItem)
	self.taskBtn:setPosition(ccp(G_VisibleSizeWidth/2+bntAddx,40))
	self.taskBtn:setTouchPriority(-(self.layerNum-1)*20-3)
	self.panel:addChild(self.taskBtn)
	self.taskBtn:setVisible(heroVoApi:checkCanHonor(self.data))

	self.taskBtnItem2=GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",onClick2,nil,getlocal("dailyTaskCancel"),22,519)
	

	self.taskBtn2=CCMenu:createWithItem(self.taskBtnItem2)
	self.taskBtn2:setPosition(ccp(G_VisibleSizeWidth/2-140,40))
	self.taskBtn2:setTouchPriority(-(self.layerNum-1)*20-3)
	self.panel:addChild(self.taskBtn2)
	self.taskBtn2:setVisible(btn2V)



	--一键完成
    local function gotoFinish(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local flag=false--将魂和资质任务必须自己完成,是否有未完成的将魂和资质任务
		for k,v in pairs(self.taskCfg) do
			if v[1] == "t1" or v[1]=="t9" then
				if self.curStep < k or (self.curStep == k and self.data.taskProceed < v[2]) then
					flag=true
					break
				end
			end
		end

        if flag==true then
        	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hero_honor_finishAllTaskByGems_noTip"),30)
        else
        	local num = self.data.productOrder - heroFeatCfg.fusionLimit + 1
	        if heroFeatCfg["taskCost"..num] then
	        	local len = SizeOfTable(heroFeatCfg["taskCost"..num])
		        local cost = 0
		        for k,v in pairs(self.taskCfg) do
					if self.curStep < k or (self.curStep == k and self.data.taskProceed < v[2]) then
						cost = cost + heroFeatCfg["taskCost"..num][math.min(k,len)]
					end
				end
		        local function sureToFinish()
		        	if cost>playerVoApi:getGems() then --金币不足
	                    GemsNotEnoughDialog(nil,nil,cost-playerVoApi:getGems(),self.layerNum+2,cost)
	                else
			            heroVoApi:finishHonorTask(self.data.hid,cost,true)
			        end
		        end
		        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureToFinish,getlocal("dialog_title_prompt"),getlocal("hero_honor_finishAllTaskByGems",{cost}),nil,self.layerNum+1)
            end
        end    
    end
    self.finishItem=GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",gotoFinish,nil,getlocal("hero_honor_finishOneKey"),22)
    self.finishItem:setAnchorPoint(ccp(0.5,0.5))
    self.finishMenu=CCMenu:createWithItem(self.finishItem)
    self.finishMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.panel:addChild(self.finishMenu)
    self.finishMenu:setPosition(ccp(G_VisibleSizeWidth/2-140,40))
    self.finishMenu:setVisible(btnFinish)

end

function heroHonorTaskDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		if(self.curStep==#self.taskCfg)then
			if(self.data.taskProceed>=self.taskCfg[#self.taskCfg][2])then
				return self.curStep+1
			else
				return self.curStep
			end
		else
			return #self.taskCfg
		end
	elseif fn=="tableCellSizeForIndex" then
		return CCSizeMake(G_VisibleSizeWidth - 50,self.cellHeight)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		if(idx<#self.taskCfg)then
			self:initTaskCell(idx + 1,cell)
		else
			self:initRewardCell(cell)
		end
		return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then
	end
end

function heroHonorTaskDialog:initTaskCell(index,cell)

	local cellBg=G_addScale9Sp(cell, ccp(4,2), "newUI_bkg6.png", CCRect(14,14,1,1), CCSizeMake(G_SW-12,self.cellHeight-5), {anchorCcp=ccp(0,0)} )
    G_addSp(cellBg, ccp(0,0), "hero_honor_cellBkg2.png", {anchorCcp=ccp(0,0), childNum=1})
    G_addSp(cellBg, ccp(0,0), "chapterTaskIcon_taskIcon"..((index%4)+1)..".png", {anchorCcp=ccp(0,0)})
    local cw=G_getW(cellBg)
    local ch=G_getH(cellBg)

	local taskID=self.taskCfg[index][1]

	local xxsize=G_getLS(20,16)
	local statusLb
	local showBtn = false
	if(index<self.curStep)then
		G_addSp(cellBg, ccp(cw-20,ch*0.5), "hero_honor_gou1.png", {anchorCcp=ccp(1,0.5)})
	elseif(heroVoApi:getCurrentHonorHero()==nil or heroVoApi:getCurrentHonorHero().hid~=self.data.hid)then
		-- statusLb=GetTTFLabel(getlocal("hero_honor_taskStatus1"),xxsize)
	elseif(index==self.curStep)then
		if(self.data.taskProceed>=self.taskCfg[self.curStep][2])then
			G_addSp(cellBg, ccp(cw-20,ch*0.5), "hero_honor_gou1.png", {anchorCcp=ccp(1,0.5)})
		else
			local proceedStr,totalStr
			if(taskID=="t9")then
				if(self.data.taskProceed==nil or self.data.taskProceed==0)then
					proceedStr=heroFeatCfg.qualificationLevel[1][1] or 0
				else
					proceedStr=heroFeatCfg.qualificationLevel[self.data.taskProceed][1] or 0
				end
				totalStr=heroFeatCfg.qualificationLevel[self.taskCfg[self.curStep][2]][1] or 0
			else
				proceedStr=self.data.taskProceed
				totalStr=self.taskCfg[self.curStep][2]
			end
			statusLb=GetTTFLabel(getlocal("hero_honor_taskStatus2",{proceedStr,totalStr}),xxsize)
			statusLb:setColor(G_ColorGreen)
			if taskID~="t1" and taskID~="t9" then
				showBtn = true
			end
		end
	end
	if(statusLb)then
		statusLb:setAnchorPoint(ccp(0,0.5))
		statusLb:setPosition(120, 15)
		cellBg:addChild(statusLb)
	end

	local descStr = ""
	if taskID=="t14" then
		descStr = getlocal("hero_honor_taskDesc_"..taskID,{getlocal(heroListCfg[self.data.hid].heroName),self.taskCfg[index][3],self.taskCfg[index][2]})
	else
		descStr = getlocal("hero_honor_taskDesc_"..taskID,{getlocal(heroListCfg[self.data.hid].heroName),self.taskCfg[index][2]})
	end
	local descW = cw-250
	local descLb=GetTTFLabelWrap(descStr,G_getLS(20,16),CCSizeMake(descW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	descLb:setAnchorPoint(ccp(0,1))
	descLb:setPosition(ccp(120,ch-15))
	cellBg:addChild(descLb)

	if showBtn == true then--（将魂和资质任务必须自己完成）
		--完成
	    local function gotoFinish(tag,object)
	        if G_checkClickEnable()==false then
	            do
	                return
	            end
	        else
	            base.setWaitTime=G_getCurDeviceMillTime()
	        end
	        PlayEffect(audioCfg.mouseClick)
	        local num = self.data.productOrder - heroFeatCfg.fusionLimit + 1
	        if heroFeatCfg["taskCost"..num] and tag > 0 then
	        	local len = SizeOfTable(heroFeatCfg["taskCost"..num])
		        local cost = heroFeatCfg["taskCost"..num][math.min(tag,len)]
		        local function sureToFinish()
		        	if cost>playerVoApi:getGems() then --金币不足
	                    GemsNotEnoughDialog(nil,nil,cost-playerVoApi:getGems(),self.layerNum+2,cost)
	                else
		                heroVoApi:finishHonorTask(self.data.hid,cost,false)
		            end
	            end
	            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureToFinish,getlocal("dialog_title_prompt"),getlocal("hero_honor_finishOneTaskByGems",{cost}),nil,self.layerNum+1)
	        end
	    end
	    local doItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",gotoFinish,index,getlocal("taskCompleted"),20)
	    doItem:setAnchorPoint(ccp(0.5,0.5))
	    doItem:setScale(0.8)
	    local doMenu=CCMenu:createWithItem(doItem)
	    doMenu:setTouchPriority(-(self.layerNum-1)*20-6)
	    cellBg:addChild(doMenu)
	    doMenu:setPosition(ccp(cw - 65,ch*0.5))
	end
	return cell
end

function heroHonorTaskDialog:initRewardCell(cell)
	local descLb=GetTTFLabelWrap(getlocal("hero_honor_propDesc"),G_getLS(22,18),CCSizeMake(G_SW - 20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	descLb:setColor(G_ColorYellowPro)
	descLb:setAnchorPoint(ccp(0.5,1))
	descLb:setPosition(ccp((G_VisibleSizeWidth - 60)/2,self.cellHeight-5))
	cell:addChild(descLb)

	local tb,isSuccessUpdate,propsTb=heroVoApi:getThrouhNeedPropIconBySid(self.data.hid,self.data.productOrder,self.layerNum + 1)
	local length=SizeOfTable(tb)
	local realHeight=self.cellHeight - 5 - descLb:getContentSize().height
	for i=1,length do
		local icon = tb[i]
		icon:setAnchorPoint(ccp(0.5,0))
		icon:setScale(70/G_getW(icon))
		icon:setPosition(ccp((G_VisibleSizeWidth - 80)*i/(length + 1),0))
		icon:setTouchPriority(-(self.layerNum-1)*20-2)
		cell:addChild(icon)
	end
	self.propEnough=isSuccessUpdate
end

function heroHonorTaskDialog:clickBtn(tag)
	if(heroVoApi:getCurrentHonorHero()~=nil and heroVoApi:getCurrentHonorHero().hid~=self.data.hid)then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hero_honor_otherTaskDoing"),30)
		do return end
	end
	local function callback()
		self:refreshData()
	end
	if(heroVoApi:getCurrentHonorHero()==nil)then
		heroVoApi:acceptHonorTask(self.data.hid,callback)
	elseif(heroVoApi:getCurrentHonorHero().hid==self.data.hid)then
		if(tag==1 and self.curStep==#self.taskCfg and self.data.taskProceed>=self.taskCfg[#self.taskCfg][2])then
			self:checkWakeUp()
		else
			local function onConfirm()
				heroVoApi:dropHonorTask(self.data.hid,callback)
			end
			smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("hero_honor_dropTaskConfirm"),nil,self.layerNum+1)
		end
	end
end

function heroHonorTaskDialog:checkWakeUp()
	if(self.propEnough)then
		local function callback()
			self:refreshData()
			--授勋发公告
			local nameStr=getlocal(heroListCfg[self.data.hid].heroName)
			local message
			local heroVo=heroVoApi:getHeroByHid(self.data.hid)
			if(heroVo.productOrder==heroFeatCfg.fusionLimit + 1)then
				message={key="hero_honor_chat_message",param={playerVoApi:getPlayerName(),nameStr}}
			else
				message={key="hero_honor_chat_message2",param={playerVoApi:getPlayerName(),nameStr,heroVo.productOrder - heroFeatCfg.fusionLimit,heroVo.productOrder}}
			end
            chatVoApi:sendSystemMessage(message)
		end
		heroVoApi:wakeUp(self.data.hid,callback)
	else
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage9033"),30)
	end
end

function heroHonorTaskDialog:refreshData()
	self:initTableView()
end

function heroHonorTaskDialog:dealWithEvent(event,data)
	if(data.type=="update")then
		self:refreshData()
	elseif(data.type=="accept")then
		if(data.hid==self.data.hid)then
			self:refreshData()
		end
	end
end


