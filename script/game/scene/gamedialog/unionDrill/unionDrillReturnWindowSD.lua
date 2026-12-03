-- 联合军演 提示玩家返回副本的浮窗  在最高层（100层）
unionDrillReturnWindowSD=smallDialog:new()

function unionDrillReturnWindowSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function unionDrillReturnWindowSD:init(layerNum)

    self.layerNum=layerNum
    self.isTouch=false
    self.isUseAmi=true
    self.bgSize=CCSizeMake(320,G_getLS(190,205))

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    -- self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setPosition(ccp(0,0))
    sceneGame:addChild(self.dialogLayer,layerNum)

    function clickToWindow()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:close()
        G_closeAllCommonDialog()
        G_closeAllSmallDialog()
        unionDrillVoApi:showMainDialog(3)
        unionDrillVoApi:checkShowListOrInfo(4)
    end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("unionDrill_window.png",CCRect(60,60,1,1),clickToWindow)
    self.bgLayer=dialogBg
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-250)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-2)
    self.dialogLayer:addChild(self.bgLayer,2)
    
    local titleLb=GetTTFLabel(getlocal("unionDrill_title"),G_t5)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(self.bgSize.width/2,self.bgSize.height-15)
    dialogBg:addChild(titleLb)

    local diffLb = GetTTFLabelWrap(getlocal("alliance_fuben_difficulty")..getlocal("unionDrill_diff"..unionDrillVoApi:getFubenDifficultLv()),G_getLS(G_t5,16),CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    diffLb:setAnchorPoint(ccp(0.5,0.5))
    diffLb:setPosition(self.bgSize.width/2,self.bgSize.height-50)
    dialogBg:addChild(diffLb)

    self:refreshContent()

    self:show()

    local function refreshListener(event,data)
        if self:checkCanRefresh() == false then
            do return end
        end
        if data and data.rid == unionDrillVoApi:getMyRoomId() then
            if self.listenerFlag == true then
                do return end
            end
            self.listenerFlag = true
            if data.flag==1 then -- 副本开启
                local function requestCallBack()
                    self:refreshContent()
                    self.listenerFlag = nil
                end
                unionDrillVoApi:requestRoomListData(requestCallBack)
            elseif data.flag==3 then -- 副本敌军死亡
                local function requestCallBack()
                    self:refreshContent()
                    self.listenerFlag = nil
                end
                unionDrillVoApi:requestRoomListData(requestCallBack)
            elseif data.flag==4 then -- 副本结束
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_windowPrompt1"),28)
                self:realClose()
            elseif data.flag==5 then -- 房间信息变化
                self:refreshContent()
                if data.uid and tonumber(data.uid) == playerVoApi:getUid() then
                    self:realClose()
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_roomPrompt4"),28)
                else
                    self:refreshContent()
                    local promptIdx = 2 -- 有人离开
                    if data.isAdd == true then 
                        promptIdx = 1 -- 加入了新人
                    end
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_roomPrompt"..promptIdx),28)
                    self.listenerFlag = nil
                end
            elseif data.flag==6 then -- 房间解散
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_roomPrompt3"),28)
                self:realClose()
            end
        end
    end
    self.refreshListener = refreshListener
    if(eventDispatcher:hasEventHandler("unionDrill.window.refresh",refreshListener)==false) then
        eventDispatcher:addEventListener("unionDrill.window.refresh",refreshListener)
    end

    base:addNeedRefresh(self)
end

function unionDrillReturnWindowSD:refreshContent()

    if self.refreshFlag == true then
        do return end
    end

    self.refreshFlag = true

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    self.contentBg:setContentSize(self.bgSize)
    self.contentBg:setPosition(getCenterPoint(self.bgLayer))
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg)

    local posX = 110
    local posY = self.bgSize.height-75
    local iconWidth = 75
    local windowFlag = unionDrillVoApi:getWindowFlag()
    local posXTb = G_getIconSequencePosx(1,100,23,unionDrillCfg.main.maxNum)
    if windowFlag==2 then -- 显示副本信息 
        for k=1,unionDrillCfg.main.maxNum do -- 敌方势力

            local borderSp = CCSprite:createWithSpriteFrameName("unionDrill_circleBg.png")
            borderSp:setPosition(posXTb[k]+iconWidth/2,posY-iconWidth/2+5)
            self.contentBg:addChild(borderSp,1)

            local targetSp = CCSprite:createWithSpriteFrameName(unionDrillVoApi:getIslandPic("n"..k))
            targetSp:setAnchorPoint(ccp(0.5,0.5))
            targetSp:setPosition(borderSp:getPositionX(),borderSp:getPositionY())
            targetSp:setScale(iconWidth/targetSp:getContentSize().height)
            self.contentBg:addChild(targetSp,2)

            if unionDrillVoApi:checkMemberDead("n"..k) then
                local xFlagSp = CCSprite:createWithSpriteFrameName("unionDrill_xFlag.png")
                xFlagSp:setPosition(borderSp:getPositionX(),borderSp:getPositionY())
                self.contentBg:addChild(xFlagSp,3)
            end
        end

        self.leftTimeLb = GetTTFLabelWrap(getlocal("activity_pdd_tab2_list_time",{GetTimeStrForFleetSlot(unionDrillVoApi:getFubenEndTime()-base.serverTime)}),G_getLS(20,16),CCSizeMake(self.bgSize.width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
        self.leftTimeLb:setAnchorPoint(ccp(0.5,0))
        self.leftTimeLb:setPosition(self.bgSize.width/2,10)
        self.contentBg:addChild(self.leftTimeLb)

    else -- 显示房间信息
        local roomInfo = unionDrillVoApi:getRoomInfo()
        for k=1,unionDrillCfg.main.maxNum do
            local userInfo = roomInfo.members["p"..k]
            if userInfo then
                local params = {}
                params.posX = posXTb[k]
                params.posY = posY
                params.headWidth = iconWidth
                params.parent = self.contentBg
                params.pic = userInfo[5]
                params.border = userInfo[6]
                params.add = userInfo[7]
                unionDrillVoApi:addPhoto(params)
            else
                local addFlagSp = CCSprite:createWithSpriteFrameName("unionDrill_addFlag.png")
                addFlagSp:setAnchorPoint(ccp(0.5,0.5))
                addFlagSp:setPosition(posXTb[k]+iconWidth/2,posY-iconWidth/2)
                addFlagSp:setScale(iconWidth/addFlagSp:getContentSize().height)
                self.contentBg:addChild(addFlagSp,2)
            end
        end
        local returnPromptLb = GetTTFLabelWrap(getlocal("unionDrill_windowPrompt"),G_getLS(20,16),CCSizeMake(self.bgSize.width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
        returnPromptLb:setAnchorPoint(ccp(0.5,0))
        returnPromptLb:setPosition(self.bgSize.width/2,10)
        self.contentBg:addChild(returnPromptLb)
    end

    self.refreshFlag = false
end

function unionDrillReturnWindowSD:tick()
    if self.leftTimeLb then
        local time = unionDrillVoApi:getFubenEndTime()
        if time>0 then
            self.leftTimeLb:setString(getlocal("activity_pdd_tab2_list_time",{GetTimeStrForFleetSlot(time-base.serverTime)}))
        end
    end
end

function unionDrillReturnWindowSD:close()
    self:realClose()
end

function unionDrillReturnWindowSD:dispose()
    eventDispatcher:removeEventListener("unionDrill.window.refresh",self.refreshListener)
    base:removeFromNeedRefresh(self)

    self.contentBg = nil
    self.bgLayer = nil
    self = nil

end
