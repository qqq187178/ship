-- 超时空补给舰 时空合成器第1页 
tenderPropComposeDialogTab2={}

function tenderPropComposeDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.tv = nil
	nc.createList = {}
	nc.tvNum = 0

	nc.isDataRefreshing = false

	return nc
end

function tenderPropComposeDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initTableView()

	local function refreshListener(event,data)
		if self.bgLayer==nil then
			do return end
		end
        if self.tv then
	        self:initTableView()
		end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("tender.produce.refresh",refreshListener)

	return self.bgLayer
end

function tenderPropComposeDialogTab2:initTableView()
	
	self.createList = tenderVoApi:getPropExtCreateList()
	self.tvNum = SizeOfTable(self.createList)
	self.needTickTb = {}
	if self.tv==nil then
		self.tvBgWidth = G_VisibleSizeWidth-50
		local function tvCallBack(...)
		   	return self:eventHandler(...)
		end
		local hd=LuaEventHandler:createHandler(tvCallBack)
		self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvBgWidth,G_VisibleSizeHeight-250),nil)
		self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
		self.tv:setPosition(ccp(25,75))
		self.bgLayer:addChild(self.tv)
		self.tv:setMaxDisToBottomOrTop(80)

		self.noProduceLb = GetTTFLabelWrap(getlocal("tender_no_produce"),G_t4,CCSizeMake(self.tvBgWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	    self.noProduceLb:setAnchorPoint(ccp(0.5,0.5))
	    self.noProduceLb:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	    self.bgLayer:addChild(self.noProduceLb)

	    self.tvNumLb = GetTTFLabelWrap(self.tvNum.."/"..tenderCfg.main.produceLine,23,CCSizeMake(self.tvBgWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	    self.tvNumLb:setAnchorPoint(ccp(0.5,0.5))
	    self.tvNumLb:setPosition(G_VisibleSizeWidth/2,45)
	    self.bgLayer:addChild(self.tvNumLb)
	else
		self.tv:reloadData()
	end
	if self.noProduceLb then
		if self.tvNum<=0 then
			self.noProduceLb:setVisible(true)
		else
			self.noProduceLb:setVisible(false)
		end
	end
	if self.tvNumLb then
		self.tvNumLb:setString(self.tvNum.."/"..tenderCfg.main.produceLine)
	end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function tenderPropComposeDialogTab2:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return self.tvNum
	elseif fn=="tableCellSizeForIndex" then
		return  CCSizeMake(self.tvBgWidth,150)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		local cellData = self.createList[idx+1]

		local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),function()end)
	    backSprie:setContentSize(CCSizeMake(self.tvBgWidth,146))
	    backSprie:setAnchorPoint(ccp(0.5,0.5))
	    backSprie:setTag(1000+idx)
	    backSprie:setIsSallow(false)
	    backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
		backSprie:setPosition(ccp(self.tvBgWidth/2,75))
	    cell:addChild(backSprie,1)

	    local tenderPropCfg = tenderVoApi:getPropCfg(cellData.key)

	    local function touchIconHandler()
	    	if tenderVoApi:checkPropIsExtend(cellData.key)==true then
	    		tenderVoApi:showAppointPropInfo(self.layerNum+1,self,cellData.key)
	    	else
		    	tenderVoApi:showPropCreateDisplayDialog(self.layerNum+1,cellData.key)
		    end
	    end

	    local iconSp = LuaCCSprite:createWithSpriteFrameName(tenderPropCfg.icon,touchIconHandler)
	    iconSp:setAnchorPoint(ccp(0,0.5))
	    iconSp:setPosition(15,backSprie:getContentSize().height/2)
	    iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
	    backSprie:addChild(iconSp,2)

	    local iconBgSp = CCSprite:createWithSpriteFrameName(tenderPropCfg.iconbg)
	    iconBgSp:setAnchorPoint(ccp(0.5,0.5))
	    iconBgSp:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width/2,iconSp:getPositionY())
	    backSprie:addChild(iconBgSp,1)

	    local nameLb = GetTTFLabelWrap(getlocal(tenderPropCfg.name),G_t11,CCSizeMake(260,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	    nameLb:setAnchorPoint(ccp(0,1))
	    nameLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width+10,iconSp:getPositionY()+iconSp:getContentSize().height/2)
	    nameLb:setColor(G_tenderPropColor[cellData.color] or G_ColorWhite)
	    backSprie:addChild(nameLb)

	    -- 0=等待中 1=生产中 2=已完成
	    local status = 0
	    if base.serverTime<cellData.st then
	    	status = 0
    	elseif base.serverTime>=cellData.st and base.serverTime<=cellData.et then
    		status = 1
    	else
    		status = 2
    	end

	    if status==2 then

	    	local completeLb = GetTTFLabelWrap(getlocal("activity_wanshengjiedazuozhan_complete"),G_t11,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		    completeLb:setAnchorPoint(ccp(0,0.5))
		    completeLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width+10,40)
		    completeLb:setColor(G_ColorEquipGreen)
		    backSprie:addChild(completeLb)

			local function rewardHandler()
		    	PlayEffect(audioCfg.mouseClick)
		    	if tenderVoApi:checkBagWeight(tenderPropCfg.supWeight)==false then
			    	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_bag_weight_max"),30)
		            do return end
			    end
		    	local function requestCallBack()
		    		local reward = {}
		    		reward.ten = {}
		    		reward.ten[cellData.key] = 1
		    		reward = FormatItem(reward)
		    		G_showRewardTip(reward)
		    		self:initTableView()
		    		eventDispatcher:dispatchEvent("tender.bag.refresh",{index=1})

		    		G_dadian2("tenderExt_propCreate_"..cellData.key,1)
		    	end
		    	tenderVoApi:requestProduceCollect(requestCallBack,idx+1,tenderVoApi:checkPropIsExtend(cellData.key))
		    end
		    local rewardItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",rewardHandler,nil,getlocal("daily_scene_get"),26)
		    rewardItem:setAnchorPoint(ccp(1,0.5))
		    rewardItem:setScale(0.85)
		    rewardItem:setPosition(self.tvBgWidth-35,backSprie:getContentSize().height/2)

		    local cellMenu=CCMenu:createWithItem(rewardItem)
		    cellMenu:setPosition(0,0)
		    cellMenu:setTouchPriority(-(self.layerNum-1)*20-3)
		    backSprie:addChild(cellMenu)

		elseif status==1 then

			local leftTime = cellData.et-base.serverTime
			local totalTime = cellData.et-cellData.st

			AddProgramTimer(backSprie,ccp(backSprie:getContentSize().width/2-50,40),110+(idx+1),120+(idx+1),GetTimeStr(leftTime),"newUI_task_time_bg.png","newUI_task_time_bar.png",130+(idx+1),0.6,1,nil,nil,nil,true)
            local timerSpriteLv = backSprie:getChildByTag(110+(idx+1))
            timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
            local percent = (totalTime-leftTime)/totalTime
            if percent>1 then
                percent = 1
            end
            timerSpriteLv:setPercentage(percent*100)
            self.needTickTb[idx+1] = {}
            self.needTickTb[idx+1].timer = timerSpriteLv

            local leftTimeLb = timerSpriteLv:getChildByTag(120+(idx+1))
            leftTimeLb=tolua.cast(leftTimeLb,"CCLabelTTF")
            self.needTickTb[idx+1].leftLb = leftTimeLb

		else
			AddProgramTimer(backSprie,ccp(backSprie:getContentSize().width/2-50,40),110+(idx+1),120+(idx+1),getlocal("waiting"),"newUI_task_time_bg.png","newUI_task_time_bar.png",130+(idx+1),0.6,1,nil,nil,nil,true)
		end

		if status~=2 then
			local function speedHandler()
		    	PlayEffect(audioCfg.mouseClick)
		    	local leftTime = cellData.et-base.serverTime
		    	if leftTime<=1 then
		    		do return end
		    	end
		    	local function speedCallBack( ... )
		    		self:initTableView()
		    	end
		    	tenderVoApi:showSpeedUpSmallDialog(self.layerNum+1,7,idx+1,speedCallBack,tenderVoApi:checkPropIsExtend(cellData.key))
		    end
		    local speedItem=GetButtonItem("newUI_BtnRight.png","newUI_BtnRight_Down.png","newUI_BtnRight_Down.png",speedHandler)
		    speedItem:setAnchorPoint(ccp(1,0.5))
		    speedItem:setPosition(self.tvBgWidth-15,backSprie:getContentSize().height/2)
		    if status==0 then
			    speedItem:setEnabled(false)
			end

    		local function deleteHandler()
		    	PlayEffect(audioCfg.mouseClick)
		    	local function requestCallBack()
		    		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_prop_operate_ok"),28)
		    		self:initTableView()
		    	end
		    	local function slotDeleteHandler()
		            tenderVoApi:requestProduceDelete(requestCallBack,idx+1,tenderVoApi:checkPropIsExtend(cellData.key))
		    	end
		    	if status==1 then
		    		local function okHandler()
			    		slotDeleteHandler()
			    	end
			    	smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),okHandler,getlocal("dialog_title_prompt"),getlocal("tender_produce_cancel_prompt"),nil,self.layerNum+1)
		    	elseif status==0 then
		    		slotDeleteHandler()
		    	end
		    end
		    local deleteItem=GetButtonItem("newUI_BtnNo.png","newUI_BtnNo_Down.png","newUI_BtnNo_Down.png",deleteHandler)
		    deleteItem:setAnchorPoint(ccp(1,0.5))
		    deleteItem:setPosition(speedItem:getPositionX()-speedItem:getContentSize().width-20,backSprie:getContentSize().height/2)

		    local cellMenu=CCMenu:createWithItem(speedItem)
		    cellMenu:addChild(deleteItem)
		    cellMenu:setPosition(0,0)
		    cellMenu:setTouchPriority(-(self.layerNum-1)*20-3)
		    backSprie:addChild(cellMenu)
		end

		return cell
	elseif fn=="ccTouchBegan" then
	   	return true
   	elseif fn=="ccTouchMoved" then
   	elseif fn=="ccTouchEnded"  then
   	end
