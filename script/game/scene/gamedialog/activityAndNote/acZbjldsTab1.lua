-- 配件精炼 精炼任务页签
acZbjldsTab1 ={}
function acZbjldsTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.activeFlag = nil -- 是否活动期,可进行精炼任务

    return nc
end

function acZbjldsTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    return self.bgLayer
end

function acZbjldsTab1:initTableView()

    local function showLog()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        acZbjldsVoApi:openRecord(self.layerNum+1,self)
    end
    local logItem=GetButtonItem6("adj_icon_record.png",showLog)
    logItem:setPosition(G_VisibleSizeWidth-40, G_VisibleSizeHeight-240)

    local menuDesc=CCMenu:createWithItem(logItem)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-6)
    menuDesc:setPosition(0,0)
    self.bgLayer:addChild(menuDesc,10)

    self.activeFlag = acZbjldsVoApi:checkIsActiveStatus()
    self.rewardList = acZbjldsVoApi:getRewardData()
    self.tvNum = SizeOfTable(self.rewardList)
    self.cellH = 155
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-455-15),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(0,15)
    self.tv:setMaxDisToBottomOrTop(50)
    self.bgLayer:addChild(self.tv)

    if base.tjlb ~= 0 then
        local gotoZbx = function()
            G_closeAllCommonDialog()
            mainUiQuickBtn:showDailyHappy("tjlb")
        end
        G_addBtn(self.bgLayer,self.layerNum,ccp(80,G_SH-240),"","ac_zbjlds_box.png","ac_zbjlds_box.png",gotoZbx,{anchorCcp=ccp(0.5,0.5),touchNum=5})
        G_addLb(self.bgLayer,ccp(80,G_SH-290),getlocal("activity_tjlb_title"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    end
end

function acZbjldsTab1:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(G_VisibleSizeWidth,self.cellH)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx + 1
        local cellData = self.rewardList[cellIdx]

        if cellData then

            local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("bagItemBg2.png",CCRect(285, 100, 10, 5),function()end)
            bkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-18, self.cellH-5))
            bkg:setPosition(G_VisibleSizeWidth/2, self.cellH/2)
            cell:addChild(bkg)
            G_addSp(bkg, ccp(G_getW(bkg),0), "bagItemBg3.png", {anchorCcp=ccp(1,0)})
            G_addSp(bkg, ccp(3,G_getH(bkg)-3), "aczjdz_new_titleBg.png", {anchorCcp=ccp(0,1)})

            local bgWidth = bkg:getContentSize().width
            local bgHeight = bkg:getContentSize().height

            local subTitleLb=GetTTFLabelWrap(getlocal("ac_zbjlds_times",{cellData.num}),G_getLS(22,18),CCSizeMake(320,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            subTitleLb:setPosition(20,bgHeight-7)
            subTitleLb:setAnchorPoint(ccp(0,1))
            bkg:addChild(subTitleLb,1)

            local rwdTb = FormatItem(cellData.r)
            local posXTb = G_getIconSequencePosx(1,100,subTitleLb:getPositionX(),#rwdTb)
            local posY = 55
            for k, v in pairs(rwdTb) do
                local itemIconSp,itemIconScale = G_addItem(bkg, self.layerNum, ccp(posXTb[k],posY), 80, v, {anchorCcp=ccp(0,0.5),touchNum=3,isShowNum=true})
            end

            local info = cellData
            local canTouch = true
            local goBtnStr = nil
            local btnPic = "newUI_btn1.png"
            local color = {}
            if info.status == 2 then --前往
                goBtnStr = getlocal("jumpButton")
                if self.activeFlag == false then
                    canTouch = false
                end
                color = {nil, G_ColorRed, nil }
            elseif info.status == 1 then --可以领取
                btnPic = "newUI_btn2.png"
                goBtnStr = getlocal("daily_scene_get")
                color = {nil, G_ColorGreen, nil }
            elseif info.status == 3 then --已经领取
                goBtnStr = getlocal("activity_hadReward")
                canTouch = false
                color = {}
            end
            local function operateHandler()
                if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    if info.status == 2 then --前往
                        G_goToDialog("zd", self.layerNum, true)
                    else --领取 
                        local function rwdCallBack()
                            self:refreshTv()
                        end
                        acZbjldsVoApi:numreward( info.id, rwdCallBack)
                    end
                end
            end
            local operateItem=GetButtonItem6(btnPic,operateHandler,goBtnStr,G_getLS(20,16))
            operateItem:setPosition(bgWidth-95,posY)
            operateItem:setEnabled(canTouch)
            local menu = CCMenu:createWithItem(operateItem)
            menu:setPosition(0,0)
            menu:setTouchPriority(-(self.layerNum-1)*20-3)
            bkg:addChild(menu,1)

            local curNum = info.curNum
            if info.curNum > info.num then
                curNum = info.num
            end
            local progressStr = getlocal("ac_redbagback_lb3", { curNum, info.num})
            local subTitleLb=GetTTFLabelWrap(progressStr,G_t5,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            subTitleLb:setPosition(operateItem:getPositionX(),bgHeight-7)
            subTitleLb:setAnchorPoint(ccp(0.5,1))
            bkg:addChild(subTitleLb,1)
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

function acZbjldsTab1:daDian(type,num)
    local events={}
    if type==1 then
        events={ac_zhongjindazao_1={type=2,value=num}}
    elseif type==2 then
        events={ac_zhongjindazao_2={type=2,value=num}}
    elseif type==3 then
        events={ac_zhongjindazao_3={type=2,value=num}}
    end
    statisticsHelper:behaviorEvents(events)
end

function acZbjldsTab1:tick()
    -- if acZbjldsVoApi:isOpen()==false then
    --     self.touchDialogBg:setVisible(true)
    --     self.touchDialogBg:setPosition(ccp(0,0))
    -- else
    --     self.touchDialogBg:setVisible(false)
    --     self.touchDialogBg:setPosition(ccp(9999,0))
    -- end
    local flag = acZbjldsVoApi:checkIsActiveStatus()
    if self.activeFlag ~= flag then
        self.activeFlag = flag
        self:refreshTv()
    end
end

function acZbjldsTab1:refreshTv(resetPos)
    if self and self.bgLayer and self.tv and tolua.cast(self.bgLayer,"CCLayer") then
        self.rewardList = acZbjldsVoApi:getRewardData()
        self.tvNum = SizeOfTable(self.rewardList)
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        if resetPos then
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acZbjldsTab1:updateUI()
    local acVo = acZbjldsVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        else
            self:refreshTv(true)
        end
    end
end

function acZbjldsTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    
end
