playerTroopsTenDialog=smallDialog:new()

function playerTroopsTenDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function playerTroopsTenDialog:init(isTouch,isuseami,layerNum,bgSrc,dialogSize,bgRect,callFun,dataTb)
    self.layerNum=layerNum
    self.isTouch=istouch
    self.isUseAmi=isuseami
    self.callFun=callFun
    self.dataTb=dataTb
    self.dataTb2={}
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,bgRect,function()end)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=dialogSize
    self.bgLayer:setContentSize(self.bgSize)
    self.dialogLayer:addChild(self.bgLayer,2)
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        if callFun then
            callFun()
        end
        return self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(dialogSize.width-closeBtnItem:getContentSize().width-8,dialogSize.height-closeBtnItem:getContentSize().height-8))
    dialogBg:addChild(self.closeBtn)
    
    local titleLb=GetTTFLabel(getlocal("player_troop_tip_title"),22)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(dialogSize.width*0.5,dialogSize.height-titleLb:getContentSize().height/2-10))
    dialogBg:addChild(titleLb)

    local function tvcall(...)
        return self:tvCallBack(...)
    end
    local hd=LuaEventHandler:createHandler(tvcall)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(dialogSize.width-10,dialogSize.height-200),nil)
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-2)
    self.tv:setPosition(ccp(5,110))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
    
    local function sureFun(handler,fn,idx,cel)
         PlayEffect(audioCfg.mouseClick)
         if callFun then
            callFun()
         end
         self:close()
    end
    local oneItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",sureFun,2,getlocal("ok"),22)
    local oneMenu=CCMenu:createWithItem(oneItem);
    oneMenu:setPosition(ccp(dialogSize.width*0.5,50))
    oneMenu:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(oneMenu)
    self.sureBtn=oneItem
    self.sureBtn:setVisible(false)

    local function quickFun()
        PlayEffect(audioCfg.mouseClick)
        if self.tv then
            self.bgLayer:stopAllActions()
            self.dataTb2=self.dataTb
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            recordPoint.y=0
            self.tv:recoverToRecordPoint(recordPoint)
        end
        self.quickBtn:setVisible(false)
        self.sureBtn:setVisible(true)
    end
    local tenItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",quickFun,2,getlocal("gemCompleted"),22)
    local tenMenu=CCMenu:createWithItem(tenItem);
    tenMenu:setPosition(ccp(dialogSize.width*0.5,50))
    tenMenu:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(tenMenu)
    self.quickBtn=tenItem

    self:show()
    self:shoEff()

    sceneGame:addChild(self.dialogLayer,self.layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    return self.dialogLayer
end

function playerTroopsTenDialog:shoEff()
    local acArr=CCArray:create()
    for k,v in pairs(self.dataTb) do
        local function showNextMsg()
            table.insert(self.dataTb2,v)
            self.tv:insertCellAtIndex(k-1)

            if k==SizeOfTable(self.dataTb) then
                self.quickBtn:setVisible(false)
                self.sureBtn:setVisible(true)
            end
        end
        local callFunc1=CCCallFuncN:create(showNextMsg)
        local delay=CCDelayTime:create(0.5)

        acArr:addObject(delay)
        acArr:addObject(callFunc1)

    end
    local seq=CCSequence:create(acArr)
    self.bgLayer:runAction(seq)
end

function playerTroopsTenDialog:tvCallBack(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.dataTb2)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(self.bgSize.width-20,90)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bgSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg9.png", CCRect(9,9,2,2),function()end)
        bgSprie:setContentSize(CCSizeMake(self.bgSize.width-30,80))
        bgSprie:setAnchorPoint(ccp(0,0))
        bgSprie:setPosition(ccp(10,5))
        cell:addChild(bgSprie)

        --失败
        local state=self.dataTb2[idx+1][1]
        local curLevel=self.dataTb2[idx+1][2]
        local color,str2,str3
        if state==1 then--成功
            color=G_ColorGreenNew
            local addNum=playerVoApi:getTroopsNumByLv(curLevel)
            str2=getlocal("player_troop_level_lb2",{curLevel})
            str3=getlocal("player_troop_level_lb3",{addNum})

            local playerTroops=playerVoApi:getTroops()
            if playerTroops>=50 and (playerTroops%5)==0 then
                local message={key="chatSystemMessage1",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),playerTroops}}
                chatVoApi:sendSystemMessage(message)
            end
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("player_info_leader_prompt_success",{playerVoApi:getTroopsNum()}),28)
            mainUI:commandedLevelUpgrade()
        elseif state==0 then--失败
            color=G_ColorRed
            str2=getlocal("fight_content_result_defeat")
            str3=playerVoApi:getSuccessNum(curLevel)
        elseif state==2 then--达到上限
            local lb1 = GetTTFLabel(getlocal("player_troop_level_lb4"),22)
            lb1:setAnchorPoint(ccp(0,0.5))
            lb1:setPosition(ccp(10, 40))
            bgSprie:addChild(lb1)
            return cell
        end

        local lb1 = GetTTFLabel(getlocal("player_troop_level_lb1",{idx+1}),22)
        lb1:setAnchorPoint(ccp(0,1))
        lb1:setPosition(ccp(10, 70))
        bgSprie:addChild(lb1)

        local lb2 = GetTTFLabel(str2,22)
        lb2:setAnchorPoint(ccp(0,1))
        lb2:setPosition(ccp(lb1:getPositionX()+lb1:getContentSize().width+10,lb1:getPositionY()))
        bgSprie:addChild(lb2)
        lb2:setColor(color)

        local lb3 = GetTTFLabel(str3,22)
        lb3:setAnchorPoint(ccp(0,0))
        lb3:setPosition(ccp(lb1:getPositionX(),10))
        bgSprie:addChild(lb3)
        lb3:setColor(color)

        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function playerTroopsTenDialog:getSuccessNum(level)
    local commandedSpeed=playerCfg.commandedSpeed[playerVoApi:getVipLevel()+1]
    local str4 = getlocal("tip_succeedRate",{playerVoApi:getTroopsSuccessByLv(level)})
    if commandedSpeed>0 and playerVoApi:getTroops()<playerVoApi:getMaxLvByKey("roleMaxLevel") then
        local commandedSpeedStr=commandedSpeed*playerVoApi:getTroopsSuccessByLv(level)
        str4 = getlocal("tip_succeedRate",{playerVoApi:getTroopsSuccessByLv(level)}).."+"..commandedSpeedStr.."%"
    end
    
    --提高统率概率的活动 "data":{"attackIsland":{"propRate":0.3,"exp":0.2},"troopsup":{"upRate":0.1},"attackChallenge":{"exp":0.2}}
    local luckupActive=activityVoApi:getActivityVo("luckUp")
    if luckupActive and playerVoApi:getTroops()<playerVoApi:getMaxLvByKey("roleMaxLevel") then
        if luckupActive.otherData and luckupActive.st and luckupActive.et and base.serverTime>luckupActive.st and base.serverTime<luckupActive.et  then
            if luckupActive.otherData.troopsup and luckupActive.otherData.troopsup.upRate then
                local upRate=tonumber(luckupActive.otherData.troopsup.upRate)
                local sPersent=playerVoApi:getTroopsSuccessByLv(level)
                str4 = str4.."+"..sPersent*upRate.."%"
            end
        end
    end
    return str4
end

function playerTroopsTenDialog:dispose()
end
