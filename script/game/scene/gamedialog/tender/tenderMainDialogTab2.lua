-- 超时空补给舰第二页  悬赏任务
tenderMainDialogTab2={}

function tenderMainDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.taskNumLb = nil
	nc.expandIdx={} -- 用于存储展开cell
	nc.expandHeight = 400 -- 展开时，包含标题的cell高度
    nc.normalHeight = 146 -- 关闭时，包含标题的cell高度

    nc.timeLbTb = {}

    nc.isDataRefreshing = false

    self.cellBgTb = {}

	return nc
end

function tenderMainDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	local acVo = activityVoApi:getActivityVo("kjjh")
	if acVo and activityVoApi:isStart(acVo) == true and playerVoApi:getPlayerLevel() >= acVo.acCfg.levelLimit then
		local function callback()
			self:initContent()
		end
		acBjkjjhVoApi:requestInitData(callback)
	else
		self:initContent()
	end

	return self.bgLayer
end

function tenderMainDialogTab2:initContent()

	local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-45,G_VisibleSizeHeight-190))
    contentBg:setAnchorPoint(ccp(0.5,1))
    contentBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-173)
    contentBg:setTouchPriority(-(self.layerNum-1)*20-1)
    contentBg:setOpacity(0)
    self.bgLayer:addChild(contentBg,1)

    local bgWidth = contentBg:getContentSize().width
    local bgHeight = contentBg:getContentSize().height

    self:refreshTv()

    local topBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("mergedShop_topBg.png",CCRect(45, 30, 10, 10),function ( ) end)
    topBgSp:setContentSize(CCSizeMake(bgWidth,100))
    topBgSp:setAnchorPoint(ccp(0.5,1))
    topBgSp:setPosition(bgWidth/2,bgHeight)
    contentBg:addChild(topBgSp)

	-- 任务栏数量
    self.taskNumLb = GetTTFLabel(getlocal("tender_task_slot_name",{self.taskNum,self.taskSlotNum}),G_t11)
    self.taskNumLb:setAnchorPoint(ccp(0,0.5))
    self.taskNumLb:setPosition(15,topBgSp:getContentSize().height/2)
    topBgSp:addChild(self.taskNumLb)

    -- 增加人物栏
    local function addTaskNumHandler()
    	PlayEffect(audioCfg.mouseClick)
    	vipVoApi:showRechargeDialog(self.layerNum+1,2)
    end
    local addTaskNumItem=GetButtonItem("acc_more_btn.png","acc_more_btnDown.png","acc_more_btnDown.png",addTaskNumHandler)
    addTaskNumItem:setAnchorPoint(ccp(0,0.5))
    addTaskNumItem:setPosition(self.taskNumLb:getPositionX()+self.taskNumLb:getContentSize().width+15,self.taskNumLb:getPositionY())

    local function infoHandler()
    	PlayEffect(audioCfg.mouseClick)
        local td=smallDialog:new()
        local tabStr = {"\n",getlocal("tender_task_info_6"),getlocal("tender_task_info_5"),getlocal("tender_task_info_4"),getlocal("tender_task_info_3"),getlocal("tender_task_info_2"),getlocal("tender_task_info_1",{math.ceil(tenderCfg.main.addTaskTime/3600),tenderCfg.main.refreshPrice}),"\n"}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local infoItem=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",infoHandler)
    infoItem:setAnchorPoint(ccp(1,0.5))
    infoItem:setPosition(bgWidth-10,addTaskNumItem:getPositionY())

    local addTaskNumMenu=CCMenu:createWithItem(addTaskNumItem)
    addTaskNumMenu:addChild(infoItem)
    addTaskNumMenu:setPosition(0,0)
    addTaskNumMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    topBgSp:addChild(addTaskNumMenu)

    -- 任务刷新倒计时
    self.refreshTimeLb = GetTTFLabel("",G_getLS(G_t11,16))
    self.refreshTimeLb:setAnchorPoint(ccp(1,0.5))
    self.refreshTimeLb:setPosition(infoItem:getPositionX()-infoItem:getContentSize().width-25,infoItem:getPositionY())
    topBgSp:addChild(self.refreshTimeLb)

    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    tvBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-25,bgHeight-100))
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setPosition(bgWidth/2,0)
    tvBg:setTouchPriority(-(self.layerNum-1)*20-1)
    tvBg:setOpacity(0)
    contentBg:addChild(tvBg,1)

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-265)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    self.tvBgWidth = tvBg:getContentSize().width
    local function callBack(...)
	   	return self:eventHandler(...)
	end
	local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvBg:getContentSize().width,tvBg:getContentSize().height-10),nil)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
	self.tv:setPosition(ccp(0,5))
	tvBg:addChild(self.tv)
	self.tv:setMaxDisToBottomOrTop(80)
