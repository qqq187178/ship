--加速道具小面板
techCenterLvDialog=smallDialog:new()

function techCenterLvDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.thisW=600
	nc.thisH=720
	nc.tv = nil
	nc.dialogLayer = nil
	nc.showSqhxBuff=false
	nc.buildEnable=true
	G_ap("boatImage/newUI2/newUI_tankFactory")
	return nc
end

-- resType 1铁 2铝 3钛 4石油 5稀土
function techCenterLvDialog:init(layerNum, techVo, callFun, gotoTab1)
	local lvEnabled,results,have,needTb=technologyVoApi:checkUpgradeRequire(techVo.id)
	if lvEnabled == true then
	else
		chapterTaskVoApi:stopCurStep()
	end
	self.callFun=callFun
	self.gotoTab1=gotoTab1
	self.techVo=techVo
	local tcfg=techCfg[tonumber(techVo.id)]

	self.isTouch=nil
	self.layerNum=layerNum
	local function nilFunc()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),nilFunc)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(self.thisW,self.thisH)
	self.bgLayer:setContentSize(self.bgSize)
	self:show()
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
	self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
	local function close()
		self:close()
	end

	local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.thisW-closeBtnItem:getContentSize().width-8,self.thisH-closeBtnItem:getContentSize().height-8))
    self.bgLayer:addChild(self.closeBtn)
	
	local titleLb=GetTTFLabel(getlocal("newUI_speed_lb12"),G_t4)
	titleLb:setPosition(ccp(self.thisW/2,self.thisH - 10 - titleLb:getContentSize().height/2))
	dialogBg:addChild(titleLb,1)

	local bh=166
	local backSprie=G_addScale9Sp(dialogBg, ccp(5,self.thisH - bh - 50), "newUI_bkg3.png", CCRect(14,14,1,1), CCSizeMake(self.thisW-10,bh), {anchorCcp=ccp(0,0), chilNum=1} )
    local mBkg2=G_addSp(backSprie, ccp(G_getW(backSprie)*0.5, G_getH(backSprie)), "newUI_bkg4.png", {anchorCcp=ccp(0.5,1)})
    local nameLb=G_addLb(mBkg2, ccp(G_getW(mBkg2)*0.5, G_getH(mBkg2)*0.5), getlocal(tcfg.name), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

    local isLeft=tonumber(techCfg[techVo.id].baseType)>200
    G_addSp(backSprie, ccp(68,G_getH(backSprie)/2), isLeft==true and "tech_bkg_blue.png" or "tech_bkg_red.png", {anchorCcp=ccp(0.5,0.5), childNum=3, scale=0.8})
    local icon=G_addSp(backSprie, ccp(68,G_getH(backSprie)/2), tcfg.icon, {anchorCcp=ccp(0.5,0.5), childNum=3, scale=0.8})

    local sx=150
    local sy=100
    local curLv=self.techVo.level
	if self.techVo.status~=0 then
		curLv=curLv+1
	end
    self.lvLb1=G_addLb(backSprie, ccp(sx, sy), G_LV()..curLv, G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=3})
    self.arrowSp=G_addSp(backSprie, ccp(sx+G_getW(self.lvLb1)+12,sy), "newUI_tech_arrow.png", {anchorCcp=ccp(0,0.5), childNum=3})
    self.lvLb2=G_addLb(backSprie, ccp(G_getPx(self.arrowSp)+G_getW(self.arrowSp)+12, sy), G_LV()..(curLv+1), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=3, fColor=G_ColorEquipGreen})

    local maxLevel=technologyVoApi:maxLv(self.techVo.id)
    if curLv>=maxLevel then
    	self.arrowSp:setVisible(false)
    	self.lvLb2:setString("")
    end

    local descLb=G_addWrapLb(backSprie, ccp(150, 50), getlocal(tcfg.description), G_getLS(20,16), 360, {anchorCcp=ccp(0,0.5), childNum=2})

    --小于200是战斗类科技，大于200是内勤类科技
	local basetype=tonumber(techCfg[techVo.id].baseType)
	local buffData17 = G_findBuffData("b17")
	local buffData18 = G_findBuffData("b18")
	local addValue=-1
	if buffData17 and basetype<200 then
	  	addValue=buffData17.rate*100
	elseif buffData18 and basetype>200 then
	  	addValue=buffData18.rate*100
	end

	if addValue>0 then
	  	G_addLb(backSprie, ccp(150, 5), getlocal("ac_dybjj_lb5",{addValue}), G_getLS(20,16), {anchorCcp=ccp(0,0), fColor=G_ColorEquipGreen})
	end

	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	sceneGame:addChild(self.dialogLayer,layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))


    if self:isMaxLv()==true then
    	self:showMaxLv()
    	return self.dialogLayer
    end

	local cbkg=G_addSp(dialogBg, ccp(self.thisW*0.5, self.thisH - bh - 60), "newUI_line2.png", {anchorCcp=ccp(0.5, 1)})
    G_addLb(cbkg, ccp(G_getW(cbkg)*0.5, G_getH(cbkg)*0.5), getlocal("newUI_speed_lb13"), 20, {anchorCcp=ccp(0.5,0.5), childNum=2})

	self.resPanelBkg=G_addScale9Sp(dialogBg, ccp(5,self.thisH - bh - 60-36), "newUI_bkg3.png", CCRect(14,14,1,1), CCSizeMake(self.thisW-10,300), {anchorCcp=ccp(0,1), chilNum=2, opacity=0} )
	self:initRes(self.resPanelBkg)

	self.progressBkg=CCNode:create()
    self.bgLayer:addChild(self.progressBkg, 20)

    local leftTime=technologyVoApi:leftTime(self.techVo.id) or 0
	local upgradeInfo,infos=technologyVoApi:getUpgradeInfo(self.techVo)
    local btnLbY=70

    local progressPosX = self.thisW*0.5
	AddProgramTimer(self.progressBkg,ccp(progressPosX,btnLbY+40),11,22,"","newUI_proBkg.png","newUI_pro.png",33)
    local progress = tolua.cast(self.progressBkg:getChildByTag(11),"CCProgressTimer")
    progress:setPercentage((1-leftTime/infos)*100)

	G_addSp(self.progressBkg, ccp(progressPosX-20, btnLbY+65), "newUI_timeIcon.png", {anchorCcp=ccp(1,0.5), childNum=2})	
	G_addLb(self.progressBkg, ccp(progressPosX-20, btnLbY+65), GetTimeStr(leftTime), 22, {anchorCcp=ccp(0,0.5), tag=666})

	local function tvCallBack(...)
		return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.thisW, 200),nil)
    -- self.tv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    self.tv:setPosition(ccp(0,20))
    dialogBg:addChild(self.tv,2)
    -- self.tv:setMaxDisToBottomOrTop(80)

	base:addNeedRefresh(self)
	return self.dialogLayer
