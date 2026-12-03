
-- 联合军演 房间列表
unionDrillRoomListDialog=commonDialog:new()

function unionDrillRoomListDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    spriteController:addPlist("public/nbSkill.plist")
    spriteController:addTexture("public/nbSkill.pvr.ccz")
    return nc
end

function unionDrillRoomListDialog:initTableView()

    local posY1,posY2 = 90,200
    self.panelLineBg:setVisible(false)

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    self.cellWidth = G_VisibleSizeWidth
    self.cellHeight = 205
    self.roomList = unionDrillVoApi:getRoomList()
    self.tvNum = SizeOfTable(self.roomList)
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    local tvHeight = G_VisibleSizeHeight-posY1-posY2-10
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,posY2+5)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)

    local noCellLb=GetTTFLabelWrap(getlocal("unionDrill_noRoomPrompt"),G_t4,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    noCellLb:setPosition(G_VisibleSizeWidth/2,self.tv:getPositionY()+tvHeight/2)
    self.bgLayer:addChild(noCellLb,2)
    self.noCellLb = noCellLb
    if self.tvNum>0 then
        noCellLb:setVisible(false)
    end

    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("medal_fuben_bar.png", CCRect(245, 70, 2, 2), function()end)
    bottomBg:setContentSize(CCSizeMake(self.cellWidth-30,155))
    bottomBg:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    bottomBg:setAnchorPoint(ccp(0.5, 0))
    bottomBg:setPosition(G_VisibleSizeWidth/2,30)
    self.bgLayer:addChild(bottomBg)

    local function createHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if unionDrillVoApi:checkFuncOpen()==false then
            do return end
        end
        local quitCdFlag,hasTime = unionDrillVoApi:checkQuitCdTime()
        if quitCdFlag==true then
            local showStr = getlocal("unionDrill_quitCdTime",{hasTime})
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),showStr,28)
            do return end
        end
        local function selectCallBack(diff)
            local function requestCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    unionDrillVoApi:sendSyncData(160,{teamInfo = unionDrillVoApi:getRoomInfo()})
                    unionDrillVoApi:checkShowListOrInfo(self.layerNum)
                    self:close()
                end
            end
            socketHelper:unionDrillCreateRoom(requestCallBack,diff)
        end
        unionDrillVoApi:showSelectDiffSmallDialog(self.layerNum+1,selectCallBack)
    end
    local createItem=GetButtonItem("alienArms_btnBlue.png","alienArms_btnBlue_Down.png","alienArms_btnBlue_Down.png",createHandler,nil,getlocal("unionDrill_roomCreate"),G_getLS(22,18))
    createItem:setAnchorPoint(ccp(0.5,0))
    createItem:setPosition(bottomBg:getContentSize().width/4,15)

    local function joinFastHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if unionDrillVoApi:checkFuncOpen()==false then
            do return end
        end
        if (base.serverTime-unionDrillVoApi:getLastLeaveRoomTime())<unionDrillCfg.main.rejoinInterval then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_leaveTimePrompt",{unionDrillVoApi:getLastLeaveRoomTime()+unionDrillCfg.main.rejoinInterval-base.serverTime}),28)
            do return end
        end
        local quitCdFlag,hasTime = unionDrillVoApi:checkQuitCdTime()
        if quitCdFlag==true then
            local showStr = getlocal("unionDrill_quitCdTime",{hasTime})
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),showStr,28)
            do return end
        end
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                unionDrillVoApi:sendSyncData(162, {teamInfo = unionDrillVoApi:getRoomInfo(), time = sData.ts})
                unionDrillVoApi:checkShowListOrInfo(self.layerNum)
                self:close()
            end
        end
        socketHelper:unionDrillFastJoin(requestCallBack)
    end
    local joinItem=GetButtonItem("alienArms_btnGold.png","alienArms_btnGold_Down.png","alienArms_btnGold_Down.png",joinFastHandler,nil,getlocal("unionDrill_roomJoin"),G_getLS(22,18))
    joinItem:setAnchorPoint(ccp(0.5,0))
    joinItem:setPosition(bottomBg:getContentSize().width*3/4,15)

    local btnMenu = CCMenu:createWithItem(createItem)
    btnMenu:addChild(joinItem)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    btnMenu:setPosition(ccp(0,0))
    bottomBg:addChild(btnMenu)

    self.roomNumLb = GetTTFLabel(getlocal("unionDrill_roomNum",{self.tvNum}),G_getLS(22,18))
    self.roomNumLb:setAnchorPoint(ccp(0,1))
    self.roomNumLb:setPosition(createItem:getPositionX()-createItem:getContentSize().width/2*createItem:getScale(),bottomBg:getContentSize().height-22)
    bottomBg:addChild(self.roomNumLb)

    local function refreshHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function requestCallBack(flag)
            if flag==true then
                self:refreshTv(true)
            end
        end
        unionDrillVoApi:requestRoomListData(requestCallBack)
    end
    local refreshItem=GetButtonItem("unionDrill_refreshBtn.png","unionDrill_refreshBtnDown.png","unionDrill_refreshBtnDown.png",refreshHandler)
    refreshItem:setAnchorPoint(ccp(0,0.5))
    refreshItem:setPosition(self.roomNumLb:getPositionX()+self.roomNumLb:getContentSize().width+10,self.roomNumLb:getPositionY()-self.roomNumLb:getContentSize().height/2)
    btnMenu:addChild(refreshItem)

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-posY1)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local  bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(G_VisibleSizeWidth/2,posY2)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)

    local function refreshListener(event,data)
        if self:checkCanRefresh() == true then
            self:refreshTv(true)
        end
    end
    self.refreshListener = refreshListener
    if(eventDispatcher:hasEventHandler("unionDrill.roomList.refresh",refreshListener)==false) then
        eventDispatcher:addEventListener("unionDrill.roomList.refresh",refreshListener)
    end