end

function tenderMainDialogTab2:refreshTv(notReset,notData)
	if notData==nil then
		self.taskList = tenderVoApi:getTaskList()
	    self.taskNum = SizeOfTable(self.taskList)
	    self.taskSlotNum = tenderVoApi:getTaskSlotNum()
	end
    if self.bgLayer and self.tv then
    	local recordPoint=self.tv:getRecordPoint()
    	self.cellBgTb = {}
		self.tv:reloadData()
		if notReset==true then
			self.tv:recoverToRecordPoint(recordPoint)
		end
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function tenderMainDialogTab2:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return self.taskSlotNum+3
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
	    if self.expandIdx["k"..idx]~=nil then
			tmpSize=CCSizeMake(self.tvBgWidth,self.expandHeight)
		else
			tmpSize=CCSizeMake(self.tvBgWidth,self.normalHeight)
		end
	    return tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		if idx<self.taskSlotNum then
			self:loadCCTableViewCell(cell,idx)
		end

		return cell
	elseif fn=="ccTouchBegan" then
	   return true
   	elseif fn=="ccTouchMoved" then
   	elseif fn=="ccTouchEnded"  then
   	end
end

--创建或刷新CCTableViewCell
function tenderMainDialogTab2:loadCCTableViewCell(cell,idx)
		
	local cellData = self.taskList[idx+1]

    local expanded=false
	if self.expandIdx["k"..idx]==nil then
	    expanded=false
	else
	    expanded=true
	end
	if expanded==true then
	    cell:setContentSize(CCSizeMake(self.tvBgWidth,self.expandHeight))
	else
	    cell:setContentSize(CCSizeMake(self.tvBgWidth,self.normalHeight))
	end

    local function cellClick(hd,fn,index)
    	if (index-1000)<self.taskNum then
	    	self:cellClick(index)
	    end
    end
    local bgPicName = "tender_cell_null.png"
    if cellData then
    	bgPicName = "nbSkillBorder1.png"
    end
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName(bgPicName,CCRect(79, 43, 1, 1),cellClick)
    backSprie:setContentSize(CCSizeMake(self.tvBgWidth-20,140))
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setTag(1000+idx)
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
	backSprie:setPosition(ccp(self.tvBgWidth/2,cell:getContentSize().height-3))
    cell:addChild(backSprie,1)

    self.cellBgTb[idx+1] = backSprie

    local bgWidth = backSprie:getContentSize().width
    local bgHeight = backSprie:getContentSize().height

    local btnScale = 0.7
    if cellData then

    	local taskCfg = tenderCfg.taskList[cellData[1]]

    	local headLineSp = CCSprite:createWithSpriteFrameName("tender_cell_head_line_"..taskCfg.color..".png")
	    headLineSp:setAnchorPoint(ccp(1,0.5))
	    headLineSp:setPosition(-5,bgHeight/2)
	    headLineSp:setScale(bgHeight/headLineSp:getContentSize().height)
	    backSprie:addChild(headLineSp)

    	local signSp = CCSprite:createWithSpriteFrameName("tender_cell_head_sign_"..taskCfg.color..".png")
	    signSp:setAnchorPoint(ccp(0,0.5))
	    signSp:setPosition(15,bgHeight-30)
	    backSprie:addChild(signSp)

	    if cellData[2]==1 then
		    local buyFlagSp = CCSprite:createWithSpriteFrameName("tender_task_buy_flag.png")
		    buyFlagSp:setAnchorPoint(ccp(1,1))
		    buyFlagSp:setPosition(bgWidth-2,bgHeight-5)
		    backSprie:addChild(buyFlagSp)
		end

	    -- 任务名称
	    local taskNameLb = GetTTFLabelWrap(getlocal("tender_task_name_"..taskCfg.taskType),G_getLS(22,20),CCSizeMake(bgWidth-110,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	    taskNameLb:setAnchorPoint(ccp(0,1))
	    taskNameLb:setPosition(signSp:getPositionX()+signSp:getContentSize().width+5,signSp:getPositionY()+taskNameLb:getContentSize().height/2)
	    backSprie:addChild(taskNameLb)
	    taskNameLb:setColor(G_tenderPropColor[taskCfg.color])

	    local status = 0
	    local statusStr = getlocal("tender_task_status_0")
	    if cellData[3]>0 then
		    local leftTime = cellData[3] - base.serverTime
		    if leftTime>0 then
		    	status = 1
		    	statusStr = getlocal("tender_task_status_1",{GetTimeStr(leftTime)})
		    else
		    	status = 2
		    	statusStr = getlocal("activity_wanshengjiedazuozhan_complete")
		    end
		end
	    -- 任务状态
	    local taskStatuLb = GetTTFLabelWrap(statusStr,G_getLS(22,20),CCSizeMake(260,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
	    taskStatuLb:setAnchorPoint(ccp(0,0))
	    taskStatuLb:setPosition(taskNameLb:getPositionX(),15)
	    if status==2 then
	    	taskStatuLb:setColor(G_ColorEquipGreen)
	    elseif status==1 then
	    	self.timeLbTb[idx+1] = taskStatuLb
	    end
	    backSprie:addChild(taskStatuLb)

	    local cellMenu=CCMenu:create()
	    if cellData[3]>0 then -- 执行中，显示领奖按钮

	    	local function rewardHandler()
		    	PlayEffect(audioCfg.mouseClick)
		    	local leftTime1 = cellData[3] - base.serverTime
		    	if leftTime1>0 then
		    		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_task_not_complete"),28)
		    		do return end
		    	end
		    	local function requestCallBack()
		    		local rewardTb = taskCfg.get
		    		rewardTb = FormatItem(rewardTb)

		    		local buffData = G_findBuffData("b12")
		            if buffData then
		            	for k,v in pairs(rewardTb) do
		            		if v.key=="exp" then
		            			v.num=math.floor(v.num*(1+buffData.rate))
		            		end
		            	end
		            end
					-- 补给科技进化活动的特殊处理
					local acVo = activityVoApi:getActivityVo("kjjh")
					if acVo and activityVoApi:isStart(acVo) == true and acBjkjjhVoApi:checkNeedDeal(cellData[1]) == true then
						for kk,vv in pairs(rewardTb) do
							-- 可以额外获得道具的标识
							local chargeFlag = acBjkjjhVoApi:hasCharge()
							local addItemNum = acBjkjjhVoApi:getBuffInfo("b2").value
							if chargeFlag == true and acBjkjjhVoApi:checkCanAddNum(vv.type, vv.key) then
								vv.num = vv.num + addItemNum
							end
						end
					end

		    		G_showRewardTip(rewardTb)
		    		self.expandIdx = {}
		    		self:refreshTv()
		    	end
		    	tenderVoApi:requestTaskReward(requestCallBack,idx+1,cellData[1],0)
		    end
		    local rewardItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",rewardHandler,nil,getlocal("activity_continueRecharge_reward"),26)
		    rewardItem:setAnchorPoint(ccp(1,0))
		    rewardItem:setPosition(bgWidth-20,15)
		    rewardItem:setScale(btnScale)

		    local function doubleRewardHandler()
		    	PlayEffect(audioCfg.mouseClick)
		    	local leftTime1 = cellData[3] - base.serverTime
		    	if leftTime1>0 then
		    		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_task_not_complete"),28)
		    		do return end
		    	end
		    	local function requestCallBack()
		    		local rewardTb = taskCfg.get
		    		rewardTb = FormatItem(rewardTb)

		    		local buffData = G_findBuffData("b12")
		    		for k,v in pairs(rewardTb) do
		    			if v.key=="exp" then
		    				if buffData then
		    					v.num = math.floor(v.num * (1 + buffData.rate)) * 2
		    				else
		    					v.num = math.floor(v.num * 2)
		    				end
		    			end

						-- 补给科技进化活动的特殊处理
						local acVo = activityVoApi:getActivityVo("kjjh")
						if acVo and activityVoApi:isStart(acVo) == true and acBjkjjhVoApi:checkNeedDeal(cellData[1]) == true then
							-- 可以额外获得道具的标识
							local chargeFlag = acBjkjjhVoApi:hasCharge()
							local addItemNum = acBjkjjhVoApi:getBuffInfo("b2").value
							if chargeFlag == true and acBjkjjhVoApi:checkCanAddNum(v.type, v.key) then
								v.num = v.num + addItemNum
							end
						end
		    		end
		    		G_showRewardTip(rewardTb)
		    		self.expandIdx = {}
		    		self:refreshTv()
		    	end

		    	local function okHandler()
		    		local costGems = taskCfg.doublePrice
		    		local needGems = costGems - playerVoApi:getGems()
	                if needGems>0 then
	                    GemsNotEnoughDialog(nil,nil,needGems,self.layerNum + 1,costGems)
	                else
	                	tenderVoApi:requestTaskReward(requestCallBack,idx+1,cellData[1],taskCfg.doublePrice)
	                end
		    	end
		    	smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),okHandler,getlocal("dialog_title_prompt"),getlocal("tender_task_double_prompt",{taskCfg.doublePrice}),nil,self.layerNum+1)
		    end
		    local doubleRewardItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",doubleRewardHandler,nil,getlocal("tender_task_double_reward"),26)
		    doubleRewardItem:setAnchorPoint(ccp(1,0))
		    doubleRewardItem:setPosition(rewardItem:getPositionX()-rewardItem:getContentSize().width*btnScale-20,15)
			doubleRewardItem:setScale(btnScale)

		    cellMenu:addChild(rewardItem)
		    cellMenu:addChild(doubleRewardItem)

		    if status~=2 then
		    	rewardItem:setEnabled(false)
		    	doubleRewardItem:setEnabled(false)
		    end
	    else
	    	local function doTaskHandler()
		    	PlayEffect(audioCfg.mouseClick)
		    	if taskCfg.taskType==3 then
		    		tenderVoApi:showTaskExecuteSelectDialog(self.layerNum+1,self,idx+1,cellData[1],taskCfg.taskType-1)
			    elseif taskCfg.taskType==2 then
			    	tenderVoApi:showTaskExecuteSelectDialog(self.layerNum+1,self,idx+1,cellData[1],taskCfg.taskType-1)
			    else
			    	local function showDialog()
		    			tenderVoApi:showTaskExecuteSmallDialog(self.layerNum+1,self,idx+1,cellData[1])
			    	end
			    	tenderVoApi:checkRequestOtherData(showDialog,cellData[1])
			    end
		    end
		    local doTaskItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",doTaskHandler,nil,getlocal("tender_task_do"),26)
		    doTaskItem:setAnchorPoint(ccp(1,0))
		    doTaskItem:setPosition(bgWidth-20,15)
	    	doTaskItem:setScale(btnScale)

	    	local function refreshTaskHandler()
		    	PlayEffect(audioCfg.mouseClick)
		    	local function requestCallBack()
		    		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
		    		self:refreshTv()
		    		self:showRefreshAction(idx+1)
		    	end

		    	local function okHandler()
		    		local costGems = tenderCfg.main.refreshPrice
		    		local needGems = costGems - playerVoApi:getGems()
	                if needGems>0 then
	                    GemsNotEnoughDialog(nil,nil,needGems,self.layerNum + 1,costGems)
	                else
	                    tenderVoApi:requestTaskRefresh(requestCallBack,idx+1,cellData[1],costGems)
	                end
		    	end
		    	smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),okHandler,getlocal("dialog_title_prompt"),getlocal("tender_task_refresh_prompt",{tenderCfg.main.refreshPrice}),nil,self.layerNum+1)
		    end
		    local refreshTaskItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",refreshTaskHandler,nil,getlocal("armorMatrix_change"),26)
		    refreshTaskItem:setAnchorPoint(ccp(1,0))
		    refreshTaskItem:setPosition(doTaskItem:getPositionX()-doTaskItem:getContentSize().width*btnScale-20,15)
		    refreshTaskItem:setScale(btnScale)

	    	cellMenu:addChild(refreshTaskItem)
	    	cellMenu:addChild(doTaskItem)
	    end
	    cellMenu:setPosition(0,0)
	    cellMenu:setTouchPriority(-(self.layerNum-1)*20-3)
	    backSprie:addChild(cellMenu)

		if expanded==true then --显示展开信息
		    local function touchHander()
		    end
		    local exBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_detail_bg.png",CCRect(25, 25, 5, 5),function()end)
		    exBg:setContentSize(CCSize(bgWidth-16,cell:getContentSize().height-backSprie:getContentSize().height-10+7))
		    exBg:setAnchorPoint(ccp(0.5,1))
		   	exBg:setPosition(ccp(self.tvBgWidth/2,backSprie:getPositionY()-backSprie:getContentSize().height+7))
		    exBg:setTag(2)
		    cell:addChild(exBg)

			self:exbgCell(exBg,idx)
		end
	else
		-- 任务名称
	    local nullLb = GetTTFLabel(getlocal("tender_task_null"),25)
	    nullLb:setAnchorPoint(ccp(0,0.5))
	    nullLb:setPosition(30,bgHeight/2)
	    backSprie:addChild(nullLb)

	    local function buyHandler()
	    	PlayEffect(audioCfg.mouseClick)
	    	if self.taskNum>=self.taskSlotNum then
	    		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_task_slot_max_prompt"),28)
	    		do return end
	    	end
	    	local function requestCallBack()
	    		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
	    		self:refreshTv(true)
	    	end
	    	
	    	local function okHandler()
	    		local costGems = tenderVoApi:getBuyTaskGems()
	    		local needGems = costGems - playerVoApi:getGems()
                if needGems>0 then
                    GemsNotEnoughDialog(nil,nil,needGems,self.layerNum + 1,costGems)
                else
                    tenderVoApi:requestTaskBuy(requestCallBack,tenderVoApi:getBuyTaskGems())
                end
	    	end
	    	smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),okHandler,getlocal("dialog_title_prompt"),getlocal("tender_task_buy_prompt",{tenderVoApi:getBuyTaskGems()}),nil,self.layerNum+1)
	    end
	    local buyItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",buyHandler,nil,getlocal("buy"),26)
	    buyItem:setAnchorPoint(ccp(1,0.5))
	    buyItem:setPosition(bgWidth-20,bgHeight/2)
	    buyItem:setScale(btnScale)

	    local cellMenu = CCMenu:createWithItem(buyItem)
	    cellMenu:setPosition(0,0)
	    cellMenu:setTouchPriority(-(self.layerNum-1)*20-3)
	    backSprie:addChild(cellMenu)
	end