end

function techCenterLvDialog:isMaxLv()
    if self.techVo.status==0 and self.techVo.level>=playerVoApi:getMaxLvByKey("techMaxLevel") or self.techVo.level>=tonumber(techCfg[self.techVo.id].maxLevel) then
       return true
    end
    return false
end

function techCenterLvDialog:showMaxLv()
    if self.tv then
        self.tv:removeFromParentAndCleanup(true)
        self.tv=nil
    end
    if self.progressBkg then
        self.progressBkg:removeFromParentAndCleanup(true)
        self.progressBkg=nil
    end
    if self.resPanel then
        self.resPanel:dispose()
        self.resPanel=nil
    end
    if self.resPanelBkg then
        self.resPanelBkg:removeFromParentAndCleanup(true)
        self.resPanelBkg=nil
    end
    if self.speedUpSmallDialog then
        self.speedUpSmallDialog:close()
        self.speedUpSmallDialog = nil
    end

    if self.maxLb==nil then
        self.maxLb=G_addLb(self.bgLayer, ccp(G_SW*0.5, 300), getlocal("maxTechLevel"), 22, {anchorCcp=ccp(0.5,0.5)})
    end
end

function techCenterLvDialog:getQuickGem()
    local costResGem=self.resPanel:getCostNum()
    local buffData = G_findBuffData("b2")
    local upgradeInfo,infos=technologyVoApi:getUpgradeInfo(self.techVo, buffData and buffData.rate)
	local costTimeGem = TimeToGems(infos-playerVoApi:getFreeTime())

    return costResGem+costTimeGem
