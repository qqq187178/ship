-- 补给舰任务固定消耗面板
tenderTaskExecuteSmallDialog=smallDialog:new()

function tenderTaskExecuteSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogHeight=520
    nc.dialogWidth=G_VisibleSizeWidth-40
    return nc
end

function tenderTaskExecuteSmallDialog:init(layerNum,parent,cellIdx,taskId)
	self.layerNum = layerNum
    self.parent = parent

	local function nilFunc()
	end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),nilFunc)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function closeHandler()
        self:close()
    end

    local function close()
		PlayEffect(audioCfg.mouseClick)
        closeHandler()
	end
	local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
	closeBtnItem:setScale(1.1)
    closeBtnItem:setAnchorPoint(CCPointMake(1,1))
    closeBtnItem:setPosition(ccp(self.dialogWidth-2,self.dialogHeight+5))
         
	local closeBtn = CCMenu:createWithItem(closeBtnItem)
	closeBtn:setTouchPriority(-(layerNum-1)*20-6)
	closeBtn:setPosition(0,0)
	dialogBg:addChild(closeBtn)
    
    local titleLb=GetTTFLabel(getlocal("tender_task_execute_tile"),26)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)
    titleLb:setColor(ccc3(183,247,255))

    local taskCfg = tenderCfg.taskList[taskId]

    local executeTimeLb = GetTTFLabelWrap(getlocal("tender_task_do_time",{GetTimeStr(taskCfg.timeNeed)}),23,CCSizeMake(self.dialogWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    executeTimeLb:setAnchorPoint(ccp(0.5,1))
    executeTimeLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-70))
    dialogBg:addChild(executeTimeLb)

    local contentBg =LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    contentBg:setContentSize(CCSizeMake(self.dialogWidth-4,self.dialogHeight-70-executeTimeLb:getContentSize().height-20-160))
    contentBg:ignoreAnchorPointForPosition(false)
    contentBg:setAnchorPoint(ccp(0.5,1))
    contentBg:setPosition(self.dialogWidth/2,executeTimeLb:getPositionY()-executeTimeLb:getContentSize().height-20)
    dialogBg:addChild(contentBg)

    local iconHeight = 80
    local needTb = FormatItem(taskCfg.cost)
    local canExecute = true
    local iconWidth = 140
    local posXTb = G_getIconSequencePosx(2,iconWidth,contentBg:getContentSize().width/2,SizeOfTable(needTb))
    local costTb = {}
    local costLackTb = {}
    local propType = nil
    for k,v in pairs(needTb) do

        propType = v.type

        local resSp = G_getItemIcon(v)
        local iconScale = iconHeight/resSp:getContentSize().height
        resSp:setScale(iconScale)
        resSp:setPosition(posXTb[k],contentBg:getContentSize().height/2+30)
        contentBg:addChild(resSp)

        local resNameLb = GetTTFLabelWrap(v.name,G_getLS(20,18),CCSizeMake(iconWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        resNameLb:setAnchorPoint(ccp(0.5,1))
        resNameLb:setPosition(resSp:getPositionX(),resSp:getPositionY()-iconHeight/2-5)
        contentBg:addChild(resNameLb)

        local ownNum = tenderVoApi:getTaskPropOwnNum(v.type,v.key)
        local numLb = GetTTFLabel(FormatNumber(ownNum).."/"..FormatNumber(v.num),20)
        numLb:setAnchorPoint(ccp(0.5,1))
        numLb:setPosition(resNameLb:getPositionX(),resNameLb:getPositionY()-resNameLb:getContentSize().height-5)
        contentBg:addChild(numLb)
        if ownNum<v.num then
            canExecute = false
            numLb:setColor(G_ColorRedFlower)
            if ownNum>0 then
                costTb[v.key] = ownNum
            end
            costLackTb[v.key] = v.num - ownNum
        else
            numLb:setColor(G_ColorEquipGreen)
            costTb[v.key] = v.num
        end
    end

    local btnScale = 0.8
    local function executeHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function requestCallBack()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
            self:close()
            if self.parent then
                self.parent:refreshTv()
            end
        end
        local costGems = tenderVoApi:getTaskCostGems(propType,costLackTb)
        costGems = math.ceil(costGems)
        if costGems>0 then
            local function okHandler()
                local needGems = costGems - playerVoApi:getGems()
                if needGems>0 then
                    GemsNotEnoughDialog(nil,nil,needGems,self.layerNum + 1,costGems)
                else
                    tenderVoApi:requestTaskExecute(requestCallBack,cellIdx,taskId,costGems,costTb,costLackTb)
                end
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),okHandler,getlocal("dialog_title_prompt"),getlocal("tender_task_cost_prompt_1",{costGems}),nil,self.layerNum+1)
        else
            tenderVoApi:requestTaskExecute(requestCallBack,cellIdx,taskId,costGems,costTb,costLackTb)
        end
    end
    local executeItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",executeHandler,nil,getlocal("tender_task_do"),26)
    executeItem:setAnchorPoint(ccp(0.5,0.5))
    executeItem:setPosition(self.dialogWidth/2,50)
    executeItem:setScale(btnScale)

    local cellMenu = CCMenu:createWithItem(executeItem)
    cellMenu:setPosition(0,0)
    cellMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    dialogBg:addChild(cellMenu)

    local descLb = GetTTFLabelWrap(getlocal("tender_task_do_bottom_desc"),23,CCSizeMake(self.dialogWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setPosition(self.dialogWidth/2,executeItem:getPositionY()+executeItem:getContentSize().height/2*btnScale+50)
    descLb:setColor(G_ColorRedFlower)
    dialogBg:addChild(descLb)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function tenderTaskExecuteSmallDialog:dispose()
    self.dialogHeight=nil
    self.dialogWidth=nil

    self = nil

end