end

-- 显示任务详细
function tenderMainDialogTab2:exbgCell(parent,idx)
	
	local bgWidth = parent:getContentSize().width
	local bgHeight = parent:getContentSize().height

	local cellData = self.taskList[idx+1]

	if cellData then

		local taskCfg = tenderCfg.taskList[cellData[1]]
		
		-- 任务描述
	    local taskDescLb = GetTTFLabelWrap(tenderVoApi:getTaskDesc(cellData[1]),G_t11,CCSizeMake(bgWidth-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	    taskDescLb:setAnchorPoint(ccp(0,1))
	    taskDescLb:setPosition(25,bgHeight-15)
	    parent:addChild(taskDescLb)

	    -- 奖励文字
	    local rewardLb = GetTTFLabelWrap(getlocal("donateReward"),G_t11,CCSizeMake(bgWidth-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	    rewardLb:setAnchorPoint(ccp(0,0.5))
	    rewardLb:setPosition(25,bgHeight/2+35)
	    parent:addChild(rewardLb)

	    local rewardTb = taskCfg.get
		rewardTb = FormatItem(rewardTb)
	    local rewardNum = SizeOfTable(rewardTb)
	    local posXTb = G_getIconSequencePosx(1,110,65,6)

		-- 额外奖励解锁的补给科技进化活动入口
		local acVo = activityVoApi:getActivityVo("kjjh")
		local chargeFlag
		if acVo and activityVoApi:isStart(acVo) == true and acBjkjjhVoApi:checkNeedDeal(cellData[1]) == true then
			-- 可以额外获得道具的标识
			chargeFlag = acBjkjjhVoApi:hasCharge()

			local boxBg = G_addSp(parent, ccp(65, 100), "ac_kjjh_boxBg.png" , {anchorCcp=ccp(0.5, 0.5), scale=0.7, childNum=1})
			local boxIcon = G_addSp(parent, ccp(boxBg:getPositionX(), boxBg:getPositionY()), "ac_kjjh_boxIcon.png" , {anchorCcp=ccp(0.5, 0.5), childNum=2, scale=0.7})
			if chargeFlag == false then
				local function gotoAcCharge()
					if G_checkClickEnable()==false then
						do
							return
						end
					else
						base.setWaitTime=G_getCurDeviceMillTime()
					end
					PlayEffect(audioCfg.mouseClick)
	
					local function onConfirm()
						G_closeAllCommonDialog()
						acBjkjjhVoApi:showDialog(self.layerNum)
					end
					local tipStr = getlocal("ac_kjjh_lb_tipsJump2")
					smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),tipStr,nil,self.layerNum+1)
				end
				G_addSp(parent, ccp(boxBg:getPositionX(), boxBg:getPositionY()), "ac_kjjh_lockBg.png" , {anchorCcp=ccp(0.5, 0.5), childNum=3, touchNum=4, layerNum=self.layerNum, callFun=gotoAcCharge, scale=0.7})
			end
			posXTb = G_getIconSequencePosx(1,90,155,6)
		end

	    local iconHeight = 70
	    for k,v in pairs(rewardTb) do

	    	--local resSp = G_getItemIcon(v)
			local resSp = G_getItemIcon(v,120,true,self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, true, nil, 1)
            local iconScale = iconHeight/resSp:getContentSize().height
			resSp:setTouchPriority(-(self.layerNum-1)*20-4)
            resSp:setScale(iconScale)
            resSp:setPosition(posXTb[k],100)
            parent:addChild(resSp,2)

            local tmpBgSp = tolua.cast(resSp:getChildByTag(1501),"CCSprite")
            if tmpBgSp then
            	tmpBgSp:removeFromParentAndCleanup(true)
            	tmpBgSp = nil
            end

            local iconBgSp = CCSprite:createWithSpriteFrameName("iconBg_blue.png")
            iconBgSp:setPosition(resSp:getPositionX(),resSp:getPositionY())
            iconBgSp:setScale(iconHeight/iconBgSp:getContentSize().height)
            iconBgSp:setTag(199)
            parent:addChild(iconBgSp,1)

            local resNameLb = GetTTFLabelWrap(v.name,20,CCSizeMake(130,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            resNameLb:setAnchorPoint(ccp(0.5,1))
            resNameLb:setPosition(resSp:getPositionX(),resSp:getPositionY()-iconHeight/2-5)
            parent:addChild(resNameLb,2)
			resNameLb:setVisible(false)

            local numLb = GetTTFLabel("x"..FormatNumber(v.num),20)
            numLb:setAnchorPoint(ccp(1, 0))
            numLb:setPosition(resSp:getPositionX()+iconHeight/2-5, resSp:getPositionY()-iconHeight/2+5)
            parent:addChild(numLb, 2)

            local buffData = G_findBuffData("b12")
            if buffData and v.key=="exp" then
            	resNameLb:setColor(G_ColorGreen2)
            	numLb:setColor(G_ColorGreen2)
            	local xxNum=FormatNumber(v.num*(1+buffData.rate))
            	numLb:setString("x"..xxNum)
            end
			if acVo and activityVoApi:isStart(acVo) == true and acBjkjjhVoApi:checkNeedDeal(cellData[1]) == true then
				if acBjkjjhVoApi:checkCanAddNum(v.type, v.key) then
					local highLightSp = G_addSp(parent, ccp(resSp:getPositionX(), resSp:getPositionY()), "ac_kjjh_extraItemBg.png" , {anchorCcp=ccp(0.5, 0.5), childNum=3})
					highLightSp:setScale(iconHeight/G_getH(highLightSp))
					if chargeFlag == true then --  文字提示
						G_addWrapLb(parent, ccp(resSp:getPositionX(), resSp:getPositionY()-(iconHeight/2)-10), getlocal("ac_kjjh_lb_addDesc"), G_getLS(18, 16), 80, {anchorCcp=ccp(0.5, 1), lbType="center", fColor=G_ColorRed})
					end
				end
			end
	    end

	    if cellData[3]==0 then
	    	local function removeHandler()
		    	PlayEffect(audioCfg.mouseClick)
		    	local function requestCallBack()
		    		self.expandIdx = {}
		    		self:refreshTv()
		    	end
		    	local function okHandler()
		    		tenderVoApi:requestTaskRemove(requestCallBack,idx+1,cellData[1])
		    	end
		    	smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),okHandler,getlocal("dialog_title_prompt"),getlocal("tender_task_remove_prompt"),nil,self.layerNum+1)
		    end
		    local removeItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",removeHandler,nil,getlocal("email_delete"),26)
		    removeItem:setAnchorPoint(ccp(1,0))
		    removeItem:setPosition(bgWidth-12,bgHeight/2+20)
		    removeItem:setScale(0.7)

		    local cellMenu = CCMenu:createWithItem(removeItem)
		    cellMenu:setPosition(0,0)
		    cellMenu:setTouchPriority(-(self.layerNum-1)*20-3)
		    parent:addChild(cellMenu)
	    end
	end
end

--点击了cell或cell上某个按钮
function tenderMainDialogTab2:cellClick(idx)
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        PlayEffect(audioCfg.mouseClick)
        if self.expandIdx["k"..(idx-1000)]==nil then
            self.expandIdx["k"..(idx-1000)]=idx-1000
            self.tv:openByCellIndex(idx-1000,self.normalHeight)
        else
            self.expandIdx["k"..(idx-1000)]=nil
            self.tv:closeByCellIndex(idx-1000,self.expandHeight)
        end
    end
end

function tenderMainDialogTab2:tick()
	
	if self.isDataRefreshing==true then
		do return end
	end

	if self.taskNumLb then
		self.taskNumLb:setString(getlocal("tender_task_slot_name",{self.taskNum,self.taskSlotNum}))
	end

	if self.refreshTimeLb then
		local cdTime = tenderVoApi:nextTaskTime()-base.serverTime
		if cdTime>0 then
			self.refreshTimeLb:setVisible(true)
			self.refreshTimeLb:setString(getlocal("tender_task_new_time",{GetTimeStr(cdTime)}))
		elseif cdTime==0 or cdTime==-1 then
			self.refreshTimeLb:setVisible(false)
			local function requestCallBack()
				self:refreshTv()
				self.isDataRefreshing = false
			end
			self.isDataRefreshing = true
            tenderVoApi:refreshData(requestCallBack)
		end
	end

	if self.timeLbTb then
		for k,v in pairs(self.timeLbTb) do
			local cellData = self.taskList[k]
			if cellData then
				local leftTime = cellData[3]-base.serverTime
				if leftTime>0 then
					v:setString(getlocal("tender_task_status_1",{GetTimeStr(leftTime)}))
				else
					self.timeLbTb = {}
					if self.tv then
						self.isDataRefreshing = true
						self:refreshTv(true,true)
						self.isDataRefreshing = false
					end
					do break end
				end
			end
		end
	end
end

function tenderMainDialogTab2:showRefreshAction(cellIdx)
	print("showRefreshAction",cellIdx,self.cellBgTb[cellIdx])
	if self.cellBgTb and self.cellBgTb[cellIdx] then
		local bgSp = self.cellBgTb[cellIdx]
		local spcSp=CCSprite:createWithSpriteFrameName("buy_light_0.png")
		spcSp:setAnchorPoint(ccp(0.5,0.5))
	    spcSp:setPosition(getCenterPoint(bgSp))
		spcSp:setScaleX(bgSp:getContentSize().width/spcSp:getContentSize().width)
	    spcSp:setScaleY(bgSp:getContentSize().height/spcSp:getContentSize().height)
	    bgSp:addChild(spcSp,31)
	    local spcArr=CCArray:create()
	    for kk=0,11 do
	        local nameStr="buy_light_"..kk..".png"
	        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
	        spcArr:addObject(frame)
	    end
	    local animation=CCAnimation:createWithSpriteFrames(spcArr)
	    animation:setDelayPerUnit(0.04)
	    local animate=CCAnimate:create(animation)
	    local function removeSelf()
	    	if spcSp then
	    		spcSp:removeFromParentAndCleanup(true)
	    		spcSp = nil
	    	end
	    end
	    local callBackFunc = CCCallFunc:create(removeSelf)
	    local seq = CCSequence:createWithTwoActions(animate,callBackFunc)
	    spcSp:runAction(seq)
	end		    
end

function tenderMainDialogTab2:dispose()
	
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	self.taskNumLb = nil
	self.refreshTimeLb = nil
	self.timeLbTb = nil

	self.isDataRefreshing = nil

	self.cellBgTb = nil

end
