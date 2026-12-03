
-- 联合军演 房间信息
unionDrillRoomInfoDialog=commonDialog:new()

function unionDrillRoomInfoDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.captainFlag = false -- 自己是否为队长

    spriteController:addPlist("public/unionDrill/unionDrillImage.plist")
    spriteController:addTexture("public/unionDrill/unionDrillImage.pvr.ccz")
    return nc
end

function unionDrillRoomInfoDialog:initTableView()

    self.panelLineBg:setVisible(false)

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local shipContentBg = CCSprite:create("public/unionDrill/unionDrill_vs.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    shipContentBg:setAnchorPoint(ccp(0.5,1))
    shipContentBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-90)
    self.bgLayer:addChild(shipContentBg)

    local headerBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),function()end)
    headerBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-30,70))
    headerBg:setAnchorPoint(ccp(0.5,1))
    headerBg:setPosition(shipContentBg:getPositionX(),shipContentBg:getPositionY()-shipContentBg:getContentSize().height)
    headerBg:setOpacity(0)
    self.bgLayer:addChild(headerBg)

    self.roomInfo = unionDrillVoApi:getRoomInfo()

    local difficult = self.roomInfo.lv or 1

    local signSp = CCSprite:createWithSpriteFrameName("unionDrill_taskDiff"..difficult..".png")
    signSp:setAnchorPoint(ccp(0,0.5))
    signSp:setPosition(15,headerBg:getContentSize().height/2)
    signSp:setScale(50/signSp:getContentSize().height)
    headerBg:addChild(signSp)

    local diffLb = GetTTFLabelWrap(getlocal("alienWeapon_explore_diff")..getlocal("unionDrill_diff"..difficult),G_t4,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    diffLb:setAnchorPoint(ccp(0,0.5))
    diffLb:setPosition(signSp:getPositionX()+signSp:getContentSize().width*signSp:getScale()+10,signSp:getPositionY())
    diffLb:setColor(G_tenderPropColor[difficult])
    headerBg:addChild(diffLb)

    self.teamNumLb = GetTTFLabelWrap(getlocal("unionDrill_memberNum",{SizeOfTable(self.roomInfo.members),unionDrillCfg.main.maxNum}),G_t5,CCSizeMake(200,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
    self.teamNumLb:setAnchorPoint(ccp(1,0.5))
    self.teamNumLb:setPosition(headerBg:getContentSize().width-30,headerBg:getContentSize().height/2)
    headerBg:addChild(self.teamNumLb)

    local posY1,posY2 = G_VisibleSizeHeight-(headerBg:getPositionY()-headerBg:getContentSize().height),115
    self.cellWidth = G_VisibleSizeWidth-30
    self.cellHeight = G_is5x(180,150)
    self.tvNum = unionDrillCfg.main.maxNum
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,G_VisibleSizeHeight-posY1-posY2-10),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(15,posY2+5))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)

    if unionDrillVoApi:checkCaptainIsMe()==true then
        local function dismissHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function confirm()
                local function requestCallBack(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        unionDrillVoApi:sendSyncData(161,{id = self.roomInfo.roomid})
                        self:close2()
                        unionDrillVoApi:checkShowListOrInfo(self.layerNum)
                    end
                end
                socketHelper:unionDrillDismissRoom(requestCallBack)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("unionDrill_dissRoomPrompt"),nil,self.layerNum+1)
        end
        local dismissItem=GetButtonItem("alienArms_btnBlue.png","alienArms_btnBlue_Down.png","alienArms_btnBlue_Down.png",dismissHandler,nil,getlocal("unionDrill_dismiss"),G_getLS(22,18))
        dismissItem:setAnchorPoint(ccp(0.5,0.5))
        dismissItem:setPosition(G_VisibleSizeWidth/4,65)

        local function startHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if unionDrillVoApi:checkFuncOpen()==false then
                do return end
            end
            local function startCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    unionDrillVoApi:sendSyncData(164,{id = self.roomInfo.roomid})
                    unionDrillVoApi:showBattleMapDialog(self.layerNum)
                    self:close2()
                end
            end
            socketHelper:unionDrillStartBattle(startCallBack,self.roomInfo.roomid)
        end
        local startItem=GetButtonItem("alienArms_btnGold.png","alienArms_btnGold_Down.png","alienArms_btnGold_Down.png",startHandler,nil,getlocal("unionDrill_roomStart"),G_getLS(22,18))
        startItem:setAnchorPoint(ccp(0.5,0.5))
        startItem:setPosition(G_VisibleSizeWidth*3/4,65)

        local btnMenu = CCMenu:createWithItem(startItem)
        btnMenu:addChild(dismissItem)
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
        btnMenu:setPosition(ccp(0,0))
        self.bgLayer:addChild(btnMenu)
    else
        local waitForCaptainLb = GetTTFLabelWrap(getlocal("unionDrill_waitForStart"),G_t4,CCSizeMake(400,0),kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        waitForCaptainLb:setAnchorPoint(ccp(0.5,0.5))
        waitForCaptainLb:setPosition(G_VisibleSizeWidth/2,78)
        self.bgLayer:addChild(waitForCaptainLb)
    end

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
        print("refreshListener111")
        G_dayin(data)
        if self:checkCanRefresh() == false then
            do return end
        end
        if data and data.rid==unionDrillVoApi:getMyRoomId() then
            if self.listenerFlag == true then
                do return end
            end
            self.listenerFlag = true
            if data.flag==1 then
                self:close2()
                unionDrillVoApi:checkShowListOrInfo(self.layerNum)
            elseif data.flag==5 then
                if data.uid and tonumber(data.uid)==playerVoApi:getUid() then
                    self:close2()
                    unionDrillVoApi:checkShowListOrInfo(self.layerNum)
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_roomPrompt4"),28)
                else
                    self:refreshInfo()
                    local promptIdx = 2 -- 有人离开
                    if data.isAdd == true then 
                        promptIdx = 1 -- 加入了新人
                    end
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_roomPrompt"..promptIdx),28)
                    self.listenerFlag = nil
                end
            elseif data.flag==6 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_roomPrompt3"),28)
                self:close2()
                unionDrillVoApi:clearRoomInfo()
            end
        end
    end
    self.refreshListener = refreshListener
    if(eventDispatcher:hasEventHandler("unionDrill.room.refresh",refreshListener)==false) then
        eventDispatcher:addEventListener("unionDrill.room.refresh",refreshListener)
    end

end

function unionDrillRoomInfoDialog:refreshInfo()

    if self == nil or self.bgLayer == nil then
        do return end
    end

    self.roomInfo = unionDrillVoApi:getRoomInfo()

    if self.roomInfo then
        if self.teamNumLb then
            self.teamNumLb:setString(getlocal("unionDrill_memberNum",{SizeOfTable(self.roomInfo.members),unionDrillCfg.main.maxNum}))
        end

        if self.tv then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function unionDrillRoomInfoDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("medal_fuben_bar.png", CCRect(245, 70, 2, 2),function()end)
        backSprie:setContentSize(CCSizeMake(self.cellWidth-5,self.cellHeight-7))
        backSprie:setAnchorPoint(ccp(0.5,0.5))
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:setPosition(self.cellWidth/2,self.cellHeight/2)
        cell:addChild(backSprie)

        local bgWidth = backSprie:getContentSize().width
        local bgHeight = backSprie:getContentSize().height
        local posX = 25
        local headWidth = 120
        local index = idx+1
        local userKey = "p"..index
        local userVo = self.roomInfo.members[userKey]
        if userVo then

            local userId = userVo[1]
            local userName = userVo[2]
            local userLv = userVo[3]
            local userPower = userVo[4]
            local userHeadPic = userVo[5]
            local userHeadBorder = userVo[6]
            local userHeadAdd = userVo[7]

            local params = {}
            params.posX = posX
            params.posY = bgHeight/2+headWidth/2
            params.headWidth = headWidth
            params.parent = backSprie
            params.pic = userHeadPic
            params.border = userHeadBorder
            params.add = userHeadAdd
            unionDrillVoApi:addPhoto(params)
            
            local nameLb = GetTTFLabelWrap(userName,G_t4,CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            nameLb:setAnchorPoint(ccp(0,1))
            nameLb:setPosition(posX+headWidth+15,bgHeight/2+headWidth/2)
            nameLb:setColor(G_ColorEquipGreen)
            backSprie:addChild(nameLb)

            local levelLb = GetTTFLabelWrap(getlocal("world_war_level",{userLv}),G_t5,CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            levelLb:setAnchorPoint(ccp(0,0.5))
            levelLb:setPosition(nameLb:getPositionX(),bgHeight/2)
            backSprie:addChild(levelLb)

            local powerLb = GetTTFLabelWrap(getlocal("world_war_power",{FormatNumber(userPower)}),G_t5,CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
            powerLb:setAnchorPoint(ccp(0,0))
            powerLb:setPosition(nameLb:getPositionX(),bgHeight/2-headWidth/2)
            backSprie:addChild(powerLb)

        else
            local addFlagSp = CCSprite:createWithSpriteFrameName("unionDrill_addFlag.png")
            addFlagSp:setAnchorPoint(ccp(0.5,0.5))
            addFlagSp:setPosition(posX+headWidth/2,bgHeight/2)
            addFlagSp:setScale(headWidth/addFlagSp:getContentSize().height)
            backSprie:addChild(addFlagSp,2)

            local inviteDescLb = GetTTFLabelWrap(getlocal("unionDrill_inviteDesc"),G_t5,CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            inviteDescLb:setAnchorPoint(ccp(0,0.5))
            inviteDescLb:setPosition(addFlagSp:getPositionX()+headWidth/2+15,addFlagSp:getPositionY())
            backSprie:addChild(inviteDescLb)
        end
        if index>1 then
            local btnStatus = 0 -- 按钮状态：0=无 1=踢出 2=离开 3=邀请
            local btnPic = "BtnRechargeSmall.png"
            local btnPicDown = "BtnRechargeSmall_Down.png"
            local btnStr = nil
            if userVo==nil then -- 没人显示邀请
                btnStatus = 3
                btnPic = "BtnCancleSmall.png"
                btnPicDown = "BtnCancleSmall_Down.png"
                btnStr = getlocal("unionDrill_invite")
            else -- 有人
                if unionDrillVoApi:checkCaptainIsMe()==true then -- 我是队长
                    btnStatus = 1
                    btnStr = getlocal("unionDrill_remove")
                else
                    if tonumber(userVo[1])==tonumber(playerVoApi:getUid()) then -- 是我自己显示离开
                        btnStatus = 2
                        btnStr = getlocal("unionDrill_leave")
                    end
                end
            end

            if btnStatus>0 then
                local function operateHandler()
                    if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        local roomId = self.roomInfo.roomid
                        local targetUid = userVo ~= nil and userVo[1] or nil
                        local function operateCallBack(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true then
                                if btnStatus==1 then
                                    unionDrillVoApi:sendSyncData(163, {targetKey = userKey, targetUid = targetUid, roomid = roomId})
                                    self:refreshInfo()
                                elseif btnStatus==2 then
                                    unionDrillVoApi:sendSyncData(163, {targetKey = userKey, targetUid = targetUid, roomid = roomId})
                                    unionDrillVoApi:setLastLeaveRoomTime()
                                    self:close2()
                                    unionDrillVoApi:checkShowListOrInfo(self.layerNum)
                                end
                            end
                        end
                        if btnStatus==1 then -- 踢出
                            socketHelper:unionDrillRemoveUser(operateCallBack,roomId,targetUid)
                        elseif btnStatus==2 then -- 离开
                            socketHelper:unionDrillLeaveRoom(operateCallBack,roomId)
                        elseif btnStatus==3 then -- 邀请
                            unionDrillVoApi:inviteUserHandler(self.roomInfo, self.layerNum)
                        end
                    end
                end
                local operateItem=GetButtonItem(btnPic,btnPicDown,btnPicDown,operateHandler,nil,btnStr,G_getLS(25,22))
                operateItem:setAnchorPoint(ccp(1,0.5))
                operateItem:setScale(0.85)
                operateItem:setPosition(bgWidth-20,bgHeight/2)
                local btnMenu = CCMenu:createWithItem(operateItem)
                btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
                btnMenu:setPosition(ccp(0,0))
                backSprie:addChild(btnMenu)
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function unionDrillRoomInfoDialog:close(flag)
    self:close2()
    unionDrillVoApi:checkShowWindow()
end

function unionDrillRoomInfoDialog:dispose()
    eventDispatcher:removeEventListener("unionDrill.room.refresh",self.refreshListener)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removeTexture("public/unionDrill/unionDrill_vs.jpg")

    unionDrillVoApi:setRoomOrMapFlag(false)

    spriteController:removePlist("public/unionDrill/unionDrillImage.plist")
    spriteController:removeTexture("public/unionDrill/unionDrillImage.pvr.ccz")
end
