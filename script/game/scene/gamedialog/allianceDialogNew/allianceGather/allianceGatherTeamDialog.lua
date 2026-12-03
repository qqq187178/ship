
-- 军团集结 队伍信息
allianceGatherTeamDialog=commonDialog:new()

function allianceGatherTeamDialog:new(teamInfo)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.teamInfo = teamInfo 

    nc.memberStatusTb = {}

    spriteController:addPlist("public/fireLand/fireLandImage.plist")
    spriteController:addTexture("public/fireLand/fireLandImage.pvr.ccz")
    return nc
end

function allianceGatherTeamDialog:initTableView()

    self.targetInfo = fireLandVoApi:getLandInfo(self.teamInfo.landType)

    self:refreshViewFlag()

    self.panelLineBg:setVisible(false)

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    self.teamStatus = fireLandVoApi:getTeamStatusAndLeftTime(self.teamInfo)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local mapBgSp =CCSprite:create("public/fireLand/fireLand_teamInfo.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    mapBgSp:setAnchorPoint(ccp(0.5,1))
    mapBgSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-85)
    mapBgSp:setScale(1.21)
    self.bgLayer:addChild(mapBgSp)

    local headerBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),function()end)
    headerBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-30,208))
    headerBg:setAnchorPoint(ccp(0.5,1))
    headerBg:setPosition(mapBgSp:getPosition())
    headerBg:setOpacity(0)
    self.bgLayer:addChild(headerBg)

    local landSp = fireLandVoApi:getLandSp(G_landType_fireLand)
    landSp:setAnchorPoint(ccp(0,0.5))
    landSp:setPosition(20,headerBg:getContentSize().height/2+15)
    headerBg:addChild(landSp)

    local posLb = GetTTFLabel(getlocal("collect_scene_loc",{self.targetInfo.x,self.targetInfo.y}),G_t5)
    posLb:setAnchorPoint(ccp(0.5,0))
    posLb:setPosition(landSp:getPositionX()+landSp:getContentSize().width/2,10)
    headerBg:addChild(posLb)

    local targetLb = GetTTFLabelWrap(getlocal("target_name")..fireLandVoApi:getLandName(self.teamInfo.landType),G_getLS(22,18),CCSizeMake(380,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    targetLb:setAnchorPoint(ccp(0,1))
    targetLb:setPosition(landSp:getPositionX()+landSp:getContentSize().width+20,landSp:getPositionY()+landSp:getContentSize().height/2-10)
    headerBg:addChild(targetLb)

    self.teamStatusLb = GetTTFLabelWrap(" ",G_getLS(22,18),CCSizeMake(380,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    self.teamStatusLb:setAnchorPoint(ccp(0,1))
    self.teamStatusLb:setPosition(targetLb:getPositionX(),targetLb:getPositionY()-targetLb:getContentSize().height-15)
    headerBg:addChild(self.teamStatusLb)

    local bloodLb = GetTTFLabelWrap(getlocal("fireLand_aGather_blood"),G_getLS(22,18),CCSizeMake(380,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    bloodLb:setAnchorPoint(ccp(0,1))
    bloodLb:setPosition(targetLb:getPositionX(),self.teamStatusLb:getPositionY()-self.teamStatusLb:getContentSize().height-15)
    headerBg:addChild(bloodLb)

    self.bloodBar = AddProgramTimer(headerBg,ccp(bloodLb:getPositionX()+175,bloodLb:getPositionY()-bloodLb:getContentSize().height/2-44),11,12," ","fireLand_barBg.png","fireLand_bar.png",13,0.77,1,nil,16,2)
    self.bloodLeftLb = tolua.cast(self.bloodBar:getChildByTag(12),"CCLabelTTF")

    self.leftBarNumLb = GetTTFLabel("",20)
    self.leftBarNumLb:setAnchorPoint(ccp(0,0.5))
    self.leftBarNumLb:setPosition(self.bloodBar:getPositionX()+180,self.bloodBar:getPositionY()+3)
    headerBg:addChild(self.leftBarNumLb)

    local contentBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    contentBg:setContentSize(CCSize(G_VisibleSizeWidth,headerBg:getPositionY()-headerBg:getContentSize().height-120))
    contentBg:setAnchorPoint(ccp(0.5,0))
    contentBg:setPosition(G_VisibleSizeWidth/2,120)
    self.bgLayer:addChild(contentBg)

    local teamTitleBg = CCSprite:createWithSpriteFrameName("tacLottery_bar.png")
    teamTitleBg:setAnchorPoint(ccp(0.5,1))
    teamTitleBg:setPosition(contentBg:getContentSize().width/2,contentBg:getContentSize().height)
    contentBg:addChild(teamTitleBg)

    self.teamNumLb = GetTTFLabelWrap("",G_getLS(22,18),CCSizeMake(teamTitleBg:getContentSize().width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.teamNumLb:setAnchorPoint(ccp(0.5,0.5))
    self.teamNumLb:setPosition(teamTitleBg:getContentSize().width/2,teamTitleBg:getContentSize().height/2)
    self.teamNumLb:setColor(G_orangeBtnColor)
    teamTitleBg:addChild(self.teamNumLb)

    self.teamPowerLb = GetTTFLabelWrap("",G_getLS(20,16),CCSizeMake(teamTitleBg:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.teamPowerLb:setAnchorPoint(ccp(0.5,0.5))
    self.teamPowerLb:setPosition(contentBg:getContentSize().width/2,teamTitleBg:getPositionY()-teamTitleBg:getContentSize().height-20)
    contentBg:addChild(self.teamPowerLb)

    self:refreshInfo(true)

    local posY1,posY2 = teamTitleBg:getPositionY()-teamTitleBg:getContentSize().height-40,5
    self.cellWidth = G_VisibleSizeWidth-30
    self.cellHeight = 150
    self.tvNum = fireLandVoApi:getConfig("massNumLimit")
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,posY1-posY2-10),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(15,posY2+5))
    contentBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)

    local btnMenu = CCMenu:create()
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    btnMenu:setPosition(ccp(0,0))
    self.bgLayer:addChild(btnMenu)

    
    local function inviteHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if fireLandVoApi:getTeamStatusAndLeftTime(self.teamInfo)~=1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("fireLand_aGather_prompt3"),28)
            do return end
        end
        fireLandVoApi:inviteUserHandler(self.teamInfo)
    end
    self.inviteItem=GetButtonItem("alienArms_btnBlue.png","alienArms_btnBlue_Down.png","alienArms_btnBlue_Down.png",inviteHandler,nil,getlocal("unionDrill_invite"),G_getLS(22,18))
    self.inviteItem:setAnchorPoint(ccp(0.5,0.5))
    self.inviteItem:setPosition(G_VisibleSizeWidth/4,60)
    btnMenu:addChild(self.inviteItem)

    local function byeHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.viewFlag==1 then -- 解散
            local function exitHandler()
                local function exitCallBack(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        fireLandVoApi:syncData(131,{teamInfo=self.teamInfo})
                        local function requestCallBack()
                            self:close()
                            eventDispatcher:dispatchEvent("aGather.teamList.refresh")
                        end
                        fireLandVoApi:requestGatherList(requestCallBack)
                    end
                end
                socketHelper:fireLandGatherDissolve(exitCallBack)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),exitHandler,getlocal("dialog_title_prompt"),getlocal("fireLand_aGather_dismissPrompt"),nil,self.layerNum+1)
        else -- 退出
            local function exitCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    local function requestCallBack()
                        fireLandVoApi:syncData(133,{teamInfo=self.teamInfo, targetUid=playerVoApi:getUid()})
                        eventDispatcher:dispatchEvent("aGather.teamList.refresh")
                        fireLandVoApi:requestGatherTroopSync()
                        self:close()
                    end
                    fireLandVoApi:requestGatherList(requestCallBack)
                end
            end
            socketHelper:fireLandGatherQuit(exitCallBack)
        end
    end
    self.byeItem=GetButtonItem("alienArms_btnGold.png","alienArms_btnGold_Down.png","alienArms_btnGold_Down.png",byeHandler,nil,self.viewFlag==1 and getlocal("fireLand_aGather_bye") or getlocal("exit"),G_getLS(22,18))
    self.byeItem:setAnchorPoint(ccp(0.5,0.5))
    self.byeItem:setPosition(G_VisibleSizeWidth*3/4,60)
    btnMenu:addChild(self.byeItem)

    local function joinHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if fireLandVoApi:checkOpen(true)==false then
            do return end
        end
        if attackTankSoltVoApi:checkCanAttackSlot(true,self.layerNum+1)==false then
            do return end
        end
        if fireLandVoApi:checkHasAllianceGatherSlot(true)==false then
            do return end
        end
        if fireLandVoApi:getTeamStatusAndLeftTime(self.teamInfo)~=1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("fireLand_aGather_prompt3"),28)
            do return end
        end
        local function joinCallBack()
            local function requestCallBack()
                self:refreshInfo()
                fireLandVoApi:syncData(132,{teamInfo=self.teamInfo})
                eventDispatcher:dispatchEvent("aGather.teamList.refresh")
                fireLandVoApi:requestGatherTroopSync() -- 刷新出征队列
            end
            fireLandVoApi:requestGatherList(requestCallBack)
        end
        local landVo = { type=self.teamInfo.landType, x=self.targetInfo.x, y=self.targetInfo.y, gatherCaptainPos=self.teamInfo.u[1][8] }
        local params = {}
        params.closeCallBack = joinCallBack
        params.aGatherTeamId = self.teamInfo.id
        params.gatherEndTime = self.teamInfo.et
        worldBaseVoApi:showAttackDialog(self.layerNum+1,landVo.type,landVo,nil,nil,params)
    end
    self.joinItem=GetButtonItem("alienArms_btnBlue.png","alienArms_btnBlue_Down.png","alienArms_btnBlue_Down.png",joinHandler,nil,getlocal("newguide3_join"),G_getLS(22,18))
    self.joinItem:setAnchorPoint(ccp(0.5,0.5))
    self.joinItem:setPosition(G_VisibleSizeWidth/2,60)
    btnMenu:addChild(self.joinItem)

    if self.viewFlag~=3 then
        self.joinItem:setEnabled(false)
        self.joinItem:setVisible(false)

        self.inviteItem:setEnabled(true)
        self.inviteItem:setVisible(true)

        self.byeItem:setEnabled(true)
        self.byeItem:setVisible(true)
    else
        self.joinItem:setEnabled(true)
        self.joinItem:setVisible(true)

        self.inviteItem:setEnabled(false)
        self.inviteItem:setVisible(false)

        self.byeItem:setEnabled(false)
        self.byeItem:setVisible(false)
    end

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,posY1)
    topForbidSp:setVisible(false)
    contentBg:addChild(topForbidSp)

    local  bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(G_VisibleSizeWidth/2,posY2)
    bottomForbidSp:setVisible(false)
    contentBg:addChild(bottomForbidSp)

    local function refreshListener(event,data)
        if data.sType==131 then -- 队长解散
            if fireLandVoApi:getGatherTeamInfo(self.teamInfo.id)==nil then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_roomPrompt3"),28)
                self:close2()
            end
        elseif data.sType==132 or data.sType==133 then -- 有人加入或离开
            if data and data.teamId==self.teamInfo.id then
                local promptIdx = 1 -- 加入了新人
                if data.sType==133 then -- 有人离开
                    promptIdx = 2
                    if data.targetUid==playerVoApi:getUid() then
                        promptIdx = 4
                        self:close2()
                    else
                        self:refreshInfo()
                    end
                else
                    self:refreshInfo()
                end
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_roomPrompt"..promptIdx),28)
            end
        elseif data.refreshFlag==1 then
            if fireLandVoApi:getGatherTeamInfo(self.teamInfo.id)==nil then -- 检查队伍是否解散
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("fireLand_gatherEndPrompt",{fireLandVoApi:getConfig("minNums")}),true,self.layerNum)
                self:close2()
            else
                self:refreshInfo()
            end
        end
    end
    self.refreshListener = refreshListener
    if(eventDispatcher:hasEventHandler("aGather.teamInfo.refresh",refreshListener)==false) then
        eventDispatcher:addEventListener("aGather.teamInfo.refresh",refreshListener)
    end
end

-- 刷新队伍状态及剩余时间
function allianceGatherTeamDialog:refreshTeamStatusLb()
    if self.teamStatusLb then
        local status,statusStr,statusLeftTime = fireLandVoApi:getTeamStatusAndLeftTime(self.teamInfo)
        self.teamStatusLb:setString(statusStr.." "..(status==1 and GetTimeStrForFleetSlot(statusLeftTime) or ""))
    end
end

-- 刷新成员状态及剩余时间
function allianceGatherTeamDialog:refreshMemberStatusLb()
    if self.memberStatusTb then
        for k,v in pairs(self.memberStatusTb) do
            if self.teamInfo.u[k] and self.teamInfo.u[k][7] then
                local str = fireLandVoApi:getMemberSlotStatus(self.teamInfo.u[k][7] or 0,true)
                v:setString(str)
            else
                do return end
            end
        end
    end
end

function allianceGatherTeamDialog:refreshInfo(noResetData)

    self.pauseTick = true

    if noResetData~=true then

        self.teamInfo = fireLandVoApi:getGatherTeamInfo(self.teamInfo.id)
        self.targetInfo = fireLandVoApi:getLandInfo(self.teamInfo.landType)

        self:refreshViewFlag()
    end

    self:refreshTeamStatusLb()

    if self.bloodBar then
        local leftBlood,maxBlood,leftBarNum = fireLandVoApi:getLifeInfoValue(G_landType_fireLand)
        local per = leftBlood/maxBlood*100
        self.bloodBar:setPercentage(per)
        if self.bloodLeftLb then
            per = string.format("%.2f",per)
            self.bloodLeftLb:setString(per.."%")
        end
        if self.leftBarNumLb then
            self.leftBarNumLb:setString(getlocal("fireLand_bloodNum",{leftBarNum}))
        end
    end

    if self.teamInfo then
        if self.teamNumLb then
            local str = getlocal("fireLand_aGather_captain",{self.teamInfo.u[1][2]}).." "..getlocal("ac_yurenjie_lab17",{#self.teamInfo.u,fireLandVoApi:getConfig("massNumLimit")})
            self.teamNumLb:setString(str)
        end
        if self.teamPowerLb then
            self.teamPowerLb:setString(getlocal("fireLand_aGather_damageCompute",{fireLandVoApi:getGahterTeamDmgPercent(self.teamInfo)}))
        end
        if self.tv then
            self.memberStatusTb = {}
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end

    if self.viewFlag~=3 then
        if self.joinItem then
            self.joinItem:setEnabled(false)
            self.joinItem:setVisible(false)
        end
        if self.inviteItem then
            self.inviteItem:setEnabled(true)
            self.inviteItem:setVisible(true)
        end
        if self.byeItem then
            self.byeItem:setEnabled(true)
            self.byeItem:setVisible(true)
        end
    else
        if self.joinItem then
            self.joinItem:setEnabled(true)
            self.joinItem:setVisible(true)
        end
        if self.inviteItem then
            self.inviteItem:setEnabled(false)
            self.inviteItem:setVisible(false)
        end
        if self.byeItem then
            self.byeItem:setEnabled(false)
            self.byeItem:setVisible(false)
        end
    end

    self.pauseTick = nil
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function allianceGatherTeamDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local posX = 25
        local headWidth = 120
        local index = idx+1
        local userVo = self.teamInfo.u[index]

        local function showTroopDetail()
            if userVo and userVo[1] then
                fireLandVoApi:showGatherPartnerTroop(self.layerNum+1,self,userVo[1])
            end
        end

        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("medal_fuben_bar.png", CCRect(245, 70, 2, 2),showTroopDetail)
        backSprie:setContentSize(CCSizeMake(self.cellWidth-5,self.cellHeight-7))
        backSprie:setAnchorPoint(ccp(0.5,0.5))
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:setPosition(self.cellWidth/2,self.cellHeight/2)
        cell:addChild(backSprie)

        local bgWidth = backSprie:getContentSize().width
        local bgHeight = backSprie:getContentSize().height
        
        if userVo then

            local userId = userVo[1]
            local userName = userVo[2]
            local userLv = userVo[3]
            -- local userPower = userVo[4]
            local userHeadPic = userVo[4]
            local userHeadBorder = userVo[5]
            local userHeadAdd = userVo[6]
            local userArriveTime = userVo[7] or 0

            local params = {}
            params.posX = posX
            params.posY = bgHeight/2+headWidth/2
            params.headWidth = headWidth
            params.parent = backSprie
            params.pic = userHeadPic
            params.border = userHeadBorder
            params.add = userHeadAdd
            unionDrillVoApi:addPhoto(params)
            
            userName = userName.." "..G_LV()..userLv
            local nameLb = GetTTFLabelWrap(userName,G_t4,CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            nameLb:setAnchorPoint(ccp(0,1))
            nameLb:setPosition(posX+headWidth+15,bgHeight/2+headWidth/2)
            nameLb:setColor(G_ColorEquipGreen)
            backSprie:addChild(nameLb)

            local memberStatusStr = fireLandVoApi:getMemberSlotStatus(userArriveTime,true)
            local memberStatusLb = GetTTFLabelWrap(memberStatusStr,G_t5,CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            memberStatusLb:setAnchorPoint(ccp(0,0.5))
            memberStatusLb:setPosition(nameLb:getPositionX(),bgHeight/2)
            backSprie:addChild(memberStatusLb)
            if index>1 then
                self.memberStatusTb[index] = memberStatusLb
            end

            -- local powerLb = GetTTFLabelWrap(getlocal("world_war_power",{FormatNumber(userPower)}),G_t5,CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
            -- powerLb:setAnchorPoint(ccp(0,0))
            -- powerLb:setPosition(nameLb:getPositionX(),bgHeight/2-headWidth/2)
            -- backSprie:addChild(powerLb)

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
        if index>1 and self.viewFlag~=3 then
            local btnStatus = 0 -- 按钮状态：0=无 1=踢出 2=离开 3=邀请
            local btnPic = "BtnRechargeSmall.png"
            local btnPicDown = "BtnRechargeSmall_Down.png"
            local btnStr = nil
            if userVo==nil then -- 没人显示邀请
            else -- 有人
                if self.viewFlag==1 then -- 我是队长
                    btnStatus = 1
                    btnStr = getlocal("unionDrill_remove")
                else
                    if tonumber(userVo[1])==tonumber(playerVoApi:getUid()) then -- 是我自己显示操作
                        btnStatus = 2
                        btnPic = "BtnCancleSmall.png"
                        btnPicDown = "BtnCancleSmall_Down.png"
                        btnStr = getlocal("alliance_list_scene_operator")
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
                        if fireLandVoApi:getTeamStatusAndLeftTime(self.teamInfo)~=1 then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("fireLand_aGather_prompt3"),28)
                            do return end
                        end
                        local function operateCallBack(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true then
                                local function requestCallBack()
                                    if btnStatus==1 then
                                        fireLandVoApi:syncData(133,{teamInfo=self.teamInfo, targetUid=userVo[1]})
                                        self:refreshInfo()
                                    end
                                    eventDispatcher:dispatchEvent("aGather.teamList.refresh")
                                end
                                fireLandVoApi:requestGatherList(requestCallBack)
                            end
                        end
                        if btnStatus==1 then -- 踢出
                            socketHelper:fireLandGatherRemove(operateCallBack,userVo[1])
                        elseif btnStatus==2 then -- 操作
                            G_closeAllCommonDialog()
                            if mainUI then
                                mainUI:changeToWorld()
                            end
                        elseif btnStatus==3 then -- 邀请
                            fireLandVoApi:inviteUserHandler(self.teamInfo)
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

function allianceGatherTeamDialog:tick()
    if self.pauseTick==true then
        do return end
    end
    if self:checkGatherTimeEnd()==false then
        do return end
    end
    self:refreshTeamStatusLb()
    self:refreshMemberStatusLb()
end

-- 检查集结结束时是否只有队长一个人，是就解散
function allianceGatherTeamDialog:checkGatherTimeEnd()
    local status = fireLandVoApi:getTeamStatusAndLeftTime(self.teamInfo)
    if self.teamStatus~=status then
        self.teamStatus = status
        fireLandVoApi:addNeedRefreshGatherList()
        do return false end
    end
    do return true end
end

function allianceGatherTeamDialog:refreshViewFlag()
    self.viewFlag = 3 -- 查看状态： 1=队长 2=队员 3=其他人
    for k,v in pairs(self.teamInfo.u) do
        if k==1 and v[1]==playerVoApi:getUid() then
            self.viewFlag = 1
            do break end
        elseif v[1]==playerVoApi:getUid() then
            self.viewFlag = 2
            do break end
        end
    end
end

function allianceGatherTeamDialog:close(flag)
    self:close2()
end

function allianceGatherTeamDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function allianceGatherTeamDialog:dispose()
    eventDispatcher:removeEventListener("aGather.teamInfo.refresh",self.refreshListener)

    G_displayAllCommonDialog()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removePlist("public/fireLand/fireLandImage.plist")
    spriteController:removeTexture("public/fireLand/fireLandImage.pvr.ccz")

    spriteController:removeTexture("public/fireLand/fireLand_infoBg.jpg")
end