end

function techCenterLvDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return 1
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.thisW, 200)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        if self.progress then
        	self.progress=nil
        end
        if self.proLb then
        	self.proLb=nil
        end
        
        if self.speedUpSmallDialog ~= nil then
            self.speedUpSmallDialog:close()
            self.speedUpSmallDialog = nil
        end
        self.progressBkg:setPosition(9999,0)

        self.oldStatus=self.techVo.status
        if self.techVo.status==0 then
        	local upgradeInfo,infos=technologyVoApi:getUpgradeInfo(self.techVo)
        	local btnX=self.thisW*0.5
        	local quickBtn
		    local btnLbY=80
        	if infos~=-1 then
			    local function quickMakeFun()
			        local costNum=self:getQuickGem()
			        local function callFun()
			            local function serverUpgrade(fn,data)
			                if base:checkServerData(data)==true then
			                	if chapterTaskVoApi then
							        chapterTaskVoApi:addTaskProgressByType("jq8")
							    end
			                	technologyVoApi:refreshChapterTask(self.techVo.id, 1)
			                    self:refreshUI()
			                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("promptResearchFinish",{getlocal(techCfg[self.techVo.id].name)}),28)
			                end
			            end

			            if costNum>playerVoApi:getGems() then
			                local function buyGems()
			                    vipVoApi:showRechargeDialog(self.layerNum+1)
			                end
			                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nilFunc,getlocal("dialog_title_prompt"),getlocal("ac_xrqd_lab24", {costNum}),nil,self.layerNum+1,nil,nil,buyGems,getlocal("confirm"),getlocal("activity_heartOfIron_goto"))
			            else
			                socketHelper:tech_gemsdo(self.techVo.id,serverUpgrade)
			            end
			        end
			        if costNum==0 then
			        	callFun()
			        else
			        	smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callFun,getlocal("dialog_title_prompt"),getlocal("newUI_speed_lb31", {costNum}),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
			        end
			    end
			    quickBtn=G_addBtn(cell, self.layerNum, ccp(self.thisW*0.25,10), getlocal("newUI_speed_lb14"), "newUI_btn2.png", "newUI_btn2.png", quickMakeFun, {anchorCcp=ccp(0.5,0)})
			    G_addSp(cell, ccp(G_SW*0.25-25, btnLbY), "IconGold.png", {anchorCcp=ccp(1,0.5), childNum=1})
			    local costLb=G_addLb(cell, ccp(G_SW*0.25-20, btnLbY), self:getQuickGem(), 20, {anchorCcp=ccp(0,0.5), childNum=2})
			    btnX=self.thisW*0.75
			end

			local blv=buildingVoApi:getBuildingVoByBtype(8)[1].level
			local honorRank=playerVoApi:getHonorInfo()
			if quickBtn and (self.techVo.level>=blv or self.techVo.level>=honorRank)  then
				quickBtn:setEnabled(false)
		    end

		    local function makeFun()
				chapterTaskVoApi:stopCurStep()
		        local function serverUpgrade(fn,data)
                    if base:checkServerData(data)==true then
                    	technologyVoApi:refreshChapterTask(self.techVo.id, 1)
                        self:refreshUI()
                    end
	            end
	            local function doUpgrade()
	            	socketHelper:upgradeTech(self.techVo.id,serverUpgrade)
	            end

	            local upResult,reason=technologyVoApi:checkUpgradeBeforeSendServer(self.techVo.id)
                if upResult==true then --本地检测通过
                     doUpgrade()
                else --本地检测未通过
                    local reasonStr
                    if reason==1 then
                        reasonStr=getlocal("resourcelimit")
                        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),reasonStr,nil,self.layerNum+1)
                    else
                        if(G_vipQueueOpen())then
                            vipVoApi:showQueueFullDialog(4,self.layerNum+1,doUpgrade)
                        else
                          if playerVoApi:getVipLevel()==9 then
                             reasonStr=getlocal("producedequeisfull2")
                          else
                             reasonStr=getlocal("producedequeisfull")
                          end
                          smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),reasonStr,nil,self.layerNum+1)
                        end
                    end
                end
		    end
		    local lvEnabled,results,have,needTb=technologyVoApi:checkUpgradeRequire(self.techVo.id)
		    self.buildEnable=lvEnabled
		    G_addBtn(cell, self.layerNum, ccp(self.thisW*0.75,10), getlocal("newUI_speed_lb15"), "newUI_btn1.png", "newUI_btn1.png", makeFun, {anchorCcp=ccp(0.5,0), enabled=lvEnabled})
		    
		    G_addSp(cell, ccp(btnX, btnLbY), "newUI_timeIcon.png", {anchorCcp=ccp(1,0.5), childNum=1})
		    local timeLb=G_addLb(cell, ccp(btnX+5, btnLbY), GetTimeStr(infos), 20, {anchorCcp=ccp(0,0.5), childNum=2})

		    local buffData = G_findBuffData("b2")
			if buffData then
				self.showSqhxBuff=true
				local upgradeInfo,infos=technologyVoApi:getUpgradeInfo(self.techVo, buffData.rate)
				local newTime = GetTimeStr(infos)
				local oldX=G_getPx(timeLb)
				local oldY=btnLbY

				G_addSp(cell, ccp(oldX, oldY-2), "redline.jpg", {anchorCcp=ccp(0,0.5), scaleX=G_getW(timeLb)/4})
				G_addLb(cell, ccp(oldX+2, oldY+28), newTime, 20, {anchorCcp=ccp(0,0.5), fColor=G_ColorRed})
			end
		else
			if self.techVo.status==1 then
				self.progressBkg:setPosition(0,0)
				self:refreshProGress()
			end

            local function callFun()
                self:refreshUI()
            end
            
            local function cancelFun()
                technologyVoApi:cancelFun(self.techVo, self.layerNum, callFun)
            end
            
            local function speedFun()
				chapterTaskVoApi:stopCurStep()
                self.speedUpSmallDialog=technologyVoApi:speedFun(self.techVo, callFun, self.layerNum)
            end

            local function freeFun()
                technologyVoApi:freeAccHandler(self.techVo, self.layerNum, callFun)
            end

            local function helpFun()
                technologyVoApi:seekHelpHandler(self.techVo, self.layerNum, callFun)
            end
            
            if self.techVo.status==2 then
                G_addBtn(cell, self.layerNum, ccp(self.thisW*0.5,10), getlocal("cancel"), "newUI_btn2.png", "newUI_btn2.png", cancelFun, {anchorCcp=ccp(0.5,0)})
            else
                G_addBtn(cell, self.layerNum, ccp(self.thisW*0.25,10), getlocal("cancel"), "newUI_btn2.png", "newUI_btn2.png", cancelFun, {anchorCcp=ccp(0.5,0)})
            
            	self.isFreeBtn=false
                local isFree=false
                if base.fs==1 and self.techVo.status==1 then
                    local leftTime=technologyVoApi:leftTime(self.techVo.id)
                    if leftTime<=playerVoApi:getFreeTime() then
                        isFree=true
                        self.isFreeBtn=true
                        G_addBtn(cell, self.layerNum, ccp(self.thisW*0.75,10), getlocal("daily_lotto_tip_2"), "newUI_btn3.png", "newUI_btn3.png", freeFun, {anchorCcp=ccp(0.5,0)})
                    end
                end
                if base.allianceHelpSwitch==1 then
                    local techSlotVo=technologySlotVoApi:getSlotByTid(self.techVo.id)
                    local selfAlliance=allianceVoApi:getSelfAlliance()
                    if selfAlliance and self.techVo.status==1 and techSlotVo and techSlotVo.hid==nil and isFree==false then
                        isFree=true
                        G_addBtn(cell, self.layerNum, ccp(self.thisW*0.75,10), getlocal("newUI_speed_lb21"), "newUI_btn1.png", "newUI_btn1.png", helpFun, {anchorCcp=ccp(0.5,0)})
                    end
                end
                if isFree==false then
                    G_addBtn(cell, self.layerNum, ccp(self.thisW*0.75,10), getlocal("aiTroops_lb14"), "newUI_btn1.png", "newUI_btn1.png", speedFun, {anchorCcp=ccp(0.5,0)})
                end
            end
		end
        
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function techCenterLvDialog:initRes(contentBkg)
	local function closeFun()
		self:close()
	end
	require "luascript/script/componet/upgradeRequire2"
    self.resPanel=upgradeRequire2:new()
    self.resPanel:create_tech(contentBkg, self.techVo, self.layerNum+1, self.gotoTab1, closeFun)