end

function tenderPropComposeDialogTab2:tick()
	if self.isDataRefreshing==true then
		do return end
	end
	if self.needTickTb then
        for k,v in pairs(self.needTickTb) do
            local cellData = self.createList[k]
            if cellData then
                local leftTime = cellData.et-base.serverTime
                if leftTime>0 then
	                local oldTime = base.serverTime-cellData.st
	                local totalTime = cellData.et-cellData.st
	                local leftTimeStr = GetTimeStr(leftTime)
	                -- 任务时间
	                if v.leftLb then
	                    v.leftLb:setString(leftTimeStr)
	                end
	                -- 进度条
	                if v.timer then
	                    local percent = oldTime/totalTime
	                    if percent>1 then
	                        percent = 1
	                    end
	                    v.timer:setPercentage(percent*100)
	                end
	            elseif leftTime<=0 then
	            	self.isDataRefreshing = true
	            	if self.tv then
				        self:initTableView()
					end
					self.isDataRefreshing = false
	            	do return end 
	            end
            end
        end
    end
end

function tenderPropComposeDialogTab2:dispose()
	eventDispatcher:removeEventListener("tender.produce.refresh",self.refreshListener)
	
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	self.tv = nil
	self.createList = nil
	self.tvNum = nil
	self.noProduceLb = nil
	self.tvNumLb = nil
	self.isDataRefreshing = nil
	self = nil
end
