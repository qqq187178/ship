--战术组件协助探宝奖励小面板
tacLotteryHelpRewardSDialog=smallDialog:new()

function tacLotteryHelpRewardSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.dialogWidth=600
    nc.dialogHeight=700
    nc.tv = nil
    nc.noLb = nil
    G_ap("public/allianceDomain/allianceDomainImage2")
    return nc
end

function tacLotteryHelpRewardSDialog:init(layerNum)
    self.isTouch=nil
    self.layerNum=layerNum
    local function nilFunc()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    
    local titleLb=GetTTFLabel(getlocal("tacLottery_reward_help"),G_t4)
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight - 23))
    dialogBg:addChild(titleLb,1)

    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-5)
    closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(closeBtn)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(G_VisibleSize)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    local descLb=GetTTFLabelWrap(getlocal("tacLottery_rewardSaveMaxDay",{3}),G_t15,CCSizeMake(self.dialogWidth - 20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0,1))
    descLb:setPosition(10,self.dialogHeight-60)
    dialogBg:addChild(descLb)    

    local attBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    attBg:setAnchorPoint(ccp(0.5,0))
    attBg:setPosition(ccp(self.dialogWidth/2,100))
    attBg:setContentSize(CCSizeMake(self.dialogWidth - 4,descLb:getPositionY() - descLb:getContentSize().height-attBg:getPositionY()-10))
    dialogBg:addChild(attBg)

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth - 10,attBg:getContentSize().height),nil)--4是上下间隔
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    self.tv:setPosition(ccp(5,attBg:getPositionY()))
    dialogBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)

    self.noLb = GetTTFLabelWrap(getlocal("email_zanwu"),G_t5,CCSizeMake(G_VisibleSizeWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noLb:setAnchorPoint(ccp(0.5,0.5))
    self.noLb:setPosition(getCenterPoint(attBg))
    attBg:addChild(self.noLb)

    -- 全部领取
    local function getAllRewardHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function getRewadCallback()
            self:close()
        end
        -- print("~~~~~领取全部的协助奖励")
        tacticalVoApi:getLotteryHelpReward(0,getRewadCallback)
    end

    self.getAllRewardBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",getAllRewardHandler,11,getlocal("alien_tech_acceptAll"),G_t8)
    self.getAllRewardBtn:setAnchorPoint(ccp(0.5,0.5))
    local getAllRewardMenu=CCMenu:createWithItem(self.getAllRewardBtn)
    getAllRewardMenu:setPosition(ccp(self.dialogWidth*0.5,50))
    getAllRewardMenu:setTouchPriority(-(layerNum-1)*20-5)
    dialogBg:addChild(getAllRewardMenu)


    if tacticalVoApi:getLotteryHelpRewardTbSize() > 0 then
        self.noLb:setVisible(false)
        self.getAllRewardBtn:setEnabled(true)
    else
        self.noLb:setVisible(true)
        self.getAllRewardBtn:setEnabled(false)
    end
    
    self.refreshData.tableView = self.tv
    self:addForbidSp(self.bgLayer,self.bgSize,self.layerNum)

    sceneGame:addChild(self.dialogLayer,layerNum)
    return self.dialogLayer
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function tacLotteryHelpRewardSDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return tacticalVoApi:getLotteryHelpRewardTbSize()
    elseif fn=="tableCellSizeForIndex" then
        -- local rewardInfo = tacticalVoApi:getLotteryHelpRewardByIndex(idx+1)
        return CCSizeMake(self.dialogWidth-10,240)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellW = self.dialogWidth-10
        local cellH = 240--可能需要动态计算
        local rewardInfo = tacticalVoApi:getLotteryHelpRewardByIndex(idx+1)
        if rewardInfo then
            local subTitleSp=CCSprite:createWithSpriteFrameName("tacLottery_bar.png")
            subTitleSp:setAnchorPoint(ccp(0,1))
            subTitleSp:setPosition(ccp(0,cellH))
            cell:addChild(subTitleSp)
            
            local rewardTitleLb=GetTTFLabel(getlocal("tacLottery_reward_help"),G_t5)
            rewardTitleLb:setPosition(40,subTitleSp:getPositionY() - subTitleSp:getContentSize().height * 0.5)
            rewardTitleLb:setAnchorPoint(ccp(0,0.5))
            cell:addChild(rewardTitleLb)

            local taskQuality = rewardInfo:getTaskQuality()
            local sp = CCSprite:createWithSpriteFrameName("tender_cell_head_sign_"..taskQuality..".png")
            if sp then
                sp:setAnchorPoint(ccp(0,0.5))
                sp:setPosition(ccp(10,rewardTitleLb:getPositionY()))
                cell:addChild(sp)
            end

            local expireTimeLb=GetTTFLabel(G_getDataTimeStr(rewardInfo:getTs()),G_t6)
            expireTimeLb:setPosition(cellW-10,rewardTitleLb:getPositionY())
            expireTimeLb:setAnchorPoint(ccp(1,0.5))
            cell:addChild(expireTimeLb)

            local rewardDescLb=GetTTFLabelWrap(getlocal("tacLottery_reward_help_desc",{rewardInfo:getHelpedUserName()}),G_t5,CCSizeMake(cellW-10, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            rewardDescLb:setPosition(40,cellH-subTitleSp:getContentSize().height-5)
            rewardDescLb:setAnchorPoint(ccp(0,1))
            cell:addChild(rewardDescLb)

            -- 奖励列表
            -- print("-----dmj----len:"..SizeOfTable(rewardVo.reward))
            -- G_dayin(rewardVo.reward)
            local curRewardList = rewardInfo:getReward()
            local rewardVd = self:initRewarListDialog(curRewardList,idx)
            rewardVd:setAnchorPoint(ccp(0,0))
            rewardVd:setPosition(ccp(7,20))
            cell:addChild(rewardVd)
            
            
            -- 领取按钮或者已过期文本
            local function getRewadHandler(tag,object)
                if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                    if G_checkClickEnable() == false then
                        do return end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end

                    PlayEffect(audioCfg.mouseClick)
                    local function getRewadCallback()
                        self:update()
                    end
                    -- print("~~~~领取协助奖励: ",tag)
                    tacticalVoApi:getLotteryHelpReward(tag,getRewadCallback)
                end
            end
            local getRewardBtn=GetButtonItem("aD_btn.png","aD_btnDown.png","aD_btnDown.png",getRewadHandler,idx+1,getlocal("daily_scene_get"),G_t5)
            getRewardBtn:setAnchorPoint(ccp(1,0))
            local getRewardBtnMenu=CCMenu:createWithItem(getRewardBtn)
            getRewardBtnMenu:setPosition(ccp(cellW-10,55))
            getRewardBtnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
            cell:addChild(getRewardBtnMenu)
            getRewardBtnMenu:setTag(idx+1)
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


function tacLotteryHelpRewardSDialog:initRewarListDialog(curRewardList,index)
    local rewardBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    rewardBg:setContentSize(CCSizeMake(self.dialogWidth-150,130))
    rewardBg:setPosition(ccp(0,0))
    rewardBg:setAnchorPoint(ccp(0,0))
    local function callBack2(handler,fn,idx,cell)
        return self:eventHandler2(handler,fn,idx,cell,curRewardList,index)
    end
    local hd2= LuaEventHandler:createHandler(callBack2)
    local tv=LuaCCTableView:createHorizontalWithEventHandler(hd2,CCSizeMake(self.dialogWidth-165,125),nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv:setAnchorPoint(ccp(0,1))
    tv:setPosition(ccp(8,-5))
    rewardBg:addChild(tv,self.layerNum)
    return rewardBg
end


function tacLotteryHelpRewardSDialog:eventHandler2(handler,fn,idx,cel,curRewardList,index)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(curRewardList)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(110,120)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local rewardItem = curRewardList[idx+1]
        if rewardItem then 
            local function showTip()
                if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    PlayEffect(audioCfg.mouseClick)
                    return true
                end
                return false
            end
            local iconSize=90
            local iconSp = G_getItemIcon(rewardItem,iconSize,true,self.layerNum,showTip)
            iconSp:setAnchorPoint(ccp(0,0))
            iconSp:setPosition(ccp(10,30))
            iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
            cell:addChild(iconSp)

            local numLb=GetTTFLabel("x"..rewardItem.num,20)
            numLb:setPosition(iconSize/2+7,8)
            numLb:setAnchorPoint(ccp(0.5,0));
            cell:addChild(numLb,3)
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

function tacLotteryHelpRewardSDialog:update()
    if tacticalVoApi:getLotteryHelpRewardTbSize() > 0 then
        self.noLb:setVisible(false)
        self.getAllRewardBtn:setEnabled(true)
    else
        self.noLb:setVisible(true)
        self.getAllRewardBtn:setEnabled(false)
    end
    if self.tv then
        self.tv:reloadData()
    end
end

function tacLotteryHelpRewardSDialog:dispose()
    G_rp("public/allianceDomain/allianceDomainImage2")

    self.dialogWidth=nil
    self.dialogHeight=nil
    self.tv = nil
    self.noLb = nil
    self = nil
end