end

--刷新相同的内容
function techCenterLvDialog:refreshUI()
	print("techCenterLvDialog:refreshUI()")
	self.techVo=technologyVoApi:getTechVoByTId(self.techVo.id)
	local curLv=self.techVo.level
	if self.techVo.status~=0 then
		curLv=curLv+1
	end
	self.lvLb1:setString(G_LV()..curLv)
	self.arrowSp:setVisible(true)
    self.lvLb2:setString(G_LV()..(curLv+1))

    local maxLevel=technologyVoApi:maxLv(self.techVo.id)
    if curLv>=maxLevel then
    	self.arrowSp:setVisible(false)
    	self.lvLb2:setString("")
    end

    if self:isMaxLv()==true then
        if self.maxLb==nil then
            self:showMaxLv()
        end
    else
    	if self.tv then
	    	print("sdlfj....res")
	    	self.tv:reloadData()
	    end
	    self.resPanel:setTechVo(self.techVo)
    end

    if self.callFun then
    	self.callFun()
    end
end

function techCenterLvDialog:tick()
	if self:isMaxLv()==true then
        if self.maxLb==nil then
            self:showMaxLv()
        end
        do return end
    end
	self:refreshProGress()

	if self.speedUpSmallDialog ~= nil then
        self.speedUpSmallDialog:tick()
    end
	local isAllOk=self.resPanel:tick_tech()
	if isAllOk==true and isAllOk~=self.buildEnable then
		print("isAllOk, tech")
		self:refreshUI()
	end

	local buffData = G_findBuffData("b2")
	if (buffData==nil and self.showSqhxBuff==true) or (buffData and self.showSqhxBuff==false) then
		self.showSqhxBuff=(buffData~=nil)
		print("techCenterLvDialog:tick()")
	  	self.tv:reloadData()
	end

	if self.oldStatus~=self.techVo.status then
		print("oldStatus......", self.oldStatus, self.techVo.status)
		self.tv:reloadData()
	end