end

function unionDrillRoomListDialog:refreshTv(noReset)

    if self.refreshTvFlag == true then
        do return end
    end

    self.refreshTvFlag = true

    self.roomList = unionDrillVoApi:getRoomList()
    self.tvNum = SizeOfTable(self.roomList)

    if self.noCellLb then
        if self.tvNum>0 then
            self.noCellLb:setVisible(false)
        else
            self.noCellLb:setVisible(true)
        end
    end

    if self.roomNumLb then
        self.roomNumLb:setString(getlocal("unionDrill_roomNum",{self.tvNum}))
    end

    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        if noReset~=true then
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end

    self.refreshTvFlag = false
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function unionDrillRoomListDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local index = idx+1
        local roomVo = self.roomList[index]
        if roomVo then

            local roomId = roomVo[1]
            local users = roomVo[2]
            local difficult = roomVo[3]
            local userNumMax = unionDrillCfg.main.maxNum

            local function operateHandler()
                if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    local function joinCallBack(flag)
                        if flag==true then
                            unionDrillVoApi:showRoomInfoDialog(self.layerNum)
                            self:close()
                        else
                            local function requestCallBack()
                                self:refreshTv()
                            end
                            unionDrillVoApi:requestRoomListData(requestCallBack)
                        end
                    end
                    unionDrillVoApi:invitedHandler(joinCallBack,difficult,roomId)
                end
            end

            local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("nbSkillBorder1.png",CCRect(79, 43, 1, 1),function()end)
            backSprie:setContentSize(CCSizeMake(self.cellWidth-40,self.cellHeight-5))
            backSprie:setAnchorPoint(ccp(0.5,0.5))
            backSprie:setIsSallow(false)
            backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
            backSprie:setPosition(self.cellWidth/2+5,self.cellHeight/2)
            cell:addChild(backSprie)

            local bgWidth = backSprie:getContentSize().width
            local bgHeight = backSprie:getContentSize().height

            -- local headLineSp = CCSprite:createWithSpriteFrameName("tender_cell_head_line_"..difficult..".png")
            -- headLineSp:setAnchorPoint(ccp(1,0.5))
            -- headLineSp:setPosition(-5,bgHeight/2)
            -- headLineSp:setScale(bgHeight/headLineSp:getContentSize().height)
            -- backSprie:addChild(headLineSp)

            local signSp = CCSprite:createWithSpriteFrameName("unionDrill_taskDiff"..difficult..".png")
            signSp:setAnchorPoint(ccp(0,0.5))
            signSp:setPosition(15,bgHeight-30)
            signSp:setScale(40/signSp:getContentSize().height)
            backSprie:addChild(signSp)

            local diffLb = GetTTFLabelWrap(getlocal("alienWeapon_explore_diff")..getlocal("unionDrill_diff"..difficult),G_getLS(22,18),CCSizeMake(self.cellWidth-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            diffLb:setAnchorPoint(ccp(0,0.5))
            diffLb:setPosition(signSp:getPositionX()+signSp:getContentSize().width*signSp:getScale()+5,signSp:getPositionY())
            diffLb:setColor(G_tenderPropColor[difficult])
            backSprie:addChild(diffLb)

            local posY = signSp:getPositionY()-signSp:getContentSize().height*signSp:getScale()/2-15
            if users then
                local headWidth = 90
                local posXTb = G_getIconSequencePosx(1,120,signSp:getPositionX()+13,userNumMax)
                for k=1,userNumMax do
                    local userInfo = users["p"..k]
                    if userInfo then

                        local params = {}
                        params.posX = posXTb[k]
                        params.posY = posY
                        params.headWidth = headWidth
                        params.parent = backSprie
                        params.pic = userInfo[5]
                        params.border = userInfo[6]
                        params.add = userInfo[7]
                        unionDrillVoApi:addPhoto(params)

                        local nameStr = userInfo[2]
                        local nameLb = GetTTFLabelWrap(nameStr,G_getLS(18,16),CCSizeMake(110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                        nameLb:setAnchorPoint(ccp(0.5,1))
                        nameLb:setPosition(posXTb[k]+headWidth/2,posY-headWidth-5)
                        backSprie:addChild(nameLb)
                    else
                        local addFlagSp = LuaCCSprite:createWithSpriteFrameName("unionDrill_addFlag.png",operateHandler)
                        addFlagSp:setAnchorPoint(ccp(0.5,0.5))
                        addFlagSp:setPosition(posXTb[k]+headWidth/2,posY-headWidth/2)
                        addFlagSp:setScale(headWidth/addFlagSp:getContentSize().height)
                        addFlagSp:setTouchPriority(-(self.layerNum-1)*20-3)
                        backSprie:addChild(addFlagSp,2)
                    end
                end
            end

            local btnStr = getlocal("newguide3_join")
            local canClick = true
            if #users>=userNumMax then
                btnStr = getlocal("receive_red_bag_max")
                canClick = false
            end
            local operateItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",operateHandler,nil,btnStr,27)
            operateItem:setAnchorPoint(ccp(1,0.5))
            operateItem:setScale(0.85)
            operateItem:setPosition(bgWidth-20,bgHeight/2)
            operateItem:setEnabled(canClick)

            local btnMenu = CCMenu:createWithItem(operateItem)
            btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
            btnMenu:setPosition(ccp(0,0))
            backSprie:addChild(btnMenu)
            
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function unionDrillRoomListDialog:dispose()

    eventDispatcher:removeEventListener("unionDrill.roomList.refresh",self.refreshListener)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removePlist("public/nbSkill.plist")
    spriteController:removeTexture("public/nbSkill.pvr.ccz")
end