end

-- 刷新进度条
function techCenterLvDialog:refreshProGress()
    local upgradeInfo,infos=technologyVoApi:getUpgradeInfo(self.techVo)
    if self.techVo.status==1 and infos then
		local leftTime=technologyVoApi:leftTime(self.techVo.id) or 0
		local upgradeInfo,infos=technologyVoApi:getUpgradeInfo(self.techVo)
	    
	    local progress = tolua.cast(self.progressBkg:getChildByTag(11),"CCProgressTimer")
	    progress:setPercentage((1-leftTime/infos)*100)
		local proLb=tolua.cast(self.progressBkg:getChildByTag(666),"CCLabelTTF")
        proLb:setString(GetTimeStr(leftTime))
        
        if self.isFreeBtn==false and self.techVo.status==1 and base.fs==1 and leftTime and leftTime > 0 and leftTime<=playerVoApi:getFreeTime() then
        	self.isFreeBtn=true
        	print("resfresh.....")
            self.tv:reloadData()
        end 
    else
        self.progressBkg:setPosition(9990,0)
    end
end

function techCenterLvDialog:dispose()
	G_rp("boatImage/newUI2/newUI_tankFactory")
	base:removeFromNeedRefresh(self)

	if self.resPanel then
		self.resPanel:dispose()
	end

	if self.speedUpSmallDialog ~= nil then
        self.speedUpSmallDialog:close()
        self.speedUpSmallDialog = nil
    end
	
	self.showSqhxBuff=false
	self.resPanel=nil
	self.thisW=nil
	self.thisH=nil
	self.tv = nil
	self = nil
end